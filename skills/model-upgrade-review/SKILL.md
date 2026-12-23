---
name: model-upgrade-review
description: Review a new Claude model release, an adoption decision, or whether existing instructions, skills, agent definitions, and model routing still fit the current models. Read-only by default; recommends what to keep, simplify, update, consolidate, or retire.
---

# Model Upgrade Review

An instruction written for one model can slow down the next one. It can also be the only thing preventing a failure the next model still has. This review decides which, item by item, from evidence.

Start when a maintainer asks to review a release, evaluate adoption, or check whether existing guidance still fits. Ordinary use of a new model does not trigger the review, and the skill does not watch for releases.

**The review is read-only and returns recommendations.** Edits, routing changes, installs, removals, model comparisons, and paid runs each need their own authorization. A model release grants none of them.

## 1. Set the scope

Name the baseline model, the candidate model, the provider, the Claude Code version, and the decision the maintainer has to make. When the request leaves one open, take the configured model as the baseline and the newest generally available model in that family as the candidate, and say so.

## 2. Inventory what is active

| Component | Where to look |
| --- | --- |
| Global and project instructions | `CLAUDE.md` and `rules/` in the Claude Code home; the project's `CLAUDE.md`, `CLAUDE.local.md`, and `.claude/rules/`; managed policy |
| Skills | the Claude Code home, `.claude/skills/`, plugins, and the skills bundled with Claude Code |
| Agent definitions | the Claude Code home, `.claude/agents/`, and plugins, with each `model`, `effort`, `permissionMode`, and tool list |
| Model and effort settings | `model`, `effortLevel`, `modelSettings`, `availableModels`, and `fallbackModel` in settings; the `CLAUDE_CODE_*` and `ANTHROPIC_DEFAULT_*_MODEL` environment variables that select a model, effort, or nesting depth |
| Plugins and hooks | `claude plugin list --json`, the settings files, and `hooks` in skill and agent frontmatter |
| MCP servers | `.mcp.json` at the project root, the user-level `.claude.json`, and plugins; record server names only, because entries can hold credentials |
| Consumers | installers, validators, routing tables, templates, and documentation that name a model, an effort level, or a file set |

For each item, record the owner — this repository, the user, a third party, or Anthropic — and its state: published, committed, uncommitted, or installed. Record the revision of each repository and installed copy, and compare them, because an installed copy often lags. Report a setting by its name and never print a secret value. List anything you could not read.

A definition states a default, not what ran. Confirm effective settings where the host shows them: `/status` for the session, and `/tasks` for a running subagent.

Claude Code has audits for part of this. `/skill-doctor` reports what each skill costs in context and how often it is used. `/doctor prompt-audit`, with an optional path, checks instruction files, skills, and agent definitions for patterns written for older models, dead paths, and contradictions, and edits nothing until asked. Ask the user to run a command you cannot invoke. Treat the output as leads, not as dispositions.

## 3. Establish what changed in the models

Use current Anthropic sources rather than memory: the model overview, the release notes and prompting guide for the candidate, the migration, pricing, and deprecation pages, and Claude Code's model configuration page and changelog. Record each page and the date you checked it. Cover:

- new capabilities, and behavior the model or Claude Code now has without being told
- changed limits, known regressions, and tool support
- effort levels: which exist, the default, and whether the same name still means the same depth
- context window and compaction
- price, usage limits, and how the change affects the cost of an accepted result
- alias resolution by provider, and the minimum Claude Code version
- compatibility changes, retirement dates, and workarounds that may no longer be needed

A release note reports what Anthropic observed. It is not evidence about this repository's work.

## 4. Trace each assumption to its consumer

Search for model names, aliases, effort labels, version numbers, and "checked on" dates. Follow each one to whatever reads it: a frontmatter field, a validator, an installer constant, a routing table, an example, or prose. Separate active requirements from dated history. Report stale facts, defaults that contradict each other, two copies of one rule, and a validator that rejects a setting that is now valid or accepts one that no longer is.

## 5. Judge each instruction

Name the failure the instruction prevents. Then weigh the benefit of removing or shortening it against the regression that could follow.

| What the evidence shows | Lean toward |
| --- | --- |
| It carries domain knowledge, a user preference, an integration detail, an approval gate, or a safety control | Keep. Capability does not replace it |
| The candidate already does this unprompted in comparable work | Simplify or retire |
| It causes repeated approval requests, needless investigation, or excess tests | Simplify |
| Another layer states the same rule | Consolidate in the layer that owns it |
| It states a fact that changed | Update |
| It costs context on every task and helps only a few | Move it into the skill that needs it |
| Nobody can name a failure it prevents | Pending, until its dependents are checked |

Judge each generic constraint on its own. A list of ten rules is ten decisions.

## 6. Separate model effects from instruction effects

Use comparable existing evidence first: accepted work, review findings, retries, and corrections. When that does not settle a question, propose the smallest comparison that would, with its expected cost, and run it only when authorized.

1. Hold the model fixed and change one instruction at a time.
2. Hold the model fixed and compare the combined candidate with the baseline. Look for regressions, lost safeguards, and skills that no longer trigger.
3. Hold the instructions fixed and change the model.

Give every run the same starting state, tools, permissions, acceptance criteria, and budget, each in a fresh session. Record the model and effort that actually ran and any difference you could not avoid. Compare accepted outcomes, material errors, retries, human intervention, elapsed time, context use, and actual cost. Mark evidence that is missing or confounded. A clean install, a capability claim, or one good run does not show an improvement.

## 7. Give every item a disposition

- **Keep** — it still prevents a real failure or carries knowledge the model lacks.
- **Simplify** — the behavior matters, and fewer words would hold it.
- **Update** — the purpose stands, and a fact, name, or default changed.
- **Consolidate** — the rule belongs in one place and now sits in several.
- **Retire** — nothing depends on it, and required behavior survives without it.

Give each item a reason. Unchanged items can share one reason when each is still listed by name. Before you recommend **Retire**, show who invokes, links to, or validates the item, and how required behavior is preserved. Leave an uncertain item in place, mark it pending, and name the check that would settle it.

## 8. Report

Lead with the decision — adopt, adopt with changes, or wait — and how strong the evidence is. Then give:

- prioritized findings, each with the affected files, the proposed revision, the expected benefit, the regression risk, and how to validate it
- changes to model defaults or spending, listed separately because they need their own decision
- the dispositions
- unresolved evidence
- the smallest useful next action
