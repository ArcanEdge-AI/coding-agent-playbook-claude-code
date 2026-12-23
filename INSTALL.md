# Install Coding Agent Playbook — Claude Code Edition

This file is written for both humans and AI coding agents.

The intended experience is:

```text
Install this repo into my Claude Code setup:
https://github.com/ArcanEdge-AI/coding-agent-playbook-claude-code

Follow INSTALL.md. Use full install unless I explicitly ask for support-only mode.
Preserve my existing files with backups and report exactly what changed.
Let the installer download the companion plugins INSTALL.md lists from their
official sources and install or update each one to its latest version. Skip the
optional pstack unless I ask for it.
```

## What Gets Installed

A full install creates or updates this user-level structure:

```text
$CLAUDE_HOME/
  CLAUDE.md
  .coding-agent-playbook-claude-code-managed-files.tsv
  .coding-agent-playbook-backups/<timestamp>/   # backups of anything replaced
  agents/
    local-orchestrator.md
    read-only-explorer.md
    senior-reviewer.md
    docs-researcher.md
    test-triager.md
    isolated-worker.md
  skills/
    feature-branch-lifecycle/
      SKILL.md
      references/
        branching-rule.md
    subagent-orchestration/
      SKILL.md
      references/
        model-routing.md
        subagents.md
    task-graph-orchestration/
      SKILL.md
      references/templates/task-graph.md
    worktree-lifecycle/
      SKILL.md
      references/
        worktrees.md
        templates/worktree-manifest.md
    multi-session-coordination/
      SKILL.md
      references/
        multi-session-coordination.md
        templates/active-work-record.md
    handoff/
      SKILL.md
      references/
        context-contract.md
    reference-doc-routing/
      SKILL.md
      references/
        README.md
        engineering-design.md
        reference-doc-routing.md
        runtime-resources.md
        Software_Development_Glossary.md
        templates/
          repository-CLAUDE.md
          architecture.md
          testing.md
          security.md
          design-system.md
          release.md
          api-contracts.md
          data-model.md
    legacy-path-retirement/
      SKILL.md
      references/
        retirement.md
    senior-code-review/
      SKILL.md
    session-cleanup/
      SKILL.md
      references/
        post-session-cleanup-methodology.md
    local-ci-preflight/
      SKILL.md
      assets/
        LOCAL_VALIDATION.template.md
        claude-md-local-validation.md
        git-staging/
          block-unscoped-git-add.py
          settings.json
      references/
        preflight.md
        project-hooks.md
    aws-local-preflight/
      SKILL.md
      assets/
        LOCAL_VALIDATION.aws.template.md
      references/
        moto-boundaries.md
    model-upgrade-review/
    multi-role-repo-review/
    repository-assessment/
    technical-debt-auditor/
    platform-documentation/
    production-pass-orchestrator/
    production-readiness-report/
    production-api-integration/          # and the ten other production-* specialist lanes
```

The last group is shown by directory only. The repository's `README.md` shows each package's layout, and the repository's `skills/` directory is the complete file list. Third-party and separately maintained skills are not bundled: they download separately from their official sources, at their latest versions, as [companion plugins](#companion-plugins). An install in either mode installs or updates them through Claude Code's own plugin commands, so Claude Code manages their files, not the playbook's manifest.

Every skill is a self-contained package: its `SKILL.md` and every reference or template it depends on install together under the skill's own directory, and a path written inside a skill resolves against that skill's package root. There is no top-level `references/` directory in the Claude Code home; the `reference-doc-routing` skill packages the catalog of the workflow skills' references and templates by owning skill, and each domain skill names its own resources in its `SKILL.md`.

Path resolution:

- `CLAUDE_HOME`: use `$CLAUDE_CONFIG_DIR` if set, otherwise `~/.claude`. This is the same resolution Claude Code uses for its home directory.
- On Windows, `~/.claude` means `%USERPROFILE%\.claude`; the installer resolves it itself.
- A POSIX build of Python on Windows, such as the `python` that MSYS2 or Cygwin installs under `/usr/bin`, resolves `~` from `HOME` instead, and outside Git Bash `HOME` is often not your Windows profile. Set `CLAUDE_CONFIG_DIR` before you run the installer with such a Python, so the installer and Claude Code use the same home.

## Install Modes

### Full install

Use this for normal installs and every normal update. It is the default when no mode flag is provided.

Full install:

- installs the global coding-agent instructions into `$CLAUDE_HOME/CLAUDE.md`
- copies the custom Claude Code subagent definitions into `$CLAUDE_HOME/agents/`
- copies every complete skill package, references and templates included, into `$CLAUDE_HOME/skills/`
- then installs or updates the companion plugins to their latest versions through Claude Code's `claude plugin` commands, unless you pass `--skip-companions` (`-SkipCompanions`); see [What a full install does](#what-a-full-install-does)

The global instruction body is always installed inside one clearly marked Coding Agent Playbook — Claude Code Edition section. Content outside the markers is preserved. The installer adds the marked section when both markers are absent, or replaces exactly one well-ordered marked section after a timestamped backup. If only one marker exists, either marker is duplicated, or the end appears before the start, it stops without writing the file. A legacy `claude-code-agent-playbook` marker pair is migrated in place.

