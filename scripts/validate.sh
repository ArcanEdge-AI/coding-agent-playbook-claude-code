#!/usr/bin/env bash
# Validates the playbook against the rules in CLAUDE.md.
# Run it locally exactly as CI does:  bash scripts/validate.sh
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

FAILURES=0
pass() { printf 'ok    %s\n' "$*"; }
fail() { FAILURES=$((FAILURES + 1)); printf 'FAIL  %s\n' "$*"; }

READ_ONLY_AGENTS="read-only-explorer docs-researcher senior-reviewer"
WRITE_AGENTS="test-triager isolated-worker local-orchestrator"
ALL_AGENTS="$READ_ONLY_AGENTS $WRITE_AGENTS"
# Each definition declares an approved default route: the two lookup roles Haiku with no
# effort (Haiku has none), the four judgment roles Opus at medium. The model actually
# dispatched is chosen per call for the work: its default route, or a model that a user
# or authorized maintainer selected for one assignment. Only the six playbook-managed
# definitions are checked; a user's own agents are never judged here.
HAIKU_AGENTS="read-only-explorer docs-researcher"
# Skill packages are discovered, not listed, so adding one needs no change here.
SKILLS="$(for d in skills/*/; do [[ -d "$d" ]] && basename "$d"; done | sort)"

# The installer runs as a native program. Under Git Bash on Windows a POSIX
# temp path would not be the same location for Python, so hand it a native path.
native_path() {
  if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi
}

# Repository files the checks read: tracked files plus new files that are not
# ignored. On a clean CI checkout this is exactly `git ls-files`; locally it also
# covers a new skill package before its first commit, which the installer already
# discovers from the tree. core.quotePath=false prints a non-ASCII name as itself,
# not as a quoted escape that the existence test would silently drop.
repo_files() {
  git -c core.quotePath=false ls-files --cached --others --exclude-standard -- "$@" | sort -u \
    | while IFS= read -r p; do [[ -e "$p" ]] && printf '%s\n' "$p"; done
}

echo "== agent definitions =="
for name in $ALL_AGENTS; do
  f="agents/$name.md"
  if [[ ! -f "$f" ]]; then
    fail "missing $f"
    continue
  fi

  for key in name description model permissionMode tools disallowedTools; do
    grep -q "^$key:" "$f" || fail "$f: missing '$key' frontmatter"
  done

  grep -Eq "^name:[[:space:]]*$name[[:space:]]*$" "$f" || fail "$f: name does not match filename"
  model="$(sed -n 's/^model:[[:space:]]*\([^[:space:]]*\)[[:space:]]*$/\1/p' "$f" | head -1)"
  effort="$(sed -n 's/^effort:[[:space:]]*\([^[:space:]]*\)[[:space:]]*$/\1/p' "$f" | head -1)"
  case "$model/${effort:-none}" in
    haiku/none|opus/medium) ;;
    *) fail "$f: default route must be an approved model/effort pair (haiku with no effort, or opus with effort: medium); found model '$model' effort '${effort:-none}'" ;;
  esac
  if [[ " $HAIKU_AGENTS " == *" $name "* ]]; then
    [[ "$model" == haiku ]] || fail "$f: lookup role must default to model: haiku"
  else
    [[ "$model" != haiku ]] || fail "$f: judgment role must not default to Haiku"
  fi
  for heading in '## Role perspective' '## Applying this perspective directly' '## Delegated use'; do
    grep -Fxq "$heading" "$f" || fail "$f: missing the '$heading' section separating role perspective from delegated use"
  done
  grep -Eq '^isolation:[[:space:]]*worktree' "$f" && fail "$f: must not set isolation: worktree"

  if [[ " $READ_ONLY_AGENTS " == *" $name "* ]]; then
    grep -Eq '^permissionMode:[[:space:]]*plan[[:space:]]*$' "$f" || fail "$f: read-only role must use permissionMode: plan"
    grep -Eq '^tools:.*(^|[ ,])(Edit|Write)([, ]|$)' "$f" && fail "$f: read-only role must not list Edit or Write"
  else
    grep -Eq '^permissionMode:[[:space:]]*default[[:space:]]*$' "$f" || fail "$f: write-capable role must use permissionMode: default"
  fi

  if [[ "$name" == "local-orchestrator" ]]; then
    grep -Eq '^tools:.*[ ,]Agent([, ]|$)' "$f" || fail "$f: local-orchestrator must list Agent in tools"
  else
    grep -Eq '^tools:.*[ ,]Agent([, ]|$)' "$f" && fail "$f: leaf role must not list Agent in tools"
    grep -Eq '^disallowedTools:.*(^|[ ,:])Agent([, ]|$)' "$f" || fail "$f: leaf role must list Agent in disallowedTools"
  fi
done
(( FAILURES == 0 )) && pass "six agent definitions conform"

echo "== skills =="
skill_count=0
for name in $SKILLS; do
  f="skills/$name/SKILL.md"
  skill_count=$((skill_count + 1))
  [[ -f "$f" ]] || { fail "skills/$name has no SKILL.md; every directory under skills/ is a package"; continue; }
  grep -q '^name:' "$f" || fail "$f: missing 'name' frontmatter"
  grep -q '^description:' "$f" || fail "$f: missing 'description' frontmatter"
  grep -Eq "^name:[[:space:]]*$name[[:space:]]*$" "$f" || fail "$f: name does not match its directory"
done
while IFS= read -r loose; do
  [[ -z "$loose" ]] || fail "loose file directly under skills/: $loose; every file belongs to a package"
done < <(find skills -mindepth 1 -maxdepth 1 -type f)
[[ -e references ]] && fail "a top-level references/ directory exists; every reference belongs inside its owning skill"
pass "$skill_count skill packages checked"

