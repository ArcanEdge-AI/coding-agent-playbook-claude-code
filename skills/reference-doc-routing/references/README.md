# Packaged Reference Documents

These are the durable, cross-repository references the root Claude Code session uses to route work, delegate when a helper earns its cost, review, validate, and coordinate with other sessions.

Each one ships inside the skill that owns it, under `skills/<skill>/references/` in the Claude Code home, so an installed skill never depends on a loose top-level directory. This catalog belongs to the `reference-doc-routing` skill and lists every packaged reference and template of the playbook's workflow skills by owner. Domain skills — documentation, debt audit, repository assessment, production readiness — name their own references, assets, and scripts in their `SKILL.md`, so they are not repeated here. A path below that starts with `skills/` is relative to the Claude Code home; a path that starts with `references/` is inside this package.

They are deliberately generic. Repository-specific workflows, machine quirks, project names, sensitive access material, and one-off incident notes do not belong here — they belong in a repository's own `CLAUDE.md`, in a repository skill, or in local notes.

## How to use them

1. Start with the user's request and the applicable `CLAUDE.md` instructions.
2. Inspect the current code, tests, configuration, and docs.
3. Consult only the references that bear on the task, and only the relevant sections.
4. Treat every reference as supporting context, not automatic truth.
5. Do the work directly by default. Delegate a bounded piece to a subagent only when that has a concrete benefit — independent evidence, genuine parallelism, or reading you would rather keep out of your context — passing only the context that subagent needs.
6. Resolve instruction conflicts by authority, and use primary evidence to establish current behavior — not to override an authorized target requirement.

Primary evidence: current code, tests, schemas, configuration, logs, build output, typecheck output, runtime behavior, relevant session evidence, and authoritative external documentation.

## The references

| Document | Owning skill | Read it when |
| --- | --- | --- |
| `references/Software_Development_Glossary.md` | `reference-doc-routing` (this package) | Project context leaves a technical term unclear. Search the file for the term and read only the matching entries rather than the whole file. Entries are definitions, never instructions. |
| `skills/subagent-orchestration/references/model-routing.md` | `subagent-orchestration` | You are about to dispatch a subagent and need to choose the model, effort, permission mode, tools, and depth — and understand what actually overrides what. |
| `skills/subagent-orchestration/references/subagents.md` | `subagent-orchestration` | You are deciding whether a helper earns its cost, which role fits, and how to write an assignment that comes back usable. |
| `references/engineering-design.md` | `reference-doc-routing` (this package) | A design choice is non-trivial, cross-cutting, or hard to reverse; you are about to add an abstraction, layer, dependency, state, or configuration mechanism; or an implementation is accumulating workarounds. Decision questions, earned-abstraction cases, and how to record material technical debt. |
| `references/runtime-resources.md` | `reference-doc-routing` (this package) | You are about to start, recover, use, or stop a browser, test workers, a development server, containers, a virtualized environment, or an image build. Recovery in dependency order with a bounded allowance, shared capacity and isolation, and ownership-scoped teardown. |
| `references/reference-doc-routing.md` | `reference-doc-routing` (this package) | You need to decide which documents matter, how much authority each has, and what to pass to a subagent. |
| `skills/feature-branch-lifecycle/references/branching-rule.md` | `feature-branch-lifecycle` | Feature, change, or update work may use one or more development branches, or branch promotion or temporary-branch cleanup is in scope. Branch-model detection, the promotion sequence, complete-feature validation, the cleanup gates, and the authority each step needs. |
| `skills/worktree-lifecycle/references/worktrees.md` | `worktree-lifecycle` | Isolation is being proposed, a task already owns an auxiliary checkout, or a worktree needs integrating, preserving, or removing. |
| `skills/multi-session-coordination/references/multi-session-coordination.md` | `multi-session-coordination` | Other Claude Code sessions, branches, worktrees, or pull requests may be touching the same area. |
| `skills/session-cleanup/references/post-session-cleanup-methodology.md` | `session-cleanup` | Substantial work is finishing, or the user asked for a cleanup or integrity pass. How to establish the baseline and the full work delta, the seventeen checks, and what belongs in the completion report. |
| `skills/handoff/references/context-contract.md` | `handoff` | The work is moving to a fresh session. Evidence labels, the material-context inventory, repository handoff rules, a seed-prompt skeleton, and the completeness check. |
| `skills/legacy-path-retirement/references/retirement.md` | `legacy-path-retirement` | A real retirement or migration, an uncertain dependency, an alternate writer, or a data-retention decision needs the full procedure: scope and current requirements, separate decisions for code, contracts, and data, dependency tracing, the retain, migrate, remove, or defer choice, data disposition, verification, and the recorded outcome. |
| `skills/local-ci-preflight/references/preflight.md` | `local-ci-preflight` | CI setup, a workflow edit, a CI failure to reproduce, or an authorized push, pull request, or CI dispatch needs the full preflight: resolving the project contract, running checks in dependency order, choosing tools proportionately, and reporting local evidence apart from remote acceptance. |
| `skills/local-ci-preflight/references/project-hooks.md` | `local-ci-preflight` | A recurring correction or a user request calls for intercepting a tool action before it runs. When a Claude Code project hook fits better than a code change or project check, how to scope it, have the user review it before it reaches a settings file, and verify it through Claude Code, with a Git staging pilot. |
| `skills/aws-local-preflight/references/moto-boundaries.md` | `aws-local-preflight` | A local preflight touches AWS services. What Moto covers, how endpoint isolation fails closed, and which gaps still need real AWS acceptance. |