Any file the installer replaces is first copied to `$CLAUDE_HOME/.coding-agent-playbook-backups/<timestamp>/`, mirroring its relative path. Backups are deliberately kept out of `agents/` and `skills/` so those trees contain only managed files.

A skill directory that already exists under the same name as a playbook skill, but was never installed by the playbook — a standalone skill you added yourself — is adopted: each file the package ships replaces the existing file of that name, which is backed up first when it differs; files the package does not ship are left where they are; and from then on the manifest manages the package's files. Skills the playbook does not ship are never touched. If you installed a standalone copy of a skill that a later release ships under the same name, the update adopts that directory this way. Check the run's backup folder if you had customized it.

After a successful run, the installer writes `$CLAUDE_HOME/.coding-agent-playbook-claude-code-managed-files.tsv` with every managed support-file path and source SHA-256. On later runs, files removed from the repository are backed up and retired only when they still match the previously installed hash. Customized formerly managed files are preserved and reported. Files that were never recorded as playbook-managed are never removed. An existing `.claude-code-agent-playbook-managed-files.tsv` is migrated automatically after a successful update.

Earlier releases installed a loose `$CLAUDE_HOME/references/` tree. An update from one of those releases retires each of those files the same way: backed up and removed when it still matches the hash recorded at install time, preserved with a warning when it was customized. The installer never creates a top-level `references/` directory.

The first manifest-aware update has no previous ownership record, so it safely preserves existing unlisted files. Subsequent updates can distinguish unchanged retired files from user customizations.

The installer validates its sources before it writes anything, so a missing or policy-violating source file leaves the Claude Code home untouched. It does not roll back, though: if the filesystem itself fails partway through copying — a permission error, a full disk — the run exits non-zero with some managed files already updated and others not. No content is lost, because every replaced file is backed up first, and re-running a successful install completes the update.

### Support-only install

Use this only when the user explicitly requests support-only mode and confirms that the full global instructions already live in their global `CLAUDE.md` manually. Do not infer support-only mode merely because an older installation or an existing `CLAUDE.md` is present.

Support-only install:

- does not duplicate the full global instructions into `$CLAUDE_HOME/CLAUDE.md`
- adds only the short pointer section from `install/support-only-pointer.md`
- still copies the skill packages and custom Claude Code subagent definitions
- still updates the managed-file manifest and safely retires unchanged files removed from later playbook releases
- installs or updates the companion plugins like a full install, unless you pass `--skip-companions` (`-SkipCompanions`)

Support-only reruns use the same marker validation and replacement rules, so installed pointers update without duplicating user-authored content.

### Dry run

`--dry-run` (or `-DryRun`) runs every step, reports what it would do with `Would install`, `Would back up`, and `Would retire` wording, creates or changes nothing — not even the Claude Code home — and runs no `claude` command. Without reading the installed plugins, it says that a real run would refresh or add each companion's marketplace and install or update each companion. Without `--with-pstack`, it says that a real run would update `pstack@cursor-plugins` only if it is already installed at user scope and enabled. It ends with `Dry run complete. No files were changed.`

### What installing does not run

The installer copies files and, in either mode, runs Claude Code's own `claude plugin` commands for the companion plugins. It runs no bundled script and configures no hooks itself, although a companion plugin can bring its own. These come from elsewhere:

- **Companion plugins.** They are part of the full setup, but this repository does not include them: each one downloads from its official source. An install in either mode does that and moves each companion to its latest version on every run. Impeccable brings its own hooks, so read [Using companions with this playbook](#using-companions-with-this-playbook) before an unattended install. See [Companion Plugins](#companion-plugins).
- **Python for helper scripts.** `platform-documentation`, `technical-debt-auditor`, and `production-readiness-report` ship standard-library Python helpers that need Python 3.9 or later. A skill runs one only when its workflow calls for it, under that session's permissions. `repository-assessment` ships standard-library Python setup scripts that need Python 3.10 or later, plus parser helpers that use the project's own TypeScript compiler or an installed Go 1.18+ toolchain; it runs them only for authorized setup.
- **Local AWS emulation.** `aws-local-preflight` expects the project to supply Moto. The skill does not install it, start shared services, or call AWS.
- **A code-knowledge-graph tool, optionally.** `technical-debt-auditor` uses one, such as GitNexus, when the session already has it, and works without it.

## Human Install

The installer is one standard-library Python script, `install/install.py`, and needs Python 3.8 or newer with no third-party packages. `install/install.sh` and `install/install.ps1` are thin launchers that find Python and run the same file with the same arguments, so use whichever entry point is convenient.

### macOS / Linux / WSL

```bash
git clone https://github.com/ArcanEdge-AI/coding-agent-playbook-claude-code.git
cd coding-agent-playbook-claude-code
python3 install/install.py --full
```

The launcher form is equivalent:

```bash
bash install/install.sh --full
```

Support-only mode:

```bash
python3 install/install.py --support-only
```

Dry run:

```bash
python3 install/install.py --full --dry-run
```

### Windows

```powershell
git clone https://github.com/ArcanEdge-AI/coding-agent-playbook-claude-code.git
cd coding-agent-playbook-claude-code
py -3 install/install.py --full
```

The launcher form is equivalent:

```powershell
pwsh -ExecutionPolicy Bypass -File install/install.ps1 -Full
```

Support-only mode:

```powershell
pwsh -ExecutionPolicy Bypass -File install/install.ps1 -SupportOnly
```

Dry run:

```powershell
pwsh -ExecutionPolicy Bypass -File install/install.ps1 -Full -DryRun
```

## Agent Install Instructions

When an AI coding agent is asked to install this repository, it should:

1. Clone or fetch the repository from the provided URL.
2. Read this `INSTALL.md` file first.
3. Resolve `CLAUDE_HOME`.
4. Inspect existing target files before writing.
5. Back up any existing file before changing it.
6. Use full install for both installation and update unless the user explicitly asks for support-only mode. Existing global instructions, markers, or support files are not permission to change modes.
7. Run `install/install.py` (directly, or through a launcher) so the complete skill packages and custom Claude Code subagent definitions land in the expected user-level locations.
8. Validate the installed files and Claude Code YAML frontmatter. The installer does this and exits non-zero on failure — check the exit code, do not just read the output. Exit code 1 means the playbook install failed or did not validate, and the companion step did not run. Exit code 2 means the arguments were invalid and nothing was changed. Exit code 3 means the playbook files are installed and verified, but a companion plugin step failed.
9. Let the installer install or update the companion plugins, which download from their official sources rather than this repository. Both install modes do this by default, after the playbook files validate. Install the optional pstack companion only when the user asks for it, with `--with-pstack` (`-WithPstack`). Allow it when the user's request includes the companions, as the install prompt above does; otherwise run the installer with `--skip-companions` (`-SkipCompanions`), list the companions, and ask first. When the installer did not handle them — a skip, or no `claude` CLI on `PATH` — and the user's request covers them, use the commands under [Companion Plugins](#companion-plugins): check `claude plugin list`, install a missing companion, and update an installed one after refreshing its marketplace, so every companion ends on its latest version. Do not add a marketplace copy of a companion that `claude plugin list` shows only as `<plugin>@synced`, which means it was enabled on claude.ai, for example from the Anthropic Directory, or that is installed from another marketplace; report it instead, as the installer does. Never pin a version, never pass `--yes` on the user's behalf, and never copy a plugin into `$CLAUDE_HOME/skills/`. Tell the user to restart Claude Code so updated plugins load.
10. Report exactly what changed, what was skipped, and where backups were written, with each companion's result reported separately from the playbook install.

Do not modify arbitrary repositories during installation. Only use a temporary clone of this repository and user-level Claude Code configuration locations.

## First-run hook setup

Both install modes ship the [project hook procedure](skills/local-ci-preflight/references/project-hooks.md) and its Git staging starter with `local-ci-preflight`. The installer copies them as skill resources; it configures no hook. A hook is set up and activated separately, in the project that needs the rule.

1. After installation, open the target repository in Claude Code. Use the [first guardrail prompt](README.md#set-up-your-first-guardrail) with a concrete failure, or try the staging pilot in a disposable repository.
2. Review the script and the hook definition Claude prepared before Claude writes the definition into a settings file. Claude Code applies a settings edit to a running session, so in a trusted folder the hook takes effect as soon as it is written. Project hooks live in `.claude/settings.json`, which the repository shares, or `.claude/settings.local.json`, which stays on your machine. `/hooks` lists every configured hook and where it comes from. In an interactive session, project hooks run only after you accept the workspace trust dialog for the folder.
3. Ask Claude to run the rejected and the allowed cases through Claude Code, and check the resulting state. A copied script, a listed hook, and a verified hook are different states.

## Companion Plugins

The full setup includes four companion plugins and an optional fifth, pstack, but this repository does not bundle them, so each one is downloaded separately from its official Claude distribution. That way each keeps its own license, notices, and updates. Always take a companion's latest version: install its current release, then update it on every playbook install or update. An install in either mode does both for you, as [What a full install does](#what-a-full-install-does) describes; the commands after that section are for runs with `--skip-companions` and machines without the `claude` CLI on `PATH`. Never pin a version, and never keep a copied older release. Each project's marketplace manifest, pstack's included, was checked on 2026-12-23, and the Anthropic Directory listings on 2026-11-03; each project's own listing is the source of truth. [THIRD_PARTY.md](THIRD_PARTY.md) credits each one.

| Companion | What it adds | Official Claude distribution |
| --- | --- | --- |
| Intuitive Software Design (ArcanEdge AI, Apache-2.0) | Design, review, and evaluation skills for screens, workflows, navigation, forms, and product behavior | The `arcanedge-plugins` marketplace in [ArcanEdge-AI/intuitive-software-design](https://github.com/ArcanEdge-AI/intuitive-software-design); also listed in the Anthropic Directory |
| Impeccable (Paul Bakaus, Apache-2.0) | Frontend design commands, design critique and audit, and anti-pattern detection | The `impeccable` marketplace in [pbakaus/impeccable](https://github.com/pbakaus/impeccable) |
| Taste (Leonxlnx, MIT) | Art direction for websites, product pages, dashboards, and app screens, checked in a real browser; provides the `design-taste-frontend` skill, which the optional [site briefs](claude-prompts/taste-sites.md) call for new sites and redesigns, and the `taste-copywriting` skill for website and interface copy | The `taste-skill` marketplace in [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) |
| Humanizer (blader, MIT) | Editing AI-sounding prose without changing what it says | The `humanizer` marketplace in [blader/humanizer](https://github.com/blader/humanizer); also listed in the Anthropic Directory |
| pstack (Lauren Tan, MIT) — optional, installed only with `--with-pstack` (`-WithPstack`) | Engineering workflow skills that you invoke by name; only `setup-pstack` can be chosen automatically | The `cursor-plugins` marketplace in [cursor/plugins](https://github.com/cursor/plugins), plugin `pstack` |

### What a full install does

After the playbook files install and validate, a full install runs Claude Code's own `claude plugin` commands in the same Claude Code home, because they inherit `CLAUDE_CONFIG_DIR`. A support-only install runs the same step. It includes pstack only as [Optional: pstack](#optional-pstack) describes. For each companion, it does the following:

1. It reads what is installed and configured, with `claude plugin list --json` and `claude plugin marketplace list --json`.
2. It leaves the companion alone, and says so, when Claude Code lists it only as `<plugin>@synced`, which means it was enabled on claude.ai, for example from the Anthropic Directory. It also leaves alone a companion installed from another marketplace. A copy from the publisher's marketplace would duplicate either one.
3. It refreshes the publisher's marketplace with `claude plugin marketplace update <marketplace>`, or adds it with `claude plugin marketplace add <owner>/<repository>` when it is not configured. When a marketplace of that name is configured from another source, it leaves that marketplace and the companion unchanged.
4. It updates an installed companion with `claude plugin update <plugin>@<marketplace> --scope user`, or installs a missing one with `claude plugin install <plugin>@<marketplace> --scope user`.

The installer never passes `--yes`. A plugin whose marketplace declares a command to run therefore still needs a person to accept it, and an unattended run fails that step instead. The installer sets `GIT_TERMINAL_PROMPT=0` unless you set it yourself, so a moved or private repository fails instead of waiting for credentials, and it stops any command still running after ten minutes. A failure in one companion does not stop the others. When the `claude` CLI is on `PATH` and its plugin lists can be read, the run ends with a warning for any standalone copy under `$CLAUDE_HOME/skills/`, a count of companions installed, updated or already current, skipped, and failed, and a reminder to restart Claude Code when a companion was installed or updated. `claude plugin update` also succeeds when a plugin is already at its latest version, so the CLI's own output for each companion says which of the two happened.

| Exit code | Meaning |
| --- | --- |
| 0 | Everything requested succeeded. |
| 1 | The playbook install failed or did not validate. The companion step did not run. |
| 2 | The arguments were invalid, for example `--with-pstack` together with `--without-pstack` or `--skip-companions`. Nothing was changed. |
| 3 | The playbook files are installed and verified, but a companion step failed. Fix the reported cause and run the installer again, or pass `--skip-companions` (`-SkipCompanions`). |

Pass `--skip-companions` (`-SkipCompanions`) to leave the companions alone, for example to review a plugin's hooks before you install it. A dry run reports this step without running any `claude` command.

### Install the latest version

To install a companion yourself, add the publisher's marketplace in the Claude Code CLI, then install the plugin from it. If a marketplace is already configured, refresh it with `claude plugin marketplace update <marketplace>` before installing, so the install reads the publisher's current catalog rather than an old copy.

```bash
claude plugin marketplace add ArcanEdge-AI/intuitive-software-design
claude plugin install intuitive-software-design@arcanedge-plugins
```

```bash
claude plugin marketplace add pbakaus/impeccable
claude plugin install impeccable@impeccable
```

```bash
claude plugin marketplace add Leonxlnx/taste-skill
claude plugin install taste-skill@taste-skill
```

```bash
claude plugin marketplace add blader/humanizer
claude plugin install humanizer@humanizer
```

### Update to the latest version

When the installer did not update the companions for you, run this on every playbook install or update. `claude plugin marketplace update` with no name refreshes every configured marketplace, and `claude plugin update` then moves each installed companion to its latest version. Run the update line for each companion that `claude plugin list` shows, and install any missing companion with the commands under [Install the latest version](#install-the-latest-version). Restart Claude Code to load the updated plugins.

```bash
claude plugin marketplace update
claude plugin update intuitive-software-design@arcanedge-plugins
claude plugin update impeccable@impeccable
claude plugin update taste-skill@taste-skill
claude plugin update humanizer@humanizer
```

These are Claude Code's own plugin commands, as `claude plugin --help` describes them in Claude Code 2.1.330, applied to each project's published `.claude-plugin/marketplace.json`. Their exit codes and repeat runs were checked on 2026-12-04 against a local test marketplace in a temporary Claude Code home. The `claude plugin list --json` and `claude plugin marketplace list --json` fields the installer reads, including `<plugin>@synced` entries and a GitHub marketplace's `repo`, were observed on a working installation; the `url` field of a git or URL marketplace comes from the Claude Code documentation. The repository's validator tests the installer's command sequence against a stub. On 2026-12-04, a real full install through the installer, into a temporary Claude Code home, added the four publishers' marketplaces from GitHub and installed the four plugins at user scope; a repeat run refreshed each marketplace and reported each plugin already at its latest version. Inside a session, the `/plugin` command does the same. Confirm each result with `claude plugin list`, which lists installed plugins with each one's version, scope, and status; a cached directory alone does not prove an installation.

### Optional: pstack

pstack is Lauren Tan's collection of engineering workflow skills. Its publisher ships it as the `pstack` plugin in the `cursor-plugins` Claude Code marketplace, which the [cursor/plugins](https://github.com/cursor/plugins) repository publishes. That marketplace lists other plugins too; the installer installs only pstack. Because pstack is optional, an install adds it only when you ask:

```bash
python3 install/install.py --full --with-pstack
```

With the PowerShell launcher, pass `-WithPstack`.

- **First install.** The companion step refreshes or adds the `cursor-plugins` marketplace and installs `pstack@cursor-plugins` at user scope, the same way it handles the other companions.
- **Updates.** A later install updates an enabled `pstack@cursor-plugins` to its latest version without `--with-pstack`, and leaves a disabled one alone. With `--with-pstack`, the installer updates an installed copy even when it is disabled, and does not enable it. Pass `--without-pstack` (`-WithoutPstack`) to leave pstack alone for one run.
- **Another copy.** A `pstack` plugin installed from another marketplace is a different package. The installer skips pstack, names the other copy, and adds no second one. To use the publisher's release instead, uninstall the other copy first.
- **Invocation.** When checked on 2026-12-23, pstack shipped 60 skills, and only `setup-pstack` could be chosen automatically. Every other pstack skill sets `disable-model-invocation: true`, so it runs only when you invoke it. It also shipped two subagents, `comment-sicko` and `poteto-agent`, and no hooks or MCP servers.
- **Removal.** Run `claude plugin uninstall pstack@cursor-plugins`. Later installs do not add it back without `--with-pstack`.

To install it yourself:

```bash
claude plugin marketplace add cursor/plugins
claude plugin install pstack@cursor-plugins
```

To update it yourself, run `claude plugin marketplace update cursor-plugins`, then `claude plugin update pstack@cursor-plugins`.

### From the Anthropic Directory

Intuitive Software Design and Humanizer are also listed in the Anthropic Directory, the plugin catalog in Claude, where you can enable them instead. The update commands above apply to marketplace installs. This guide did not verify how the Directory delivers updates, so check a Directory companion's listing for its current version. Claude Code lists a plugin enabled there as `<plugin>@synced`. The installer leaves a companion that exists only that way alone, because an installed marketplace copy of the same plugin would load instead of the synced one. When both exist, it updates the marketplace copy and notes that this copy is the one that loads. The Anthropic Directory is separate from the `claude-plugins-official` Claude Code marketplace, which did not list any of these four companions on 2026-11-03.

### Using companions with this playbook

- The playbook's global instructions still apply inside a companion's workflow: a download, package install, network or paid call, or hook change that the user's request does not cover needs their approval; retained behavioral tests are E2E by default; and helpers stay optional and bounded.
- Invoking a pstack workflow does not waive the playbook's or the repository's testing and comment rules. Where a workflow such as `tdd` or `no-comments` conflicts with them, the agent names the conflict and follows the more authoritative instruction, or asks.
- Impeccable's own README notes that in Claude Code, installed command hooks run even when you deny the model's own commands, so a first edit can download its engine. Review any hooks a plugin installs before unattended runs. An install in either mode installs Impeccable with its `SessionStart`, `PostToolUse`, and `Stop` hooks; to review them first, run the installer with `--skip-companions` (`-SkipCompanions`) and install Impeccable yourself afterwards.
- Taste's design skill registers a `Stop` hook that runs its finish gate. The gate belongs to Taste's earlier kit workflow. Its current default is a local browser check that the skill runs itself, and the [site briefs](claude-prompts/taste-sites.md#which-verification-applies) say when each applies.
- A copy of a companion kept directly under `$CLAUDE_HOME/skills/`, such as an older `intuitive-software-design` or `design-taste-frontend`, is a separate installation that loads alongside the plugin and never updates. The playbook installer never removes it, and an install that runs the companion step warns when it finds one; remove it yourself once the plugin is installed, so only the latest version is active.

## Skill Listing Budget

Claude Code always lists every installed skill's name to the model, but it lists skill descriptions only within a budget. When the listing exceeds that budget, Claude Code drops the descriptions of the least-used skills. The model then sees those skills by name only: it can still invoke one by name, but it is less likely to choose it on its own. This is why the global instructions name the skill that owns each procedure.

- The budget is the `skillListingBudgetFraction` setting, which defaults to 0.01 (1%) of the context window. The `SLASH_COMMAND_TOOL_CHAR_BUDGET` environment variable sets it to a fixed number of characters instead, and the fallback is 8,000 characters. Each entry is capped at 1,536 characters (`skillListingMaxDescChars`).
- Run `/doctor` in a session to see how much context the listing uses and which skills contribute most.
- The playbook's skills, the companion plugins' model-invocable skills, and your own skills share this budget. Every install prints the size of the playbook's own names and descriptions so that you can compare it with `/doctor`.
- To keep descriptions for the skills you rely on, set `skillOverrides` for a skill you rarely want chosen automatically. The values are `"on"`, `"name-only"`, `"user-invocable-only"`, and `"off"`; `"name-only"` keeps the skill listed by name without its description. `skillOverrides` does not apply to skills from a marketplace plugin, so it cannot shorten a companion's entries; manage those through `/plugin`, for example by disabling the plugin.
- A larger budget spends more context on every turn. The installer changes none of these settings.

Checked against the Claude Code documentation on 2026-12-18.

## Validation Checklist

The installer runs these itself and **exits non-zero if any check fails**, so an agent following this file can trust the exit code rather than parsing output.

Files that must exist:

- `$CLAUDE_HOME/CLAUDE.md` — present, or intentionally left as a pointer-only file
- `$CLAUDE_HOME/.coding-agent-playbook-claude-code-managed-files.tsv` — lists every current managed support file exactly once
- `$CLAUDE_HOME/agents/` — `local-orchestrator.md`, `read-only-explorer.md`, `senior-reviewer.md`, `docs-researcher.md`, `test-triager.md`, `isolated-worker.md`
- `$CLAUDE_HOME/skills/` — every package under the repository's `skills/` directory, 30 in this release, each with `SKILL.md` and every file it ships, byte-identical to the source
- `$CLAUDE_HOME/skills/local-ci-preflight/` — `SKILL.md`; in `assets/`, `LOCAL_VALIDATION.template.md`, `claude-md-local-validation.md`, and the `git-staging/` starter; and in `references/`, `preflight.md` and `project-hooks.md`
- `$CLAUDE_HOME/skills/feature-branch-lifecycle/references/branching-rule.md`
- `$CLAUDE_HOME/skills/handoff/references/context-contract.md`
- `$CLAUDE_HOME/skills/session-cleanup/references/post-session-cleanup-methodology.md`
- `$CLAUDE_HOME/skills/subagent-orchestration/references/` — `model-routing.md`, `subagents.md`
- `$CLAUDE_HOME/skills/task-graph-orchestration/references/templates/task-graph.md`
- `$CLAUDE_HOME/skills/worktree-lifecycle/references/` — `worktrees.md`, `templates/worktree-manifest.md`
- `$CLAUDE_HOME/skills/multi-session-coordination/references/` — `multi-session-coordination.md`, `templates/active-work-record.md`
- `$CLAUDE_HOME/skills/reference-doc-routing/references/` — `README.md`, `engineering-design.md`, `reference-doc-routing.md`, `runtime-resources.md`, `Software_Development_Glossary.md`, and `templates/` with the eight repository-documentation starters

Frontmatter and policy:

- Each `SKILL.md` has `name` and `description`.
- Each `agents/*.md` has `name`, `description`, `model`, `permissionMode`, `tools`, and `disallowedTools`.
- Every bundled definition declares an approved route as its default: `read-only-explorer` and `docs-researcher` use `model: haiku` with no `effort` field; `senior-reviewer`, `test-triager`, `isolated-worker`, and `local-orchestrator` use `model: opus` and `effort: medium`. The actual model is chosen per dispatch for the work, on those routes unless a user or authorized maintainer selects a specific model or effort for one assignment; the definition's `effort` is what makes `medium` the effective level for delegated judgment work otherwise. No bundled definition uses `sonnet`, `fable`, `inherit`, `high`, `xhigh`, or `max`.
- Every bundled definition separates its **Role perspective**, which the root may apply directly, from its **Delegated use** rules, which apply only to an actual subagent, with an **Applying this perspective directly** section between them.
- Validation covers the six playbook-managed definitions by name. Other agent definitions the user keeps under the same directory are outside its scope and are neither checked nor changed.
- `read-only-explorer`, `docs-researcher`, and `senior-reviewer` use `permissionMode: plan` and list neither `Edit` nor `Write`.
- `test-triager`, `isolated-worker`, and `local-orchestrator` use `permissionMode: default`. No bundled role uses `acceptEdits`, `auto`, `dontAsk`, or `bypassPermissions`.
- Only `local-orchestrator.md` lists `Agent` in `tools`. The other five list `Agent` in `disallowedTools`, which is what actually prevents a third nesting layer — Claude Code allows nesting by default, so prompt text alone does not stop a spawn.
- No bundled agent sets `isolation: worktree`.
- Exactly one definition per role; the model is chosen per invocation instead of through model-specific or effort-specific copies, and effort comes from the definition unless a user or authorized maintainer selected a level for that assignment.

Package integrity:

- Every `references/`, `scripts/`, or `assets/` path written inside a skill — bare, or written from the stated base directory as `<skill-base-dir>/...` (or `<skill-dir>/...`) — resolves inside that skill's installed package.
- Every directory under `skills/` is installed as a complete package. The installer discovers packages from the source tree rather than from a list, so a new skill needs no installer change; a directory without a `SKILL.md`, or a loose file directly under `skills/`, fails the run.
- No installed skill depends on a top-level `references/` directory, and the installer does not create one.
- Every reference and template appears once, under one owning skill.

Separately from the installer, the repository's own validator, `scripts/validate.sh`, rejects any skill package that ships a `LICENSE` or `NOTICE` file, because companions install from their official sources rather than being bundled.

Content:

- Delegation guidance states that the root session implements directly by default, uses subagents sparingly — only when a bounded piece's concrete benefit outweighs its context, coordination, latency, and review cost, or independent assistance is required — under a finite launch and retry allowance, that helper assignments are flat by default, that a role's perspective can be applied directly without a dispatch and without changing the root's configuration, that self-review never satisfies an independent-verification gate, and that direct execution waives no skill, reference, graph-planning, or verification requirement.
- Routing guidance states the default routes chosen by the work (Haiku for lookup and extraction, Opus at `medium` for judgment, the root itself for the hardest reasoning), that a user or authorized maintainer may select a specific model, effort, or both for one assignment within host, organization, and spending limits, that each definition's model is its default for its typical work, that the choice never follows the main session's model and applies to nested dispatches, retries, and replacements; that the main session's model, effort, and speed stay as the user configured them; that Claude Code resolves the model as per-invocation `model`, then frontmatter, then `CLAUDE_CODE_SUBAGENT_MODEL`, then the main model; and that `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` and organization allowlists can override that and must be reported rather than silently accepted.
- Routing guidance states that nesting is enabled by default at three layers, that this playbook caps at two, and that `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=2` is optional hardening rather than a precondition.
- Routing guidance states that `effort` is a role property that overrides session effort, not a ceiling inherited from the caller, and that the call's `effort` parameter is used only for a level that a user or authorized maintainer selected.
- Task-graph guidance treats nodes as work outcomes with dependencies; a node never implies a helper, and the helper launch allowance, graph dependencies, approval gates, and worktree permits are distinct controls.
- Branch guidance routes feature work that may use one or more development branches to `feature-branch-lifecycle`, keeps the detailed procedure in that skill's packaged reference rather than the global instructions, and states that the sequence grants no authority to open or merge pull requests, delete branches, or promote production.
- Design guidance asks for the whole affected flow to be understood first, for existing components, dialogs, hooks, validators, and utilities to be reused, composed, extended, or improved before new code is written, for a substantial replacement to be justified by evidence of a significant benefit over improving the existing implementation, and accepts shared code only for a current need, a real boundary or invariant, an established convention, or meaningful duplication removed.
- Testing guidance starts with zero new permanent tests, prefers existing checks and direct observation, identifies a specific failure those checks would miss before any temporary or permanent test is built, justifies each new case by a credible wrong result the remaining checks would accept, keeps E2E as the default for retained behavioral tests, permits a lasting focused test only under an explicit repository policy for a specified rule impractical to exercise through a supported entry point, diagnoses a failed check against the requirement first, removes task-created diagnostic tests once passing coverage carries their required assertions, keeps build, lint, type checking, and static validation as valid evidence, preserves required repository gates and user tests, and migrates existing suites only within authorized scope.
- Runtime guidance, held in the `reference-doc-routing` skill's runtime-resources reference, recovers and reuses the established environment in dependency order before creating another, bounds recovery at two cycles unless a project runbook sets another finite limit, starts browser tests with one worker when safe capacity is unverified or heavy jobs overlap, prefers tools that leave the user's active application in focus, and tears down only task-owned resources.
- Project-hook guidance in `local-ci-preflight` prefers a code change or project check, uses the narrowest Claude Code `PreToolUse` hook when the tool action itself must be intercepted, and verifies the rejected and allowed cases through Claude Code.
- Local preflight guidance runs the existing checks directly for an ordinary local change, uses the full preflight for CI setup, workflow changes, failure diagnosis, and before a push, pull request, or CI dispatch, runs cheap checks before builds and dependent E2E checks, keeps local evidence separate from remote acceptance, and grants no authority to push, deploy, call cloud services, start shared services, or dispatch remote CI.
- Legacy-path guidance routes ending support, uncertain dependencies, duplicate writers, old contracts, and fallbacks to `legacy-path-retirement`, skips it for an internal substitution that leaves the contracts unchanged, and the skill requires dependency evidence or an explicit retention requirement, treats a search that finds nothing as an evidence gap rather than proof, treats hypothetical users and obsolete test accounts as no support commitment, decides data retention separately, and preserves correctness safeguards.
- Handoff guidance names only session actions Claude Code supports, never offers a resume, fork, branch, or cross-session message as a fresh continuation, and authorizes preparing the continuation rather than continuing the work.
- Session-cleanup guidance derives its surface from the repository against a verified baseline, preserves unrelated work, stops when its criteria are met, reports inside the requested response, and routes branch deletion and worktree removal to their own lifecycle skills.
- Comment guidance defaults to no new code comments and preserves legal notices, tool directives, required API documentation, comments a project or user requires, and brief explanations of essential constraints the code cannot express.
- Review guidance looks for the strongest counterevidence before reporting a finding, accounts for every finding, and repeats a required independent review when a later correction invalidates it.
- Recovery guidance continues authorized work past milestones, holds only the work that depends on a blocker, and records what is needed to resume.
- `model-upgrade-review` is read-only by default, separates model changes from instruction changes, gives every item a disposition, and treats a release as no authority to edit, reroute, install, or run paid comparisons.
- `skills/reference-doc-routing/references/engineering-design.md` is installed, and `reference-doc-routing` and `legacy-path-retirement` route non-trivial design decisions to it.
- `skills/reference-doc-routing/references/Software_Development_Glossary.md` is installed for individual term lookups, and the global instructions name it for terminology that project context leaves unclear.
- Worktree guidance states that an isolated subagent branches from the repository default branch rather than the parent's `HEAD` unless `worktree.baseRef` is `"head"`.
- No non-Claude configuration paths, subagent schemas, or command vocabulary were introduced.

Manifest integrity:

- Every current manifest entry matches its repository source SHA-256.
- Every formerly managed path was absent, backed up and retired unchanged, or preserved with an explicit customization warning.
- A second identical install reports every file unchanged and writes no backups.

## Uninstall

This project does not currently ship an automatic uninstall command.

To remove the playbook manually:

1. Resolve the actual `$CLAUDE_HOME` the install used. Keep the managed-file manifest, `$CLAUDE_HOME/.coding-agent-playbook-claude-code-managed-files.tsv`, until you have identified the files the playbook owns.
2. Read the manifest entries and the marked section in `$CLAUDE_HOME/CLAUDE.md`. Do not infer ownership of a whole `agents/` file set or `skills/<name>/` directory from its name: an adopted directory can still hold files you added yourself.
3. Back up the files you select for removal. Keep unrelated files, `$CLAUDE_HOME/.coding-agent-playbook-backups/`, and customized copies unless you decide to remove them yourself. A file whose hash no longer matches the manifest needs review, not automatic deletion.
4. Remove only the verified playbook-owned files. Remove a package directory only after confirming that it holds no remaining files of yours, and never recursively delete the whole `skills/` or `agents/` directory.
5. To remove the global instructions, delete only the section between the Coding Agent Playbook — Claude Code Edition start and end markers in `$CLAUDE_HOME/CLAUDE.md`, and keep everything outside it.
6. Remove the manifest only when no managed files remain. If you keep customized files, keep the manifest as the record of what the playbook installed.

The playbook installs these subagent definitions and skill package directories. Use the list to identify candidates, not as a delete list:

```text
$CLAUDE_HOME/agents/local-orchestrator.md
$CLAUDE_HOME/agents/read-only-explorer.md
$CLAUDE_HOME/agents/senior-reviewer.md
$CLAUDE_HOME/agents/docs-researcher.md
$CLAUDE_HOME/agents/test-triager.md
$CLAUDE_HOME/agents/isolated-worker.md
$CLAUDE_HOME/skills/subagent-orchestration/
$CLAUDE_HOME/skills/task-graph-orchestration/
$CLAUDE_HOME/skills/worktree-lifecycle/
$CLAUDE_HOME/skills/feature-branch-lifecycle/
$CLAUDE_HOME/skills/multi-session-coordination/
$CLAUDE_HOME/skills/handoff/
$CLAUDE_HOME/skills/reference-doc-routing/
$CLAUDE_HOME/skills/legacy-path-retirement/
$CLAUDE_HOME/skills/senior-code-review/
$CLAUDE_HOME/skills/session-cleanup/
$CLAUDE_HOME/skills/local-ci-preflight/
$CLAUDE_HOME/skills/aws-local-preflight/
$CLAUDE_HOME/skills/model-upgrade-review/
$CLAUDE_HOME/skills/multi-role-repo-review/
$CLAUDE_HOME/skills/repository-assessment/
$CLAUDE_HOME/skills/technical-debt-auditor/
$CLAUDE_HOME/skills/platform-documentation/
$CLAUDE_HOME/skills/production-pass-orchestrator/
$CLAUDE_HOME/skills/production-readiness-report/
$CLAUDE_HOME/skills/production-api-integration/
$CLAUDE_HOME/skills/production-architecture-review/
$CLAUDE_HOME/skills/production-code-quality/
$CLAUDE_HOME/skills/production-database-integrity/
$CLAUDE_HOME/skills/production-devops-release/
$CLAUDE_HOME/skills/production-documentation-onboarding/
$CLAUDE_HOME/skills/production-performance-review/
$CLAUDE_HOME/skills/production-reliability-observability/
$CLAUDE_HOME/skills/production-security-review/
$CLAUDE_HOME/skills/production-testing-qa/
$CLAUDE_HOME/skills/production-ux-accessibility/
```

Companion plugins are managed by Claude Code, not by the playbook's manifest, so removing the playbook leaves them installed. Remove one with `claude plugin uninstall <plugin>@<marketplace>`, through `/plugin`, or through the catalog you enabled it from, and follow its own documentation for anything it stores outside the plugin, such as a downloaded engine.

If an install adopted a skill directory you had created yourself under the same name, your original files are in that run's backup folder; restore them rather than deleting the directory.

If an earlier release left a `$CLAUDE_HOME/references/` directory that an update preserved because you had customized files there, review and remove it yourself.