echo "== yaml frontmatter parses =="
python3 - <<'PY'
import glob, sys
try:
    import yaml
except ImportError:
    print("ok    pyyaml unavailable; skipped strict parse")
    sys.exit(0)
bad = 0
for f in sorted(glob.glob('agents/*.md') + glob.glob('skills/*/SKILL.md')):
    t = open(f, encoding='utf-8').read()
    if not t.startswith('---\n'):
        print(f"FAIL  {f}: no frontmatter"); bad += 1; continue
    try:
        yaml.safe_load(t[4:t.index('\n---\n', 3) + 1])
    except Exception as e:
        print(f"FAIL  {f}: {e}"); bad += 1
print("ok    frontmatter parses" if not bad else f"FAIL  {bad} file(s)")
sys.exit(1 if bad else 0)
PY
(( $? != 0 )) && FAILURES=$((FAILURES + 1))

echo "== markdown fences balanced =="
while IFS= read -r f; do
  n=$(grep -c '^```' "$f" || true)
  (( n % 2 != 0 )) && fail "$f: unbalanced code fences ($n)"
done < <(repo_files '*.md')
pass "code fences checked"

echo "== referenced paths resolve =="
# Repository-relative paths must exist. Inside a skill, a `references/`,
# `scripts/`, or `assets/` path — bare or written from the stated skill base
# directory as `<skill-base-dir>/...` — resolves against that skill's package
# root, the same rule install/install.py enforces. A project path such as
# `./scripts/x` is not a package resource. Outside skills/, a `references/...`
# path is a stale pointer to the former top-level directory.
PATH_ISSUES="$(mktemp)"
while IFS= read -r f; do
  if [[ "$f" == skills/*/* ]]; then
    root_dirs='skills|agents|claude-prompts|custom-instructions|install'
  else
    root_dirs='skills|agents|claude-prompts|custom-instructions|install|assets|scripts'
  fi
  grep -oE "(^|[^A-Za-z0-9_./-])($root_dirs)/[A-Za-z0-9._/-]+" "$f" \
    | sed -E 's/^[^a-z]//; s/[.,:;)]*$//' | sort -u | while read -r p; do
      [[ -e "$p" ]] || echo "$f: referenced path does not exist: $p"
    done
  if [[ "$f" == skills/*/* ]]; then
    skill_root="${f%%/*}/$(cut -d/ -f2 <<<"$f")"
    grep -oE '(^|[^A-Za-z0-9_./-])(<skill-(base-)?dir>/)?(references|scripts|assets)/[A-Za-z0-9._/-]+' "$f" \
      | sed -E 's/^[^a-z<]//; s/^<skill-(base-)?dir>\///; s/^<//; s/[.,:;)]*$//' \
      | grep -v '\.\.' | sort -u | while read -r p; do
        [[ -e "$skill_root/$p" ]] || echo "$f: skill-local resource does not resolve inside its package: $p"
      done
  else
    # Outside skills/, a `references/x.md` pointer in prose is a leftover from
    # the former top-level directory. Fenced blocks are skipped: a tree diagram
    # there shows paths relative to the skill package it draws. Fences nest, and
    # a longer fence encloses shorter ones, so track the opening length.
    awk '
      /^ {0,3}```/ {
        sub(/^ +/, "")
        match($0, /^`+/)
        if (!fenced) { fenced = 1; opened = RLENGTH }
        else if (RLENGTH >= opened && $0 ~ /^`+[[:space:]]*$/) { fenced = 0 }
        next
      }
      !fenced
    ' "$f" \
      | grep -oE '(^|[^A-Za-z0-9_./-])references/[A-Za-z0-9._/-]+' \
      | grep -v '\.\.' | sed -E 's/^[^a-z]//; s/[.,:;)]*$//' \
      | grep -vE '^references/$' | sort -u | while read -r p; do
        echo "$f: refers to a top-level references/ path that no longer exists: $p"
      done
  fi
done < <(repo_files '*.md') > "$PATH_ISSUES"
if [[ -s "$PATH_ISSUES" ]]; then
  while read -r line; do fail "$line"; done < "$PATH_ISSUES"
else
  pass "all referenced paths resolve, and skill resources resolve inside their packages"
fi
rm -f "$PATH_ISSUES"

echo "== no vocabulary from another coding-agent environment =="
# This repository is Claude Code only, so this deny-list is the one place these
# names appear. Every repository text file is scanned, whatever its type; grep -I
# skips binary files such as the README banner image, which the maintainer keeps
# as is. xargs cannot report "any file matched" through its exit status, so the
# check tests the output instead, and anything grep writes to stderr — an
# unreadable file or a broken pattern — fails the check rather than passing it.
FOREIGN='CODEX_HOME|(^|[^A-Za-z])[Cc]odex([^A-Za-z]|$)|[Oo]pen[Aa][Ii]|ChatGPT|(^|[^A-Za-z])[Cc]opilot([^A-Za-z]|$)|gpt-[0-9]|gpt-image|Luna/max|Sol/(medium|high)|Astra/xhigh|reasoning_effort|service_tier|AGENTS\.md'
FOREIGN_ERR="$(mktemp)"
FOREIGN_HITS="$(repo_files | grep -v '^scripts/validate\.sh$' | tr '\n' '\0' \
  | xargs -0 grep -nIHE "$FOREIGN" -- 2>"$FOREIGN_ERR" || true)"
if [[ -s "$FOREIGN_ERR" ]]; then
  cat "$FOREIGN_ERR"
  fail "the vocabulary scan reported the errors above, so it could not check every file"
fi
if [[ -n "$FOREIGN_HITS" ]]; then
  printf '%s\n' "$FOREIGN_HITS"
  fail "the files above carry names, configuration, model, or command vocabulary from another coding-agent environment"
fi
if [[ ! -s "$FOREIGN_ERR" && -z "$FOREIGN_HITS" ]]; then
  pass "no foreign environment vocabulary"
fi
rm -f "$FOREIGN_ERR"
# A skill ported from another environment can arrive with that environment's
# per-skill interface metadata. Claude Code does not read it; do not ship it.
if repo_files | grep -E '(^|/)openai\.yaml$'; then
  fail "the files above are another coding-agent environment's skill metadata"
else
  pass "no skill metadata from another coding-agent environment"
fi

echo "== third-party skills are linked, not vendored =="
# Third-party skills and plugins install from their official Claude Code sources
# as companions (INSTALL.md). A package that ships a license or notice file at any
# depth is vendored third-party work. With glob magic, ** crosses directories, and
# icase also catches names such as license.md or Notice.txt.
VENDORED="$(repo_files ':(glob,icase)skills/**/LICENSE*' ':(glob,icase)skills/**/NOTICE*')"
if [[ -n "$VENDORED" ]]; then
  printf '%s\n' "$VENDORED"
  fail "the files above vendor third-party work; link the official Claude Code source as a companion instead"
else
  pass "no skill package vendors third-party work"
fi

echo "== support-only pointer has one source =="
# claude-prompts/setup-global-claude-support-system.md embeds the pointer for
# people who paste it; install/support-only-pointer.md is what the installer
# writes. They must be identical.
POINTER_IN_PROMPT="$(mktemp)"
sed -n '/^## Global Reference Documents and Subagent Support$/,/^```$/p' claude-prompts/setup-global-claude-support-system.md \
  | sed '1,2d;$d' > "$POINTER_IN_PROMPT"
if diff -q install/support-only-pointer.md "$POINTER_IN_PROMPT" >/dev/null; then
  pass "setup prompt pointer matches install/support-only-pointer.md"
else
  fail "the pointer in claude-prompts/setup-global-claude-support-system.md differs from install/support-only-pointer.md"
fi
rm -f "$POINTER_IN_PROMPT"

echo "== installer syntax =="
bash -n install/install.sh && pass "install.sh parses" || fail "install.sh has a syntax error"
python3 -c "import ast,sys; ast.parse(open(sys.argv[1],encoding='utf-8').read(), sys.argv[1])" install/install.py   && pass "install.py parses" || fail "install.py has a syntax error"
grep -q 'install.py' install/install.sh || fail "install.sh must launch install.py"
grep -q 'install.py' install/install.ps1 || fail "install.ps1 must launch install.py"

TMP_HOME="$(mktemp -d)"
trap 'rm -rf "$TMP_HOME"' EXIT
HOME1="$TMP_HOME/home"

# A full install installs or updates the companion plugins through `claude plugin`.
# Every installer run below finds this stub first on PATH instead of the real
# Claude Code CLI, so no check reaches the network or the user's own plugins.
# Outside a scenario, the stub records the call and fails, and the last check
# requires that record to stay empty. A scenario sets PLAYBOOK_STUB_STATE to a
# JSON file with the list answers and the calls to fail, and its own
# PLAYBOOK_STUB_LOG to compare the calls the installer made.
STUB_DIR="$TMP_HOME/claude-stub"
TRAP_LOG="$TMP_HOME/claude-trap.log"
mkdir -p "$STUB_DIR"
cat > "$STUB_DIR/claude_stub.py" <<'PY'
import json
import os
import sys

args = sys.argv[1:]
line = " ".join(args)
with open(os.environ["PLAYBOOK_STUB_LOG"], "a", encoding="utf-8", newline="\n") as log:
    log.write(line + "\n")
state_path = os.environ.get("PLAYBOOK_STUB_STATE")
if not state_path:
    sys.exit("claude stub: no scenario is set, so this call is unexpected: " + line)
with open(state_path, encoding="utf-8") as handle:
    state = json.load(handle)
if line in state.get("fail", []):
    sys.exit("claude stub: simulated failure: " + line)
if args == ["plugin", "list", "--json"]:
    print(json.dumps(state.get("plugins", [])))
elif args == ["plugin", "marketplace", "list", "--json"]:
    print(json.dumps(state.get("marketplaces", [])))
PY
# The installer looks the command up the way the platform does: a .cmd file for
# a native Windows Python, an executable file anywhere else. Neither wrapper
# holds a path, because cmd.exe would misread a non-ASCII one: each finds Python
# through PLAYBOOK_STUB_PYTHON and the stub next to itself.
PLAYBOOK_STUB_PYTHON="$(python3 -c 'import os, sys; sys.stdout.write(os.path.normpath(sys.executable))')"
if [[ "$(python3 -c 'import os, sys; sys.stdout.write(os.name)')" == nt ]]; then
  printf '@"%%PLAYBOOK_STUB_PYTHON%%" "%%~dp0claude_stub.py" %%*\r\n' > "$STUB_DIR/claude.cmd"
else
  printf '#!/bin/sh\nexec "$PLAYBOOK_STUB_PYTHON" "$(dirname "$0")/claude_stub.py" "$@"\n' > "$STUB_DIR/claude"
  chmod +x "$STUB_DIR/claude"
fi
PATH="$STUB_DIR:$PATH"
PLAYBOOK_STUB_LOG="$(native_path "$TRAP_LOG")"
export PATH PLAYBOOK_STUB_LOG PLAYBOOK_STUB_PYTHON
unset PLAYBOOK_STUB_STATE

echo "== installer end-to-end (full mode) =="
if CLAUDE_CONFIG_DIR="$(native_path "$HOME1")" bash install/install.sh --full --skip-companions > "$TMP_HOME/install1.log" 2>&1; then
  pass "full install succeeds and exits 0"
else
  fail "full install failed"; tail -20 "$TMP_HOME/install1.log"
fi
if grep -q "^Skill listing: the playbook's [0-9]* skills carry about" "$TMP_HOME/install1.log"; then
  pass "full install prints the size of the playbook's skill listing"
else
  fail "full install did not print the skill-listing size line"
fi
for p in CLAUDE.md .coding-agent-playbook-claude-code-managed-files.tsv \
    agents/local-orchestrator.md \
    skills/senior-code-review/SKILL.md \
    skills/subagent-orchestration/references/model-routing.md \
    skills/reference-doc-routing/references/engineering-design.md \
    skills/reference-doc-routing/references/templates/repository-CLAUDE.md \
    skills/task-graph-orchestration/references/templates/task-graph.md \
    skills/worktree-lifecycle/references/worktrees.md \
    skills/multi-session-coordination/references/templates/active-work-record.md; do
  [[ -f "$HOME1/$p" ]] || fail "not installed: $p"
done
[[ -e "$HOME1/references" ]] && fail "installer created a top-level references/ directory"
grep -q '^<!-- coding-agent-playbook-claude-code:start -->$' "$HOME1/CLAUDE.md" || fail "marked section missing from installed CLAUDE.md"
n=$(grep -c "^skills$(printf '\t')" "$HOME1/.coding-agent-playbook-claude-code-managed-files.tsv")
m=$(repo_files skills | wc -l)
[[ "$n" == "$m" ]] && pass "manifest lists all $m skill files" || fail "manifest lists $n skill files, repository has $m"
for name in $SKILLS; do
  [[ -f "$HOME1/skills/$name/SKILL.md" ]] || fail "skill package not installed: $name"
done
while IFS= read -r packaged; do
  rel="${packaged#skills/}"
  cmp -s "$packaged" "$HOME1/skills/$rel" || fail "packaged skill file not installed byte-identically: $rel"
done < <(repo_files skills)
pass "every discovered skill package and packaged file is installed"

echo "== a second identical install is a no-op =="
CLAUDE_CONFIG_DIR="$(native_path "$HOME1")" bash install/install.sh --full --skip-companions > "$TMP_HOME/install2.log" 2>&1
install2_status=$?
if (( install2_status != 0 )); then
  fail "second install exited $install2_status"; tail -10 "$TMP_HOME/install2.log"
elif grep -qE '^(Installing|Writing|Backing up|Retiring)' "$TMP_HOME/install2.log"; then
  fail "second install changed files:"; grep -E '^(Installing|Writing|Backing up|Retiring)' "$TMP_HOME/install2.log" | head -5
elif [[ -e "$HOME1/.coding-agent-playbook-backups" ]]; then
  fail "second install wrote backups"
else
  pass "repeat install reports every file unchanged and writes no backups"
fi

echo "== dry run creates nothing =="
DRY_HOME="$TMP_HOME/dry"
if CLAUDE_CONFIG_DIR="$(native_path "$DRY_HOME")" bash install/install.sh --full --dry-run > "$TMP_HOME/dry.log" 2>&1 \
    && [[ ! -e "$DRY_HOME" ]] \
    && grep -q '^\[dry-run\] Would install' "$TMP_HOME/dry.log" \
    && grep -q "^\[dry-run\] Would refresh or add each companion's marketplace" "$TMP_HOME/dry.log" \
    && grep -q '^\[dry-run\] pstack@cursor-plugins is optional' "$TMP_HOME/dry.log" \
    && ! grep "^\[dry-run\] Would refresh" "$TMP_HOME/dry.log" | grep -q 'pstack@cursor-plugins' \
    && grep -q "^Skill listing: the playbook's" "$TMP_HOME/dry.log" \
    && grep -q 'Dry run complete. No files were changed.' "$TMP_HOME/dry.log" \
    && ! grep -qE '^(Installing|Writing|Backing up|Retiring)' "$TMP_HOME/dry.log"; then
  pass "dry run exits 0, creates no files, and uses non-mutating wording"
else
  fail "dry run created files, mutated wording, or exited non-zero"; tail -10 "$TMP_HOME/dry.log"
fi
if CLAUDE_CONFIG_DIR="$(native_path "$DRY_HOME")" bash install/install.sh --full --dry-run --with-pstack > "$TMP_HOME/dry-pstack.log" 2>&1 \
    && [[ ! -e "$DRY_HOME" ]] \
    && grep "^\[dry-run\] Would refresh" "$TMP_HOME/dry-pstack.log" | grep -q 'humanizer@humanizer, pstack@cursor-plugins'; then
  pass "a dry run with --with-pstack lists pstack among the companions it would install or update"
else
  fail "a dry run with --with-pstack did not list pstack"; tail -10 "$TMP_HOME/dry-pstack.log"
fi

echo "== invalid pstack arguments exit 2 before anything is written =="
for args in "--full --with-pstack --skip-companions" "--full --with-pstack --without-pstack"; do
  BAD_HOME="$TMP_HOME/bad-args"
  # shellcheck disable=SC2086
  CLAUDE_CONFIG_DIR="$(native_path "$BAD_HOME")" bash install/install.sh $args > "$TMP_HOME/bad-args.log" 2>&1
  bad_status=$?
  if (( bad_status == 2 )) && [[ ! -e "$BAD_HOME" ]]; then
    pass "'$args' exits 2 and creates nothing"
  else
    fail "'$args' exited $bad_status or wrote into the home"; tail -5 "$TMP_HOME/bad-args.log"
  fi
done

echo "== instruction body survives a re-install (backslash canary) =="
# A body containing backslashes once got corrupted on the replace path. Guard it.
CANARY='custom-instructions/global-coding-agent-instructions.md'
cp "$CANARY" "$TMP_HOME/canary.orig"
printf '\nRegex `\\d+`, path `C:\\Users\\me`, literal `\\n`, tab `\\t`.\n' >> "$CANARY"
CLAUDE_CONFIG_DIR="$(native_path "$TMP_HOME/home2")" bash install/install.sh --full --skip-companions >/dev/null 2>&1
CLAUDE_CONFIG_DIR="$(native_path "$TMP_HOME/home2")" bash install/install.sh --full --skip-companions >/dev/null 2>&1
sed -n '/coding-agent-playbook-claude-code:start/,/coding-agent-playbook-claude-code:end/p' \
  "$TMP_HOME/home2/CLAUDE.md" | sed '1,3d;$d' > "$TMP_HOME/installed-body.md"
if diff -q "$CANARY" "$TMP_HOME/installed-body.md" >/dev/null; then
  pass "instruction body is byte-identical after the replace path"
else
  fail "instruction body was altered on re-install"
fi
cp "$TMP_HOME/canary.orig" "$CANARY"

echo "== existing content outside the markers is preserved and backed up =="
HOME3="$TMP_HOME/home3"
mkdir -p "$HOME3"
printf '# My own notes\n\nKeep me.\n' > "$HOME3/CLAUDE.md"
CLAUDE_CONFIG_DIR="$(native_path "$HOME3")" bash install/install.sh --support-only --skip-companions > "$TMP_HOME/install3.log" 2>&1
if head -1 "$HOME3/CLAUDE.md" | grep -q '^# My own notes$' \
    && grep -q '^# Global Reference Documents and Subagent Support$' "$HOME3/CLAUDE.md" \
    && [[ -n "$(find "$HOME3/.coding-agent-playbook-backups" -name CLAUDE.md 2>/dev/null)" ]]; then
  pass "user content kept, pointer section appended, original backed up outside the managed trees"
else
  fail "support-only install did not preserve or back up existing CLAUDE.md"; tail -10 "$TMP_HOME/install3.log"
fi

echo "== a user's own files in an adopted skill directory never fail an install =="
# A standalone skill the user installed earlier under a playbook skill's name is
# adopted. Files the package does not ship stay, and the installer does not judge them.
HOME7="$TMP_HOME/adopted"
mkdir -p "$HOME7/skills/senior-code-review"
printf 'My notes point at `scripts/my-own-helper.py` and `references/mine.md`.\n' > "$HOME7/skills/senior-code-review/MY-NOTES.md"
if CLAUDE_CONFIG_DIR="$(native_path "$HOME7")" bash install/install.sh --full --skip-companions > "$TMP_HOME/adopted.log" 2>&1 \
    && [[ -f "$HOME7/skills/senior-code-review/MY-NOTES.md" ]]; then
  pass "install adopts the directory, keeps the user's file, and does not judge its references"
else
  fail "install failed on, or removed, a user's own file in an adopted skill directory"; tail -10 "$TMP_HOME/adopted.log"
fi

echo "== formerly managed loose references are retired only when unchanged =="
LEG="$TMP_HOME/legacy"
mkdir -p "$LEG/references"
printf 'installed by an earlier release\n' > "$LEG/references/model-routing.md"
printf 'the user edited this one\n' > "$LEG/references/subagents.md"
unchanged_hash="$(sha256sum < "$LEG/references/model-routing.md" | cut -d' ' -f1)"
{
  printf '# coding-agent-playbook-claude-code managed files v1\n'
  printf 'references\tmodel-routing.md\t%s\n' "$unchanged_hash"
  printf 'references\tsubagents.md\t%s\n' "$(printf '0%.0s' $(seq 1 64))"
} > "$LEG/.coding-agent-playbook-claude-code-managed-files.tsv"
CLAUDE_CONFIG_DIR="$(native_path "$LEG")" bash install/install.sh --full --skip-companions > "$TMP_HOME/legacy.log" 2>&1
if [[ ! -e "$LEG/references/model-routing.md" ]] \
    && grep -q 'Retiring formerly managed file' "$TMP_HOME/legacy.log" \
    && [[ -n "$(find "$LEG/.coding-agent-playbook-backups" -name model-routing.md 2>/dev/null)" ]]; then
  pass "unchanged formerly managed file backed up and retired"
else
  fail "unchanged formerly managed file was not retired with a backup"; tail -10 "$TMP_HOME/legacy.log"
fi
if [[ -f "$LEG/references/subagents.md" ]] && grep -q 'Preserving customized formerly managed file' "$TMP_HOME/legacy.log"; then
  pass "customized formerly managed file preserved and reported"
else
  fail "customized formerly managed file was removed or not reported"
fi

echo "== companion plugins are installed or updated from each publisher's marketplace =="
# Intuitive Software Design is only synced from claude.ai, Impeccable is installed
# with its GitHub marketplace, Taste is absent, and Humanizer's marketplace is
# configured by an ssh git URL but the plugin is not installed. Project-scope
# copies of Taste and Humanizer must not change that. An old standalone Humanizer
# copy sits under skills/.
COMP_HOME="$TMP_HOME/companions"
mkdir -p "$COMP_HOME/skills/humanizer"
printf -- '---\nname: humanizer\ndescription: an old standalone copy\n---\n' > "$COMP_HOME/skills/humanizer/SKILL.md"
cat > "$TMP_HOME/companions-state.json" <<'JSON'
{
  "plugins": [
    {"id": "intuitive-software-design@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "impeccable@impeccable", "version": "1.0.0", "scope": "user", "enabled": true, "installPath": "cache"},
    {"id": "taste-skill@another-catalog", "version": "1.0.0", "scope": "project", "enabled": true, "installPath": "cache"},
    {"id": "humanizer@humanizer", "version": "1.0.0", "scope": "project", "enabled": true, "installPath": "cache"},
    {"id": "pstack@cursor-plugins", "version": "1.0.0", "scope": "user", "enabled": true, "installPath": "cache"}
  ],
  "marketplaces": [
    {"name": "impeccable", "source": "github", "repo": "pbakaus/impeccable"},
    {"name": "humanizer", "source": "git", "url": "ssh://git@github.com/blader/humanizer.git"},
    {"name": "cursor-plugins", "source": "github", "repo": "cursor/plugins"}
  ]
}
JSON
printf '%s\n' \
  'plugin list --json' \
  'plugin marketplace list --json' \
  'plugin marketplace update impeccable' \
  'plugin update impeccable@impeccable --scope user' \
  'plugin marketplace add Leonxlnx/taste-skill' \
  'plugin install taste-skill@taste-skill --scope user' \
  'plugin marketplace update humanizer' \
  'plugin install humanizer@humanizer --scope user' \
  'plugin marketplace update cursor-plugins' \
  'plugin update pstack@cursor-plugins --scope user' > "$TMP_HOME/companions-expected.log"
PLAYBOOK_STUB_LOG="$(native_path "$TMP_HOME/companions-calls.log")" \
  PLAYBOOK_STUB_STATE="$(native_path "$TMP_HOME/companions-state.json")" \
  CLAUDE_CONFIG_DIR="$(native_path "$COMP_HOME")" bash install/install.sh --full > "$TMP_HOME/companions.log" 2>&1
companions_status=$?
if (( companions_status == 0 )) \
    && diff -q "$TMP_HOME/companions-expected.log" "$TMP_HOME/companions-calls.log" >/dev/null 2>&1 \
    && grep -q 'The companion plugins are not part of this playbook.' "$TMP_HOME/companions.log" \
    && grep -q 'Skipping intuitive-software-design@arcanedge-plugins: intuitive-software-design is synced from claude.ai' "$TMP_HOME/companions.log" \
    && grep -q 'Companion plugins: 2 installed, 2 updated or already current, 1 skipped, 0 failed.' "$TMP_HOME/companions.log" \
    && grep -q 'is a standalone copy of humanizer' "$TMP_HOME/companions.log"; then
  pass "full install refreshes or adds each marketplace, installs or updates at user scope, keeps an enabled pstack updated without --with-pstack, leaves a synced-only companion alone, and flags a standalone copy"
else
  fail "companion step ran the wrong commands or reported the wrong outcome (exit $companions_status)"
  diff "$TMP_HOME/companions-expected.log" "$TMP_HOME/companions-calls.log" 2>&1 | head -20
  tail -20 "$TMP_HOME/companions.log"
fi

echo "== a failed companion step is reported, the rest still run, and the exit code is 3 =="
# The arcanedge-plugins name belongs to another source, Impeccable is installed
# from another marketplace, adding Taste's marketplace fails, and Humanizer's
# marketplace is configured by an https URL in another letter case.
FAIL_HOME="$TMP_HOME/companions-fail"
cat > "$TMP_HOME/companions-fail-state.json" <<'JSON'
{
  "plugins": [
    {"id": "impeccable@another-catalog", "version": "1.0.0", "scope": "user", "enabled": true, "installPath": "cache"},
    {"id": "pstack@pstack-local", "version": "0.2.0", "scope": "user", "enabled": true, "installPath": "cache"}
  ],
  "marketplaces": [
    {"name": "arcanedge-plugins", "source": "directory", "path": "/local/fork"},
    {"name": "humanizer", "source": "url", "url": "https://github.com/Blader/Humanizer/"}
  ],
  "fail": ["plugin marketplace add Leonxlnx/taste-skill"]
}
JSON
printf '%s\n' \
  'plugin list --json' \
  'plugin marketplace list --json' \
  'plugin marketplace add Leonxlnx/taste-skill' \
  'plugin marketplace update humanizer' \
  'plugin install humanizer@humanizer --scope user' > "$TMP_HOME/companions-fail-expected.log"
PLAYBOOK_STUB_LOG="$(native_path "$TMP_HOME/companions-fail-calls.log")" \
  PLAYBOOK_STUB_STATE="$(native_path "$TMP_HOME/companions-fail-state.json")" \
  CLAUDE_CONFIG_DIR="$(native_path "$FAIL_HOME")" bash install/install.sh --full --with-pstack > "$TMP_HOME/companions-fail.log" 2>&1
companions_fail_status=$?
if (( companions_fail_status == 3 )) \
    && diff -q "$TMP_HOME/companions-fail-expected.log" "$TMP_HOME/companions-fail-calls.log" >/dev/null 2>&1 \
    && grep -q 'the arcanedge-plugins marketplace is configured from another source' "$TMP_HOME/companions-fail.log" \
    && grep -q 'impeccable is already installed as impeccable@another-catalog' "$TMP_HOME/companions-fail.log" \
    && grep -q 'Skipping pstack@cursor-plugins: pstack is already installed as pstack@pstack-local' "$TMP_HOME/companions-fail.log" \
    && grep -q 'Companion plugins: 1 installed, 0 updated or already current, 3 skipped, 1 failed.' "$TMP_HOME/companions-fail.log" \
    && grep -q 'The playbook files are installed and verified, but 1 companion plugin step(s) failed' "$TMP_HOME/companions-fail.log" \
    && grep -q '^<!-- coding-agent-playbook-claude-code:start -->$' "$FAIL_HOME/CLAUDE.md"; then
  pass "a failed companion step exits 3 after the playbook installs, other companions still run, and foreign sources are left alone"
else
  fail "companion failure handling is wrong (exit $companions_fail_status)"
  diff "$TMP_HOME/companions-fail-expected.log" "$TMP_HOME/companions-fail-calls.log" 2>&1 | head -20
  tail -20 "$TMP_HOME/companions-fail.log"
fi

echo "== support-only mode runs the companion step, and --with-pstack installs pstack from its publisher =="
OPT_HOME="$TMP_HOME/companions-pstack"
cat > "$TMP_HOME/companions-pstack-state.json" <<'JSON'
{
  "plugins": [
    {"id": "intuitive-software-design@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "impeccable@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "taste-skill@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "humanizer@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"}
  ],
  "marketplaces": []
}
JSON
printf '%s\n' \
  'plugin list --json' \
  'plugin marketplace list --json' \
  'plugin marketplace add cursor/plugins' \
  'plugin install pstack@cursor-plugins --scope user' > "$TMP_HOME/companions-pstack-expected.log"
PLAYBOOK_STUB_LOG="$(native_path "$TMP_HOME/companions-pstack-calls.log")" \
  PLAYBOOK_STUB_STATE="$(native_path "$TMP_HOME/companions-pstack-state.json")" \
  CLAUDE_CONFIG_DIR="$(native_path "$OPT_HOME")" bash install/install.sh --support-only --with-pstack > "$TMP_HOME/companions-pstack.log" 2>&1
pstack_status=$?
if (( pstack_status == 0 )) \
    && diff -q "$TMP_HOME/companions-pstack-expected.log" "$TMP_HOME/companions-pstack-calls.log" >/dev/null 2>&1 \
    && grep -q '^# Global Reference Documents and Subagent Support$' "$OPT_HOME/CLAUDE.md" \
    && grep -q 'Companion plugins: 1 installed, 0 updated or already current, 4 skipped, 0 failed.' "$TMP_HOME/companions-pstack.log"; then
  pass "support-only mode runs the companion step, and --with-pstack adds the publisher's marketplace and installs pstack at user scope"
else
  fail "the opt-in pstack install or the support-only companion step is wrong (exit $pstack_status)"
  diff "$TMP_HOME/companions-pstack-expected.log" "$TMP_HOME/companions-pstack-calls.log" 2>&1 | head -20
  tail -20 "$TMP_HOME/companions-pstack.log"
fi

echo "== a disabled pstack is left alone without --with-pstack =="
OFF_HOME="$TMP_HOME/companions-pstack-off"
cat > "$TMP_HOME/companions-pstack-off-state.json" <<'JSON'
{
  "plugins": [
    {"id": "intuitive-software-design@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "impeccable@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "taste-skill@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "humanizer@synced", "version": "1.0.0", "scope": "synced", "enabled": true, "installPath": "synced"},
    {"id": "pstack@cursor-plugins", "version": "1.0.0", "scope": "user", "enabled": false, "installPath": "cache"}
  ],
  "marketplaces": [
    {"name": "cursor-plugins", "source": "github", "repo": "cursor/plugins"}
  ]
}
JSON
printf '%s\n' \
  'plugin list --json' \
  'plugin marketplace list --json' > "$TMP_HOME/companions-pstack-off-expected.log"
PLAYBOOK_STUB_LOG="$(native_path "$TMP_HOME/companions-pstack-off-calls.log")" \
  PLAYBOOK_STUB_STATE="$(native_path "$TMP_HOME/companions-pstack-off-state.json")" \
  CLAUDE_CONFIG_DIR="$(native_path "$OFF_HOME")" bash install/install.sh --full > "$TMP_HOME/companions-pstack-off.log" 2>&1
pstack_off_status=$?
if (( pstack_off_status == 0 )) \
    && diff -q "$TMP_HOME/companions-pstack-off-expected.log" "$TMP_HOME/companions-pstack-off-calls.log" >/dev/null 2>&1 \
    && grep -q 'pstack@cursor-plugins is installed but disabled, so it is left alone.' "$TMP_HOME/companions-pstack-off.log" \
    && grep -q 'Companion plugins: 0 installed, 0 updated or already current, 4 skipped, 0 failed.' "$TMP_HOME/companions-pstack-off.log"; then
  pass "a disabled pstack is neither updated nor counted without --with-pstack"
else
  fail "a disabled pstack was touched or miscounted (exit $pstack_off_status)"
  diff "$TMP_HOME/companions-pstack-off-expected.log" "$TMP_HOME/companions-pstack-off-calls.log" 2>&1 | head -20
  tail -20 "$TMP_HOME/companions-pstack-off.log"
fi

echo "== --without-pstack leaves an enabled pstack alone =="
HOLD_HOME="$TMP_HOME/companions-pstack-hold"
sed 's/"enabled": false/"enabled": true/' "$TMP_HOME/companions-pstack-off-state.json" > "$TMP_HOME/companions-pstack-hold-state.json"
PLAYBOOK_STUB_LOG="$(native_path "$TMP_HOME/companions-pstack-hold-calls.log")" \
  PLAYBOOK_STUB_STATE="$(native_path "$TMP_HOME/companions-pstack-hold-state.json")" \
  CLAUDE_CONFIG_DIR="$(native_path "$HOLD_HOME")" bash install/install.sh --full --without-pstack > "$TMP_HOME/companions-pstack-hold.log" 2>&1
pstack_hold_status=$?
if (( pstack_hold_status == 0 )) \
    && grep -q '"enabled": true, "installPath": "cache"' "$TMP_HOME/companions-pstack-hold-state.json" \
    && diff -q "$TMP_HOME/companions-pstack-off-expected.log" "$TMP_HOME/companions-pstack-hold-calls.log" >/dev/null 2>&1 \
    && grep -q 'Leaving pstack@cursor-plugins alone (--without-pstack).' "$TMP_HOME/companions-pstack-hold.log" \
    && grep -q 'Companion plugins: 0 installed, 0 updated or already current, 4 skipped, 0 failed.' "$TMP_HOME/companions-pstack-hold.log"; then
  pass "--without-pstack neither updates nor counts an enabled pstack"
else
  fail "--without-pstack touched or miscounted an enabled pstack (exit $pstack_hold_status)"
  diff "$TMP_HOME/companions-pstack-off-expected.log" "$TMP_HOME/companions-pstack-hold-calls.log" 2>&1 | head -20
  tail -20 "$TMP_HOME/companions-pstack-hold.log"
fi

echo "== a missing Claude Code CLI is reported with exit code 3 =="
# Only Python's own directory is on PATH, so neither the stub nor a real CLI is found.
PY_BIN="$(command -v python3)"
PY_DIR="$(dirname "$PY_BIN")"
if compgen -G "$PY_DIR/claude*" >/dev/null; then
  echo "skip  a claude command sits next to python3, so PATH cannot leave it out"
else
  NOCLI_HOME="$TMP_HOME/no-cli"
  env PATH="$PY_DIR" CLAUDE_CONFIG_DIR="$(native_path "$NOCLI_HOME")" "$PY_BIN" install/install.py --full > "$TMP_HOME/no-cli.log" 2>&1
  no_cli_status=$?
  if (( no_cli_status == 3 )) \
      && grep -q "The Claude Code CLI ('claude') is not on PATH" "$TMP_HOME/no-cli.log" \
      && grep -q '^<!-- coding-agent-playbook-claude-code:start -->$' "$NOCLI_HOME/CLAUDE.md"; then
    pass "without the CLI, the playbook still installs and the run exits 3 with the reason"
  else
    fail "a missing CLI was not reported with exit 3 (exit $no_cli_status)"; tail -10 "$TMP_HOME/no-cli.log"
  fi
fi

echo "== installer fails loudly on an incoherent skill package =="
CLONE="$TMP_HOME/clone"
mkdir -p "$CLONE"
cp -r agents skills custom-instructions install "$CLONE/"

# A package missing a file its own SKILL.md points at.
rm -f "$CLONE/skills/worktree-lifecycle/references/worktrees.md"
if CLAUDE_CONFIG_DIR="$(native_path "$TMP_HOME/home4")" bash "$CLONE/install/install.sh" --full --skip-companions >/dev/null 2>&1; then
  fail "installer exited 0 despite a packaged reference its SKILL.md names being absent"
else
  pass "installer exits non-zero when a packaged reference is missing"
fi
[[ -e "$TMP_HOME/home4" ]] && fail "installer wrote into the home before its source check failed"

# A directory under skills/ that is not a package. Put back the file the
# previous case removed so this run fails for the new reason, not the old one.
cp skills/worktree-lifecycle/references/worktrees.md "$CLONE/skills/worktree-lifecycle/references/worktrees.md"
mkdir -p "$CLONE/skills/not-a-package"
printf 'no frontmatter here
' > "$CLONE/skills/not-a-package/notes.md"
if CLAUDE_CONFIG_DIR="$(native_path "$TMP_HOME/home5")" bash "$CLONE/install/install.sh" --full --skip-companions >/dev/null 2>&1; then
  fail "installer exited 0 despite a directory under skills/ with no SKILL.md"
else
  pass "installer exits non-zero when a directory under skills/ has no SKILL.md"
fi
[[ -e "$TMP_HOME/home5" ]] && fail "installer wrote into the home before rejecting the incoherent package"

# A loose file sitting directly under skills/, belonging to no package.
rm -rf "$CLONE/skills/not-a-package"
printf 'stray
' > "$CLONE/skills/loose.md"
if CLAUDE_CONFIG_DIR="$(native_path "$TMP_HOME/home6")" bash "$CLONE/install/install.sh" --full --skip-companions >/dev/null 2>&1; then
  fail "installer exited 0 despite a loose file directly under skills/"
else
  pass "installer exits non-zero when a file sits loose under skills/"
fi
[[ -e "$TMP_HOME/home6" ]] && fail "installer wrote into the home before rejecting the loose file"
rm -f "$CLONE/skills/loose.md"

echo "== launcher parity (skipped without pwsh) =="
if command -v pwsh >/dev/null 2>&1; then
  # Both launchers run install.py; this proves they pass the mode through and
  # end up with byte-identical homes.
  for mode in full support-only; do
    sh_home="$TMP_HOME/parity-sh-$mode"
    ps_home="$TMP_HOME/parity-ps-$mode"
    if [[ "$mode" == "full" ]]; then
      CLAUDE_CONFIG_DIR="$(native_path "$sh_home")" bash install/install.sh --full --skip-companions >/dev/null 2>&1
      CLAUDE_CONFIG_DIR="$(native_path "$ps_home")" pwsh -NoProfile -File install/install.ps1 -Full -SkipCompanions >/dev/null 2>&1
    else
      CLAUDE_CONFIG_DIR="$(native_path "$sh_home")" bash install/install.sh --support-only --skip-companions >/dev/null 2>&1
      CLAUDE_CONFIG_DIR="$(native_path "$ps_home")" pwsh -NoProfile -File install/install.ps1 -SupportOnly -SkipCompanions >/dev/null 2>&1
    fi
    if diff -r "$sh_home" "$ps_home" >/dev/null 2>&1; then
      pass "launchers produce byte-identical homes ($mode mode)"
    else
      fail "install.sh and install.ps1 produce different output ($mode mode)"
      diff -r "$sh_home" "$ps_home" 2>&1 | head -20
    fi
  done
else
  echo "skip  pwsh not installed; CI runs this check"
fi

echo "== no installer run called the Claude Code CLI outside a scenario =="
# Runs that pass --skip-companions, dry runs, runs with invalid arguments, and
# runs that fail before the companion step must not call claude at all.
if [[ -s "$TRAP_LOG" ]]; then
  fail "an installer run called claude outside a companion scenario:"; head -5 "$TRAP_LOG"
else
  pass "every claude call went to a scenario stub"
fi

echo
if (( FAILURES > 0 )); then
  echo "$FAILURES check(s) failed."
  exit 1
fi
echo "All checks passed."