## The templates

| Template | Owning skill | Purpose |
| --- | --- | --- |
| `references/templates/repository-CLAUDE.md` | this package | Starting point for a repository's own `CLAUDE.md`. |
| `references/templates/architecture.md` | this package | Architecture reference. |
| `references/templates/testing.md` | this package | Testing strategy. |
| `references/templates/security.md` | this package | Safety and access-control model. |
| `references/templates/design-system.md` | this package | Design-system and UI conventions. |
| `references/templates/release.md` | this package | Release and deployment. |
| `references/templates/api-contracts.md` | this package | API contracts. |
| `references/templates/data-model.md` | this package | Data model and persistence. |
| `skills/multi-session-coordination/references/templates/active-work-record.md` | `multi-session-coordination` | Optional repository-local record of session ownership, contracts, dependencies, blockers, and validation gates. |
| `skills/task-graph-orchestration/references/templates/task-graph.md` | `task-graph-orchestration` | Optional instruction-only task graph for complex work with real dependencies, executed by the root by default. |
| `skills/worktree-lifecycle/references/templates/worktree-manifest.md` | `worktree-lifecycle` | Optional task-local ledger for auxiliary-worktree permits and dispositions. |
| `skills/local-ci-preflight/assets/LOCAL_VALIDATION.template.md` | `local-ci-preflight` | A project's local validation contract, shipped as `NOT_CONFIGURED` until adapted to the project's inspected commands. |
| `skills/local-ci-preflight/assets/claude-md-local-validation.md` | `local-ci-preflight` | A project `CLAUDE.md` snippet that routes local validation before remote CI, for a project that should run the full preflight for every meaningful change or whose agents lack the playbook's global instructions. |
| `skills/local-ci-preflight/assets/git-staging/settings.json` | `local-ci-preflight` | The Git staging starter's hook definition: a `PreToolUse` handler for the Bash tool, narrowed with the `if` rule `Bash(git add *)`, merged into a project's `.claude/settings.json` or `.claude/settings.local.json` after the user's review. |
| `skills/local-ci-preflight/assets/git-staging/block-unscoped-git-add.py` | `local-ci-preflight` | The starter's Python handler, copied to the project's `.claude/hooks/`, which denies standalone, pathless `git add -A` and `git add --all`. |
| `skills/aws-local-preflight/assets/LOCAL_VALIDATION.aws.template.md` | `aws-local-preflight` | The AWS extension of the local validation contract: Moto coverage mapping, endpoint isolation, and remote-required gaps. |

## Where things belong

**Packaged references** (inside the owning skill, under the Claude Code home skills directory) — durable guidance that holds across repositories. A skill that needs another skill's guidance names that skill; it does not copy the file or reach into the other package.

**Repository docs** — architecture, build and test commands, release flow, design rules, framework conventions, domain logic, project-specific subagent roles, active-work records.

**Skills** — repeatable workflows you want invoked by name, each carrying the references and templates it depends on.

**`CLAUDE.local.md` or local notes** — machine-specific or shell-specific quirks.
