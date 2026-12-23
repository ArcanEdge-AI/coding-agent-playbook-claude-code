#!/usr/bin/env python3
"""Installer for the Coding Agent Playbook — Claude Code Edition.

Standard-library Python 3.8 or newer, no third-party packages. The files
``install/install.sh`` and ``install/install.ps1`` are thin launchers that
locate Python and run this file with the same arguments.

What a run does, in order:

1. Checks the repository sources it is about to install, including that every
   resource path written inside a skill resolves inside that skill's package.
2. Adds or replaces the playbook's marked section in ``$CLAUDE_HOME/CLAUDE.md``
   with the full global instructions (``--full``, the default) or the short
   support-only pointer (``--support-only``).
3. Copies the six subagent definitions and every self-contained skill package
   into the Claude Code home, backing up anything it replaces under
   ``$CLAUDE_HOME/.coding-agent-playbook-backups/<timestamp>/``.
4. Verifies every installed managed file against its source SHA-256.
5. Retires files a previous playbook release managed but this one no longer
   ships — including loose ``references/`` files from releases before the
   references moved into their skills — only when the installed copy still
   matches the hash recorded at install time. Customized copies are preserved
   and reported. Files never recorded in the manifest are never touched.
6. Writes the managed-file manifest and validates the installed result.
7. Prints the size of the playbook's skill names and descriptions, which share
   Claude Code's skill-listing budget with every other installed skill.
8. In either mode, unless ``--skip-companions`` is given, installs or updates
   the companion plugins to the latest version each publisher's marketplace
   lists, through Claude Code's own CLI (``claude plugin``) in the same home.
   Nothing is pinned or recorded. A companion that is only synced from
   claude.ai, or that is already installed from another marketplace, is left
   alone, and so is a marketplace name that another source already uses. The
   optional pstack companion is installed only with ``--with-pstack``, and is
   then updated while it stays installed and enabled.

``--dry-run`` reports every step with "Would ..." wording, changes nothing, and
runs no ``claude`` command.

Exit codes: 0 when everything requested succeeded; 1 when the playbook install
failed or did not validate; 2 when the arguments are invalid; 3 when the
playbook files are installed and verified but a companion plugin step failed.

``CLAUDE_HOME`` is ``$CLAUDE_CONFIG_DIR`` when that is set, otherwise
``~/.claude`` — the same resolution Claude Code uses for its home directory, so
the ``claude plugin`` commands, which inherit the variable, act on the same home.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path, PurePosixPath
from typing import Dict, Iterable, List, Optional, Tuple

START_MARKER = "<!-- coding-agent-playbook-claude-code:start -->"
END_MARKER = "<!-- coding-agent-playbook-claude-code:end -->"
LEGACY_START_MARKER = "<!-- claude-code-agent-playbook:start -->"
LEGACY_END_MARKER = "<!-- claude-code-agent-playbook:end -->"
FULL_TITLE = "Coding Agent Playbook — Claude Code Edition Global Instructions"
POINTER_TITLE = "Global Reference Documents and Subagent Support"
MANIFEST_NAME = ".coding-agent-playbook-claude-code-managed-files.tsv"
LEGACY_MANIFEST_NAME = ".claude-code-agent-playbook-managed-files.tsv"
MANIFEST_HEADER = "# coding-agent-playbook-claude-code managed files v1"
BACKUP_DIR_NAME = ".coding-agent-playbook-backups"

AGENT_NAMES = (
    "docs-researcher",
    "isolated-worker",
    "local-orchestrator",
    "read-only-explorer",
    "senior-reviewer",
    "test-triager",
)
READ_ONLY_AGENTS = frozenset({"read-only-explorer", "docs-researcher", "senior-reviewer"})
# The two lookup roles default to Haiku; the four judgment roles default to Opus.
# The actual model is chosen per dispatch for the work: its default route, or a model
# or effort that a user or authorized maintainer selected for one assignment.
HAIKU_AGENTS = frozenset({"read-only-explorer", "docs-researcher"})
# Approved default routes as (model, effort). The lookup route sets no effort, so
# the helper normally runs at its model's own default; the judgment route pins medium.
# Sonnet, Fable, inherit, and any effort above medium are deliberately not helper routes.
APPROVED_ROUTES = frozenset({("haiku", None), ("opus", "medium")})
FRONTMATTER_KEYS = ("name", "description", "model", "permissionMode", "tools", "disallowedTools")
# Each definition separates the perspective the root may apply directly from the
# rules that bind an actual subagent; these headings are the contract.
REQUIRED_SECTIONS = ("## Role perspective", "## Applying this perspective directly", "## Delegated use")

# A path written inside a skill's Markdown that must resolve inside that skill's
# own package, optionally written from the base directory Claude Code states when
# the skill loads ("<skill-base-dir>/scripts/x"). The lookbehind keeps
# "skills/x/references/y" (a Claude-home path) and "./scripts/y" (a project path)
# from matching on their tails.
RESOURCE_PATTERN = re.compile(
    r"(?<![A-Za-z0-9_./-])(?:<skill-(?:base-)?dir>/)?"
    r"(?P<path>(?:references|scripts|assets)/[A-Za-z0-9._/-]+)"
)

# Exit code for a run whose playbook files installed and validated but whose
# companion plugin step did not complete. 1 keeps its meaning: the playbook
# install itself failed.
COMPANION_FAILURE_EXIT = 3
# Generous enough for a slow clone; a hung command must not stall an unattended run.
CLI_TIMEOUT_SECONDS = 600


@dataclass(frozen=True)
class Companion:
    """A companion plugin and the publisher marketplace it is installed from."""

    plugin: str
    marketplace: str  # the "name" in the publisher's .claude-plugin/marketplace.json
    source: str  # the GitHub repository that publishes the marketplace
    skill_dirs: Tuple[str, ...]  # names a standalone copy would use under skills/
    optional: bool = False  # installed only on request; updated on later runs while installed and enabled

    @property
    def plugin_id(self) -> str:
        return f"{self.plugin}@{self.marketplace}"


# INSTALL.md, Companion Plugins, documents each one. No version is pinned or
# recorded here: every install moves each companion to the latest version its
# marketplace lists. An optional companion installs only with its opt-in flag,
# then stays updated while it is installed and enabled.
COMPANIONS = (
    Companion("intuitive-software-design", "arcanedge-plugins", "ArcanEdge-AI/intuitive-software-design", ("intuitive-software-design",)),
    Companion("impeccable", "impeccable", "pbakaus/impeccable", ("impeccable",)),
    Companion("taste-skill", "taste-skill", "Leonxlnx/taste-skill", ("design-taste-frontend", "taste-copywriting", "taste-skill")),
    Companion("humanizer", "humanizer", "blader/humanizer", ("humanizer",)),
    # Its skill names, such as tdd, are generic enough to collide with a user's
    # own skills, so no standalone-copy warning is attempted for it.
    Companion("pstack", "cursor-plugins", "cursor/plugins", (), optional=True),
)


def marketplace_matches(entry: Dict[str, object], repository: str) -> bool:
    """Whether a configured marketplace is published by the given GitHub repository.

    `claude plugin marketplace list --json` reports a GitHub source as `repo`
    (owner/name) and a git or URL source as `url`; every other source type, such
    as a local directory, is a different source. A URL matches in its https,
    http, ssh, scp-style (git@github.com:owner/name), and git forms.
    """
    expected = repository.lower()
    repo = entry.get("repo")
    if isinstance(repo, str) and repo.strip().lower() == expected:
        return True
    url = entry.get("url")
    if not isinstance(url, str):
        return False
    normalized = url.strip().lower().rstrip("/")
    if normalized.endswith(".git"):
        normalized = normalized[: -len(".git")]
    for prefix in ("https://", "http://", "ssh://git@", "ssh://", "git://", "git@"):
        if normalized.startswith(prefix):
            normalized = normalized[len(prefix):]
            break
    if normalized.startswith("github.com:"):
        normalized = "github.com/" + normalized[len("github.com:"):]
    return normalized == f"github.com/{expected}"


@dataclass(frozen=True)
class ManifestEntry:
    root: str
    path: str
    digest: str

    @property
    def key(self) -> Tuple[str, str]:
        return self.root, self.path


def discover_skill_packages(skills_root: Path) -> List[str]:
    """Every skill package under skills_root, by directory name.

    Discovery is generic on purpose: adding a skill package to the repository
    must not require editing this installer. A directory directly under the
    skills root is a package and has to carry a SKILL.md; anything else there
    is a mistake worth failing on rather than installing silently.
    """
    if not skills_root.is_dir():
        raise FileNotFoundError(f"Missing skills directory: {skills_root}")
    stray = sorted(path.name for path in skills_root.iterdir() if path.is_file())
    if stray:
        raise ValueError(
            f"Loose file directly under {skills_root}; every file belongs to a skill package: " + ", ".join(stray)
        )
    names = sorted(path.name for path in skills_root.iterdir() if path.is_dir())
    if not names:
        raise FileNotFoundError(f"No skill packages found under {skills_root}")
    missing = [name for name in names if not (skills_root / name / "SKILL.md").is_file()]
    if missing:
        raise FileNotFoundError(
            f"Directory under {skills_root} with no SKILL.md: " + ", ".join(missing)
        )
    return names


def packaged_skill_files(skills_root: Path) -> List[str]:
    """Every file a skill package ships, as posix paths relative to skills_root.

    This enumerates what is present, so it cannot notice that a packaged file was
    deleted from the source. What catches that is `validate_skill_references`,
    and only for a file some Markdown in its own package names by a relative
    `references/`, `scripts/`, or `assets/` path (see RESOURCE_PATTERN). A
    packaged file that nothing in its package points at has no presence check;
    keep every packaged file referenced from its own SKILL.md or one of its own
    references.
    """
    return sorted(
        path.relative_to(skills_root).as_posix() for path in skills_root.rglob("*") if path.is_file()
    )


def parse_frontmatter(text: str) -> Dict[str, str]:
    """Return the YAML-frontmatter keys as plain strings (first occurrence wins)."""
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    data: Dict[str, str] = {}
    for line in lines[1:]:
        if line.strip() == "---":
            break
        match = re.match(r"^([A-Za-z][A-Za-z0-9_-]*):\s*(.*)$", line)
        if match and match.group(1) not in data:
            data[match.group(1)] = match.group(2).strip()
    return data


def tool_list(value: str) -> List[str]:
    return [item.strip() for item in value.split(",") if item.strip()]


def check_agent_definition(name: str, text: str) -> List[str]:
    """Return the policy violations in one bundled agent definition."""
    problems: List[str] = []
    data = parse_frontmatter(text)
    for key in FRONTMATTER_KEYS:
        if key not in data:
            problems.append(f"missing '{key}' frontmatter")
    if data.get("name") != name:
        problems.append("name does not match the file name")
    tools = tool_list(data.get("tools", ""))
    disallowed = tool_list(data.get("disallowedTools", ""))
    mode = data.get("permissionMode", "")

    if name in READ_ONLY_AGENTS:
        if mode != "plan":
            problems.append("read-only role must use permissionMode: plan")
        if "Edit" in tools or "Write" in tools:
            problems.append("read-only role must not list Edit or Write")
    elif mode != "default":
        problems.append("write-capable role must use permissionMode: default")

    route = (data.get("model"), data.get("effort"))
    if route not in APPROVED_ROUTES:
        problems.append("default route must be an approved model/effort pair: haiku with no effort, or opus with effort: medium")
    if name in HAIKU_AGENTS:
        if data.get("model") != "haiku":
            problems.append("lookup role must default to model: haiku")
    elif data.get("model") == "haiku":
        problems.append("judgment role must not default to Haiku; judgment work is never dispatched to a lookup model")
    body = text.split("\n---\n", 1)[1] if "\n---\n" in text else ""
    for heading in REQUIRED_SECTIONS:
        if not re.search(rf"^{re.escape(heading)}\s*$", body, re.MULTILINE):
            problems.append(f"missing the '{heading}' section that separates role perspective from delegated use")

    if name == "local-orchestrator":
        if "Agent" not in tools:
            problems.append("local-orchestrator must list Agent in tools")
    else:
        if "Agent" in tools:
            problems.append("leaf role must not list Agent in tools")
        if "Agent" not in disallowed:
            problems.append("leaf role must list Agent in disallowedTools")

    if data.get("isolation") == "worktree":
        problems.append("bundled agents must not set isolation: worktree")
    return problems


class Installer:
    def __init__(
        self, mode: str, dry_run: bool, include_companions: bool = True, pstack: Optional[bool] = None
    ) -> None:
        self.mode = mode
        self.dry_run = dry_run
        self.include_companions = include_companions
        # None keeps an installed, enabled pstack updated; True installs or updates
        # it; False leaves it alone for this run.
        self.pstack = pstack
        self.failures: List[str] = []
        self.companion_failures: List[str] = []
        self.script_dir = Path(__file__).resolve().parent
        self.repo_root = self.script_dir.parent
        configured = os.environ.get("CLAUDE_CONFIG_DIR", "").strip()
        home = Path(configured).expanduser() if configured else Path.home() / ".claude"
        self.claude_home = home.resolve()
        self.timestamp = datetime.now().strftime("%Y%m%d%H%M%S")
        self.manifest_path = self.claude_home / MANIFEST_NAME
        self.legacy_manifest_path = self.claude_home / LEGACY_MANIFEST_NAME
        self.backup_root = self.claude_home / BACKUP_DIR_NAME / self.timestamp
        self.global_instructions = self.repo_root / "custom-instructions" / "global-coding-agent-instructions.md"
        self.pointer_source = self.script_dir / "support-only-pointer.md"
        self.target_claude_md = self.claude_home / "CLAUDE.md"
        self.source_agents = self.repo_root / "agents"
        self.source_skills = self.repo_root / "skills"
        self.skill_names = discover_skill_packages(self.source_skills)
        self.managed_roots: Dict[str, Tuple[Path, Path]] = {
            "agents": (self.source_agents, self.claude_home / "agents"),
            "skills": (self.source_skills, self.claude_home / "skills"),
        }
        self.destination_roots: Dict[str, Path] = {
            name: destination for name, (_, destination) in self.managed_roots.items()
        }
        # Releases before the references moved into their skills installed a
        # loose references/ tree. It is recognized only so that a previous
        # manifest can retire unchanged copies; nothing is installed there.
        self.destination_roots["references"] = self.claude_home / "references"

    # ----- output -----------------------------------------------------------

    def say(self, message: str = "") -> None:
        print(message)

    def fail(self, message: str) -> None:
        self.failures.append(message)
        print(message, file=sys.stderr)

    def companion_fail(self, message: str) -> None:
        self.companion_failures.append(message)
        print(message, file=sys.stderr)

    # ----- file primitives ---------------------------------------------------

    @staticmethod
    def sha256(path: Path) -> str:
        digest = hashlib.sha256()
        with path.open("rb") as source:
            for chunk in iter(lambda: source.read(1024 * 1024), b""):
                digest.update(chunk)
        return digest.hexdigest()

    def backup_path_for(self, path: Path) -> Path:
        try:
            relative = path.resolve().relative_to(self.claude_home)
        except ValueError:
            relative = Path(path.name)
        return self.backup_root / relative

    def backup_file(self, path: Path) -> None:
        if not path.is_file():
            return
        backup = self.backup_path_for(path)
        if self.dry_run:
            self.say(f"[dry-run] Would back up {path} -> {backup}")
            return
        self.say(f"Backing up {path} -> {backup}")
        backup.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, backup)

    def copy_file(self, source: Path, destination: Path) -> None:
        if destination.is_file() and self.sha256(source) == self.sha256(destination):
            self.say(f"Unchanged {destination}")
            return
        self.backup_file(destination)
        if self.dry_run:
            self.say(f"[dry-run] Would install {destination}")
            return
        self.say(f"Installing {destination}")
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, destination)

    @staticmethod
    def source_files(root: Path) -> List[Tuple[str, Path]]:
        """Every file under root as (posix relative path, path), byte-order sorted."""
        files = [(path.relative_to(root).as_posix(), path) for path in root.rglob("*") if path.is_file()]
        return sorted(files, key=lambda item: item[0])

    def copy_tree(self, source_root: Path, destination_root: Path) -> None:
        if not source_root.is_dir():
            self.say(f"Skipping missing source directory: {source_root}")
            return
        for relative, source in self.source_files(source_root):
            self.copy_file(source, destination_root / Path(*PurePosixPath(relative).parts))

    # ----- manifest -----------------------------------------------------------

    @staticmethod
    def safe_relative_path(value: str) -> PurePosixPath:
        if not value or any(character in value for character in "\t\r\n"):
            raise ValueError(f"Unsafe managed-file manifest path: {value!r}")
        path = PurePosixPath(value.replace("\\", "/"))
        if path.is_absolute() or any(part in ("", ".", "..") for part in path.parts):
            raise ValueError(f"Unsafe managed-file manifest path: {value!r}")
        return path

    def destination_for(self, entry: ManifestEntry) -> Path:
        if entry.root not in self.destination_roots:
            raise ValueError(f"Unknown managed-file root {entry.root!r}")
        relative = self.safe_relative_path(entry.path)
        root = self.destination_roots[entry.root].resolve()
        destination = root.joinpath(*relative.parts).resolve()
        if root not in destination.parents:
            raise ValueError(f"Managed-file destination escapes {root}: {entry.path!r}")
        return destination

    def build_manifest(self) -> List[ManifestEntry]:
        entries: List[ManifestEntry] = []
        for root_name in sorted(self.managed_roots):
            source_root, _ = self.managed_roots[root_name]
            for relative, source in self.source_files(source_root):
                self.safe_relative_path(relative)
                entries.append(ManifestEntry(root_name, relative, self.sha256(source)))
        return entries

    def read_manifest(self, path: Path) -> Dict[Tuple[str, str], ManifestEntry]:
        if not path.is_file():
            self.say("No previous managed-file manifest found; existing unlisted files will be preserved.")
            return {}
        entries: Dict[Tuple[str, str], ManifestEntry] = {}
        for line_number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
            if not line.strip() or line.startswith("#"):
                continue
            parts = line.split("\t")
            if len(parts) != 3 or not all(parts):
                raise ValueError(f"Malformed managed-file manifest at {path}:{line_number}")
            root, relative, digest = parts
            if root not in self.destination_roots:
                raise ValueError(f"Unknown managed-file root {root!r} at {path}:{line_number}")
            self.safe_relative_path(relative)
            if not re.fullmatch(r"[0-9a-fA-F]{64}", digest):
                raise ValueError(f"Invalid SHA-256 at {path}:{line_number}")
            entry = ManifestEntry(root, relative, digest.lower())
            if entry.key in entries:
                raise ValueError(f"Duplicate managed-file manifest entry {entry.key!r} at {path}:{line_number}")
            entries[entry.key] = entry
        return entries

    def write_manifest(self, entries: List[ManifestEntry]) -> None:
        content = "\n".join([MANIFEST_HEADER, *(f"{e.root}\t{e.path}\t{e.digest}" for e in entries), ""])
        if self.manifest_path.is_file() and self.manifest_path.read_bytes() == content.encode("utf-8"):
            self.say(f"Unchanged {self.manifest_path}")
            return
        self.backup_file(self.manifest_path)
        if self.dry_run:
            self.say(f"[dry-run] Would write managed-file manifest: {self.manifest_path}")
            return
        self.say(f"Writing managed-file manifest: {self.manifest_path}")
        self.manifest_path.parent.mkdir(parents=True, exist_ok=True)
        self.manifest_path.write_bytes(content.encode("utf-8"))

    def verify_managed_files(self, entries: List[ManifestEntry]) -> None:
        if self.dry_run:
            self.say(f"[dry-run] Would verify {len(entries)} managed files against repository SHA-256 hashes.")
            return
        for entry in entries:
            destination = self.destination_for(entry)
            if not destination.is_file():
                raise FileNotFoundError(f"Managed file was not installed: {destination}")
            if self.sha256(destination) != entry.digest:
                raise ValueError(f"Managed file does not match the repository source: {destination}")
        self.say(f"OK managed-file content: {len(entries)}/{len(entries)} exact SHA-256 matches")

    def retire_stale_files(
        self,
        previous: Dict[Tuple[str, str], ManifestEntry],
        current: List[ManifestEntry],
    ) -> None:
        current_keys = {entry.key for entry in current}
        for key, entry in previous.items():
            if key in current_keys:
                continue
            destination = self.destination_for(entry)
            if not destination.is_file():
                self.say(f"Formerly managed file already absent: {destination}")
                continue
            if self.sha256(destination) != entry.digest:
                self.say(f"Preserving customized formerly managed file: {destination}")
                continue
            self.backup_file(destination)
            if self.dry_run:
                self.say(f"[dry-run] Would retire formerly managed file: {destination}")
                continue
            self.say(f"Retiring formerly managed file: {destination}")
            destination.unlink()
            self.remove_empty_parents(destination.parent)

    def remove_empty_parents(self, directory: Path) -> None:
        """Remove now-empty directories left by retirement, stopping at the home."""
        while directory != self.claude_home and self.claude_home in directory.parents:
            try:
                next(directory.iterdir())
                return
            except StopIteration:
                directory.rmdir()
                directory = directory.parent
            except OSError:
                return

    def retire_legacy_manifest(self) -> None:
        if not self.legacy_manifest_path.is_file():
            return
        self.backup_file(self.legacy_manifest_path)
        if self.dry_run:
            self.say(f"[dry-run] Would retire legacy managed-file manifest: {self.legacy_manifest_path}")
            return
        self.say(f"Retiring legacy managed-file manifest: {self.legacy_manifest_path}")
        self.legacy_manifest_path.unlink()

    # ----- CLAUDE.md section --------------------------------------------------

    def add_or_replace_section(self, target: Path, title: str, body: str) -> None:
        existing = target.read_bytes().decode("utf-8") if target.is_file() else ""
        newline = "\r\n" if "\r\n" in existing else "\n"
        lines = existing.splitlines()
        malformed = (
            f"Malformed Coding Agent Playbook — Claude Code Edition markers in {target}; no changes were made."
        )
        pairs: List[Tuple[str, int, int]] = []
        for label, start, end in (
            ("current", START_MARKER, END_MARKER),
            ("legacy", LEGACY_START_MARKER, LEGACY_END_MARKER),
        ):
            starts = [index for index, line in enumerate(lines) if line == start]
            ends = [index for index, line in enumerate(lines) if line == end]
            if starts or ends:
                if len(starts) != 1 or len(ends) != 1 or ends[0] <= starts[0]:
                    raise ValueError(malformed)
                pairs.append((label, starts[0], ends[0]))
        if len(pairs) > 1:
            raise ValueError(malformed)

        body_lines = body.replace("\r\n", "\n").rstrip("\n").split("\n")
        section = [START_MARKER, f"# {title}", "", *body_lines, END_MARKER]
        if pairs:
            label, start_index, end_index = pairs[0]
            if label == "legacy":
                self.say(f"Migrating legacy Coding Agent Playbook markers in {target}")
            content = newline.join(lines[:start_index] + section + lines[end_index + 1 :]) + newline
            action = f"replace the Coding Agent Playbook — Claude Code Edition section in {target}"
        else:
            prefix = existing.rstrip("\r\n")
            content = (prefix + newline + newline if prefix else "") + newline.join(section) + newline
            action = f"append {title} to {target}"

        if content == existing:
            self.say(f"Unchanged {target}")
            return
        self.backup_file(target)
        if self.dry_run:
            self.say(f"[dry-run] Would {action}")
            return
        self.say(f"Writing the {title} section to {target}")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(content.encode("utf-8"))

    # ----- validation ---------------------------------------------------------

    def check_sources(self) -> None:
        missing = [
            path
            for path in (
                self.global_instructions,
                self.pointer_source,
                *(self.source_agents / f"{name}.md" for name in AGENT_NAMES),
                *(self.source_skills / name / "SKILL.md" for name in self.skill_names),
            )
            if not path.is_file()
        ]
        if missing:
            raise FileNotFoundError("Missing playbook source: " + ", ".join(str(path) for path in missing))
        problems = [
            f"{self.source_agents / (name + '.md')}: {problem}"
            for name in AGENT_NAMES
            for problem in check_agent_definition(name, (self.source_agents / f"{name}.md").read_text(encoding="utf-8"))
        ]
        if problems:
            raise ValueError("Agent definition policy violation: " + "; ".join(problems))
        self.validate_skill_references(self.source_skills)

    def validate_skill_references(self, skills_root: Path) -> None:
        # Only the Markdown this release ships is checked, in the source and in the
        # Claude Code home alike. An adopted directory in the home can still hold the
        # user's own files, and those are not the playbook's to judge.
        shipped_markdown = [path for path in packaged_skill_files(self.source_skills) if path.endswith(".md")]
        checked = 0
        for name in self.skill_names:
            skill_root = (skills_root / name).resolve()
            if not skill_root.is_dir():
                raise FileNotFoundError(f"Missing skill package: {skill_root}")
            for relative_markdown in shipped_markdown:
                if not relative_markdown.startswith(f"{name}/"):
                    continue
                markdown = skills_root.joinpath(*PurePosixPath(relative_markdown).parts)
                if not markdown.is_file():
                    continue  # presence is reported by validate_installed
                for match in RESOURCE_PATTERN.finditer(markdown.read_text(encoding="utf-8")):
                    relative_text = match.group("path").rstrip(".,:;)")
                    relative = self.safe_relative_path(relative_text)
                    resolved = skill_root.joinpath(*relative.parts).resolve()
                    if skill_root not in resolved.parents:
                        raise ValueError(f"Skill resource reference escapes package {name!r}: {relative_text}")
                    if not resolved.exists():
                        raise FileNotFoundError(f"Missing skill resource referenced by {markdown}: {relative_text}")
                    checked += 1
        self.say(f"OK skill-local references: {checked} resolved paths under {skills_root}")

    def validate_installed(self) -> None:
        self.say()
        self.say("Validation:")
        if self.dry_run:
            self.say("Dry run only; validation checks are informational.")
        required: List[Path] = [
            self.target_claude_md,
            *(self.claude_home / "agents" / f"{name}.md" for name in AGENT_NAMES),
            # Every file the source packages ship, so a reference or template is
            # verified in the installed home exactly like its SKILL.md.
            *(self.claude_home / "skills" / relative for relative in packaged_skill_files(self.source_skills)),
        ]
        for path in required:
            if self.dry_run:
                self.say(f"[dry-run] Would verify: {path}")
            elif path.is_file():
                self.say(f"OK: {path}")
            else:
                self.fail(f"Missing: {path}")
        if self.dry_run:
            return

        for name in self.skill_names:
            skill = self.claude_home / "skills" / name / "SKILL.md"
            data = parse_frontmatter(skill.read_text(encoding="utf-8"))
            if "name" in data and "description" in data:
                self.say(f"OK frontmatter: {skill}")
            else:
                self.fail(f"Check frontmatter: {skill}")
        for name in AGENT_NAMES:
            agent = self.claude_home / "agents" / f"{name}.md"
            problems = check_agent_definition(name, agent.read_text(encoding="utf-8"))
            if problems:
                for problem in problems:
                    self.fail(f"{agent}: {problem}")
            else:
                self.say(f"OK Claude Code frontmatter, approved default route, perspective/delegated sections, and tool boundary: {agent}")
        self.validate_skill_references(self.claude_home / "skills")

    # ----- companion plugins ----------------------------------------------------

    def refresh_companion_plugins(self) -> None:
        """Install or update every companion plugin to its latest version.

        Claude Code's CLI does the work and inherits CLAUDE_CONFIG_DIR, so it acts
        on the home the playbook was just installed into. Each companion's
        marketplace is refreshed or added first, so the install or update reads the
        publisher's current catalog. No `--yes` is ever passed: a plugin whose
        marketplace asks to run a command still needs a person to accept it. A
        failure is reported per companion and the remaining companions still run.
        """
        self.say()
        self.say("Companion plugins:")
        self.say(
            "The companion plugins are not part of this playbook. Claude Code downloads each one from its "
            "publisher's marketplace, at the latest version that marketplace lists."
        )
        cli = shutil.which("claude")
        requested = [companion for companion in COMPANIONS if not companion.optional or self.pstack is True]
        ids = ", ".join(companion.plugin_id for companion in requested)
        if self.dry_run:
            if cli:
                self.say(
                    f"[dry-run] Would refresh or add each companion's marketplace, then install or update "
                    f"{ids} to the latest version with {cli}."
                )
                for companion in COMPANIONS:
                    if companion in requested:
                        continue
                    if self.pstack is False:
                        self.say(f"[dry-run] --without-pstack: {companion.plugin_id} would be left alone.")
                    else:
                        self.say(
                            f"[dry-run] {companion.plugin_id} is optional: a real run would update it only if it is "
                            f"already installed at user scope and enabled, and would install it only "
                            "with --with-pstack (-WithPstack with install.ps1)."
                        )
            else:
                self.say(
                    "[dry-run] The Claude Code CLI ('claude') is not on PATH, so a real run would not install or "
                    "update the companion plugins. Install Claude Code, or pass --skip-companions "
                    "(-SkipCompanions with install.ps1)."
                )
            return
        if not cli:
            self.companion_fail(
                "The Claude Code CLI ('claude') is not on PATH, so no companion plugin was installed or updated. "
                "Install Claude Code and run the installer again, use the commands in INSTALL.md, Companion "
                "Plugins, or pass --skip-companions (-SkipCompanions with install.ps1) to skip this step."
            )
            return
        self.say(f"Claude Code CLI: {cli}")
        plugins = self.cli_json(cli, ["plugin", "list", "--json"])
        if plugins is None:
            return
        marketplaces = self.cli_json(cli, ["plugin", "marketplace", "list", "--json"])
        if marketplaces is None:
            return
        by_name = {str(entry.get("name")): entry for entry in marketplaces}
        outcomes = [
            self.refresh_companion(cli, companion, plugins, by_name)
            for companion in COMPANIONS
            if companion in requested or self.track_optional(companion, plugins)
        ]
        self.warn_about_standalone_copies()
        # `claude plugin update` also exits 0 when the plugin is already at its
        # latest version, so an "updated" outcome includes that case; the CLI's
        # own output above says which one happened.
        labels = {
            "installed": "installed",
            "updated": "updated or already current",
            "skipped": "skipped",
            "failed": "failed",
        }
        counts = ", ".join(f"{outcomes.count(outcome)} {label}" for outcome, label in labels.items())
        self.say(f"Companion plugins: {counts}.")
        if "installed" in outcomes or "updated" in outcomes:
            self.say("If a companion above was installed or updated, restart Claude Code so it loads.")

    def refresh_companion(
        self,
        cli: str,
        companion: Companion,
        plugins: List[Dict[str, object]],
        marketplaces: Dict[str, Dict[str, object]],
    ) -> str:
        """Bring one companion to its latest version; return its outcome."""
        installed = any(
            entry.get("id") == companion.plugin_id and entry.get("scope") == "user" for entry in plugins
        )
        # A plugin enabled on claude.ai, for example from the Anthropic Directory,
        # is listed as <name>@synced. An installed marketplace copy with the same
        # name would load instead of it, so none is added over the user's choice.
        synced = any(entry.get("id") == f"{companion.plugin}@synced" for entry in plugins)
        if synced and not installed:
            self.say(
                f"Skipping {companion.plugin_id}: {companion.plugin} is synced from claude.ai, so no marketplace "
                "copy is added over it. Its claude.ai listing provides its latest version."
            )
            return "skipped"
        # The same plugin installed from another marketplace stays the user's
        # choice; a second copy from the publisher's marketplace would duplicate it.
        elsewhere = sorted(
            str(entry.get("id"))
            for entry in plugins
            if str(entry.get("id", "")).startswith(f"{companion.plugin}@")
            and entry.get("id") not in (companion.plugin_id, f"{companion.plugin}@synced")
            and entry.get("scope") == "user"
        )
        if elsewhere and not installed:
            self.say(
                f"Skipping {companion.plugin_id}: {companion.plugin} is already installed as {', '.join(elsewhere)}, "
                "so no second copy is added. Update that copy with: claude plugin update <plugin>@<marketplace>"
            )
            return "skipped"
        marketplace = marketplaces.get(companion.marketplace)
        if marketplace is None:
            if not self.run_cli(cli, ["plugin", "marketplace", "add", companion.source]):
                return "failed"
        elif not marketplace_matches(marketplace, companion.source):
            self.say(
                f"Skipping {companion.plugin_id}: the {companion.marketplace} marketplace is configured from another "
                f"source, not {companion.source}, so it is left unchanged."
            )
            return "skipped"
        elif not self.run_cli(cli, ["plugin", "marketplace", "update", companion.marketplace]):
            return "failed"
        action = "update" if installed else "install"
        if not self.run_cli(cli, ["plugin", action, companion.plugin_id, "--scope", "user"]):
            return "failed"
        if synced:
            self.say(
                f"Note: {companion.plugin} is also synced from claude.ai; Claude Code loads this marketplace copy "
                "instead of the synced one."
            )
        return "updated" if installed else "installed"

    def track_optional(self, companion: Companion, plugins: List[Dict[str, object]]) -> bool:
        """Whether an optional companion nobody requested this run is kept updated.

        Only an enabled user-scope install from the publisher's marketplace is
        tracked. The line printed here is not a companion outcome, so it does not
        count toward the totals.
        """
        if self.pstack is False:
            self.say(f"Leaving {companion.plugin_id} alone (--without-pstack).")
            return False
        entries = [entry for entry in plugins if entry.get("id") == companion.plugin_id and entry.get("scope") == "user"]
        if any(entry.get("enabled") is not False for entry in entries):
            return True
        if entries:
            self.say(f"{companion.plugin_id} is installed but disabled, so it is left alone.")
        else:
            self.say(
                f"{companion.plugin_id} is optional and was not requested; pass --with-pstack "
                "(-WithPstack with install.ps1) to install it."
            )
        return False

    def report_skill_listing(self) -> None:
        """Print the size of the playbook's skill names and descriptions.

        Claude Code lists every skill the model can invoke, with its description,
        within one budget that every installed skill shares, and drops the
        descriptions of the least-used skills when the listing exceeds it. This
        step only reads the sources and never changes the exit code.
        """
        total = 0
        listed = 0
        for name in self.skill_names:
            data = parse_frontmatter((self.source_skills / name / "SKILL.md").read_text(encoding="utf-8"))
            if data.get("disable-model-invocation", "").lower() == "true":
                continue
            listed += 1
            total += len(name) + len(data.get("description", "").strip("\"'"))
        self.say()
        self.say(
            f"Skill listing: the playbook's {listed} skills carry about {total:,} characters of names and "
            "descriptions. Claude Code shares one listing budget across all skills and drops the descriptions of "
            "the least-used ones when it is exceeded. Run /doctor in a session to check; INSTALL.md, Skill "
            "Listing Budget, describes the settings."
        )

    def warn_about_standalone_copies(self) -> None:
        for companion in COMPANIONS:
            for name in companion.skill_dirs:
                copy = self.claude_home / "skills" / name
                if name not in self.skill_names and (copy / "SKILL.md").is_file():
                    self.say(
                        f"Warning: {copy} is a standalone copy of {companion.plugin}. It loads alongside the plugin "
                        "and never updates; remove it so only the latest version is active."
                    )

    def cli_environment(self) -> Dict[str, str]:
        environment = dict(os.environ)
        # This run trims CLAUDE_CONFIG_DIR and expands a leading "~"; Claude Code is
        # not documented to do either. Whenever that could matter, hand the CLI the
        # home this run resolved, so both act on the same home.
        configured = environment.get("CLAUDE_CONFIG_DIR")
        if configured is not None:
            if not configured.strip():
                del environment["CLAUDE_CONFIG_DIR"]
            elif configured != configured.strip() or configured.startswith("~"):
                environment["CLAUDE_CONFIG_DIR"] = str(self.claude_home)
        # A moved or private repository must fail fast instead of waiting at a git
        # credential prompt that an unattended install would never answer.
        environment.setdefault("GIT_TERMINAL_PROMPT", "0")
        return environment

    def run_cli(self, cli: str, args: List[str]) -> bool:
        display = "claude " + " ".join(args)
        self.say(f"Running: {display}")
        try:
            result = subprocess.run([cli, *args], env=self.cli_environment(), timeout=CLI_TIMEOUT_SECONDS, check=False)
        except (OSError, subprocess.TimeoutExpired) as error:
            self.companion_fail(f"{display} did not complete: {error}")
            return False
        if result.returncode != 0:
            self.companion_fail(f"{display} exited with code {result.returncode}.")
            return False
        return True

    def cli_json(self, cli: str, args: List[str]) -> Optional[List[Dict[str, object]]]:
        display = "claude " + " ".join(args)
        # Files rather than pipes: when a command times out, only the direct child
        # is stopped. On Windows a claude.cmd wrapper's own child would keep a pipe
        # open, and reading the pipe would wait past the timeout.
        with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
            try:
                result = subprocess.run(
                    [cli, *args],
                    env=self.cli_environment(),
                    timeout=CLI_TIMEOUT_SECONDS,
                    stdout=out,
                    stderr=err,
                    check=False,
                )
            except (OSError, subprocess.TimeoutExpired) as error:
                self.companion_fail(f"{display} did not complete: {error}")
                return None
            out.seek(0)
            err.seek(0)
            stdout = out.read().decode("utf-8", errors="replace")
            stderr = err.read().decode("utf-8", errors="replace")
        if result.returncode != 0:
            detail = (stderr or stdout).strip()
            self.companion_fail(f"{display} exited with code {result.returncode}" + (f": {detail}" if detail else "."))
            return None
        try:
            data = json.loads(stdout)
        except json.JSONDecodeError as error:
            self.companion_fail(f"{display} did not print JSON: {error}")
            return None
        if not isinstance(data, list):
            self.companion_fail(f"{display} printed {type(data).__name__} JSON, not a list.")
            return None
        return [entry for entry in data if isinstance(entry, dict)]

    # ----- run ----------------------------------------------------------------

    def run(self) -> int:
        self.say("Coding Agent Playbook — Claude Code Edition installer")
        self.say(f"Mode: {self.mode}")
        self.say(f"Repository: {self.repo_root}")
        self.say(f"CLAUDE_HOME: {self.claude_home}")
        self.say(f"Managed-file manifest: {self.manifest_path}")
        self.say(f"Skill packages found: {len(self.skill_names)} ({', '.join(self.skill_names)})")
        if self.dry_run:
            self.say("Dry run: nothing will be created, changed, or removed.")

        self.check_sources()
        current = self.build_manifest()
        previous_manifest_path = self.manifest_path
        if not self.manifest_path.is_file() and self.legacy_manifest_path.is_file():
            previous_manifest_path = self.legacy_manifest_path
            self.say(f"Migrating legacy managed-file manifest: {self.legacy_manifest_path}")
        previous = self.read_manifest(previous_manifest_path)

        if self.mode == "full":
            body = self.global_instructions.read_text(encoding="utf-8")
            title = FULL_TITLE
        else:
            body = self.pointer_source.read_text(encoding="utf-8")
            title = POINTER_TITLE
        self.add_or_replace_section(self.target_claude_md, title, body)

        for root_name in sorted(self.managed_roots):
            source_root, destination_root = self.managed_roots[root_name]
            self.copy_tree(source_root, destination_root)
        self.verify_managed_files(current)
        self.retire_stale_files(previous, current)
        self.write_manifest(current)
        self.retire_legacy_manifest()
        self.validate_installed()
        self.report_skill_listing()

        if not self.include_companions:
            companion_note = (
                "Companion plugins skipped (--skip-companions). They are not part of this playbook: download "
                "each one from its official source at its latest version, as INSTALL.md, Companion Plugins, "
                "describes."
            )
        elif self.failures:
            companion_note = "Companion plugins were not installed or updated, because the playbook install did not validate."
        else:
            companion_note = ""
            self.refresh_companion_plugins()

        self.say()
        if not self.dry_run and self.backup_root.is_dir():
            self.say(f"Backups for this run: {self.backup_root}")
        if companion_note:
            self.say(companion_note)
        if self.failures:
            self.say()
            print(
                f"Install finished with {len(self.failures)} validation failure(s). Review the messages above.",
                file=sys.stderr,
            )
            return 1
        if self.companion_failures:
            self.say()
            print(
                f"The playbook files are installed and verified, but {len(self.companion_failures)} companion "
                "plugin step(s) failed. Fix the cause above and run the installer again, or pass "
                "--skip-companions (-SkipCompanions with install.ps1) to skip this step.",
                file=sys.stderr,
            )
            return COMPANION_FAILURE_EXIT
        if self.dry_run:
            self.say("Dry run complete. No files were changed.")
        else:
            self.say(
                "Install complete. Restart Claude Code or start a new session if needed "
                "so new instructions, skills, and subagents are loaded."
            )
        return 0


def parse_args(argv: Optional[Iterable[str]] = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="install.py",
        description="Install or update the Coding Agent Playbook — Claude Code Edition into the Claude Code home.",
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--full",
        action="store_true",
        help="Install or update the global instructions, skill packages, and subagents (the default).",
    )
    mode.add_argument(
        "--support-only",
        action="store_true",
        help=(
            "Install the support pointer, skill packages, and subagents without the full global "
            "instructions, for users whose global instructions already live in CLAUDE.md."
        ),
    )
    parser.add_argument("--dry-run", action="store_true", help="Report every step without creating or changing any file.")
    parser.add_argument(
        "--skip-companions",
        action="store_true",
        help="Do not install or update the companion plugins. Both modes install or update them by default.",
    )
    pstack = parser.add_mutually_exclusive_group()
    pstack.add_argument(
        "--with-pstack",
        dest="pstack",
        action="store_true",
        default=None,
        help="Also install the optional pstack companion plugin (pstack@cursor-plugins); later installs keep it updated while it is installed and enabled.",
    )
    pstack.add_argument(
        "--without-pstack",
        dest="pstack",
        action="store_false",
        help="Leave the optional pstack companion alone for this run without removing it.",
    )
    args = parser.parse_args(list(argv) if argv is not None else None)
    if args.pstack is not None and args.skip_companions:
        parser.error("--with-pstack and --without-pstack apply to the companion step, which --skip-companions turns off.")
    return args


def main(argv: Optional[Iterable[str]] = None) -> int:
    if sys.version_info < (3, 8):
        print("ERROR: Python 3.8 or newer is required.", file=sys.stderr)
        return 1
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            # Line buffering keeps progress on stdout, errors on stderr, and the
            # output of each `claude` command in order when the output is captured.
            stream.reconfigure(errors="replace", line_buffering=True)
    args = parse_args(argv)
    mode = "support-only" if args.support_only else "full"
    try:
        return Installer(
            mode=mode, dry_run=args.dry_run, include_companions=not args.skip_companions, pstack=args.pstack
        ).run()
    except (OSError, ValueError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
