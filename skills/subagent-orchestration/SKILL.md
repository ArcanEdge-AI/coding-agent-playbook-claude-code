---
name: subagent-orchestration
description: Use when considering or carrying out bounded delegation to Claude Code subagents. Uses subagents sparingly when a concrete benefit justifies the overhead or independent assistance is required, with task-based model routing, finite scope, and main-session verification.
---

# Subagent Orchestration

You own the task, and by default you do it. Subagents buy you three things — context isolation, parallelism, and independent judgment — and cost you the context you write into the prompt, the latency of the round trip, the checking the result needs, and visibility into how the work was done. Use them sparingly: delegate a bounded piece only when one of the three benefits outweighs those costs for it, or a governing instruction requires independent assistance, and write the assignment so the missing visibility does not matter.

Reading a bundled role's **Role perspective** and applying it yourself is not delegation and does not need this workflow. It leaves your model, effort, permissions, and ownership untouched, and it counts as self-review, so it does not satisfy an independent-verification gate. Use the steps below only when you are considering or carrying out an actual dispatch.

Full detail: `references/subagents.md` and `references/model-routing.md`.

## 1. Decide whether to delegate

Delegate when at least one is true:

- **Context isolation** — answering needs many files read, and you want the answer without the reading.
- **Parallelism** — several genuinely independent pieces can run at once.
- **Independent judgment** — a reviewer who never saw the implementer's reasoning will catch what the implementer cannot.

Do it yourself otherwise — and that is the normal case, including substantial multi-file work. Do not delegate because a role is available or cheap, because the task is large, because a graph has a node, because a perspective would be useful (apply it yourself), or because you have not used a subagent yet. Do not delegate tightly coupled work that would need its context rebuilt at every handoff, or work you have already done. No sequence of planner, implementer, reviewer, tester, and documentation passes is ever required.

Before the first dispatch, set a finite allowance of launches and retries within the authority you actually have, and for each helper note what it returns, how you will verify it, and the benefit. Keep framing, integration, validation, and the final answer. Direct work waives nothing: the skills, references, graph planning, and verification the task needs apply either way.

## 2. Pick the role

| The question | Role |
| --- | --- |
| How does this work? Where does the change go? Where is every call site? | `read-only-explorer` |
| Does this library really behave that way in our version? | `docs-researcher` |
| Why is this failing? | `test-triager` |
| Make this specific, already-designed change. | `isolated-worker` |
| Is this diff safe to accept? | `senior-reviewer` |
| Audit these many independent items, then consolidate. | `local-orchestrator` |
| Design this. | You. Not delegable. |

When the user explicitly asks for a specific agent type, use it, and keep its own instructions on the model you pass.

One consequence of permission modes worth remembering: `senior-reviewer` runs in `plan` mode and **cannot reliably run tests, linters, type checkers, or builds** — those commands prompt or go to the classifier. When a review needs a suite executed, that is `test-triager`, which runs in `default`.

## 3. Choose the model for the work

Pick the model for what the helper is actually being asked to do, to minimize the total cost of a correct, accepted result — tokens, the context you repeat into the prompt, retries, corrections, and your own verification afterwards — not the token price alone. Choose sufficient capability upfront; a cheap attempt that has to be redone is the expensive option.

| Work | Model on the call |
| --- | --- |
| Narrow lookup, extraction, file mapping, log summaries — evidence you check directly | `haiku` |
| Clear implementation, local fixes, bounded planning, straightforward review | `opus` |
| Difficult debugging, coupled changes, substantial review, conflicting evidence | `opus`, with a sharper, narrower assignment; if that is not enough, it is the next row |
| The hardest architecture questions and complex cross-system reasoning | You, on the model the user selected. Not delegated |

These are the default routes. Each bundled definition declares the default for its typical work — `haiku` on the two lookup roles, `opus` with `effort: medium` on the four judgment roles — and the call selects the actual model: pass it explicitly every time, including on a retry, a replacement, and a leaf a `local-orchestrator` dispatches. An Opus role given only extraction or a summary can be dispatched on `haiku`; judgment work never goes to Haiku by default; `sonnet` and `fable` are not default routes. The choice never follows the main session's model.

A user or authorized maintainer may select a specific model, a specific effort, or both for one assignment, within the host's, the organization's, and the spending limits. Pass that selection on the call, for that assignment only. Changing the shipped defaults is a separate policy decision, and a model's availability alone grants no authority to substitute it or to raise cost.

Otherwise the definition supplies the effort, and it overrides session effort while the subagent runs. So dispatch bundled roles, not built-in agent types, when reasoning depth matters; a `low`-effort session still gets `senior-reviewer` at `medium`. The two `haiku` roles set no effort, so they normally run at their model's own default; `references/model-routing.md` lists what can change that. Do not raise effort on your own judgment: `high`, `xhigh`, and `max` consume usage quickly on work you verify regardless. The call accepts `effort` in Claude Code v2.1.292 and later; on an older version, tell the user that the level cannot be set. The call's `model` accepts an alias, not a full model ID, so also say when no alias selects the version the user named.

Keep your own session as the user configured it: do not change its model or effort, and do not toggle fast mode, for yourself or on a helper's behalf. Two things can silently change what actually runs: `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` ignores every definition's model and blocks the per-call model (and on Claude Code before v2.1.251, a plain `CLAUDE_CODE_SUBAGENT_MODEL` already outranked the call), and an organization allowlist can substitute. If either is in effect or you cannot tell what ran, do not accept a substituted model: hold that assignment, continue the other authorized work, and report the missing route — or do the piece yourself when it does not need independent judgment. Only you reassign a helper's route, within the default routes or the user's selection for that assignment, on task evidence, and within the allowance; a helper never changes its own. Never route a child to `fable`, or raise its effort, to rescue a failing assignment — sharpen it once, then bring the work back.

## 4. Write the assignment

The subagent sees this and the `CLAUDE.md` files Claude Code loads for it — not your conversation, not the user's request, not the files you have open.

Give each helper a bounded question or implementation slice with a defined result, and limit its inputs, access, permissions, write scope, workspace, and spending to the assignment. An expressly requested read-only review can cover the whole candidate, even when that opinion is the remaining deliverable. You keep integration, acceptance, and final delivery.

```text
Goal:
[One outcome, stated so you could verify it.]

Context:
[The request, the constraint, the current state. Only what bears on this.]

Scope:
[Where to look or what to change.]

Non-goals:
[What to leave alone. This prevents the most common failure — scope drift.]

Skills:
[The applicable skills, each with its SKILL.md path, to read before the covered
work. Leaf roles cannot discover or invoke skills themselves — their `tools`
allowlist omits `Skill`.]

Write ownership:               (only for subagents that edit)
[Exact files this subagent owns. No concurrent sibling may own them too.]

Workspace:
[The current workspace. Do not create or request a worktree.]

Evidence required:
[Paths, symbols, command output, reproduction steps, citations.]

Acceptance condition:
[How you will decide the result is good.]

Stop and report if:
[The situations where stopping beats continuing.]
```

Keep the payload small: paths and accepted results, never transcripts or long logs.

For an independent review, send the candidate, its governing requirements and acceptance criteria, the primary evidence, and any known limitation the reviewer needs. Label earlier conclusions as claims to assess, and do not suggest the verdict you expect.

## 5. Run them in parallel when they are independent

Dispatch independent subagents in one message so they run concurrently.

Sequence only for a real dependency — the second genuinely cannot start without the first one's accepted output. Ordering that just reflects your list is not a dependency, and enforcing it costs you the parallelism.

Before parallel writers: confirm file ownership is disjoint. If it is not, serialize them. A separate worktree does not fix overlapping writes; it defers the conflict.

Claude Code caps concurrent subagents and fails spawns past the cap. Treat that as backpressure — let running work finish instead of queuing speculative work. Every launch, retry, and replacement counts against your allowance; expand it only for a newly discovered dependency, an invalidated gate, or a changed user scope, record why, and get the user's approval immediately before a material cost expansion.

## 6. Nesting, if you use `local-orchestrator`

Claude Code allows nesting three layers below the main conversation **by default**. This playbook uses two:

```text
layer 0   you
layer 1   direct worker, or local-orchestrator
layer 2   leaves — cannot spawn
```

There is no flag to verify before a `local-orchestrator` can dispatch; nesting is already on. The cap holds because every leaf role carries `disallowedTools: Agent`. An operator can additionally set `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` to `2`; that is hardening, not a precondition, and you do not change it from inside a task.

Assistance is flat by default: a helper does its bounded work without spawning. `local-orchestrator` is the one authorized nesting workflow, chosen explicitly by you for a slice with genuine fan-out. When one worker can do the slice, dispatch that worker.

## 7. Verify before you accept

A returned result is a claim.

- Does the evidence meet the acceptance condition, or does it just sound right?
- Do the named paths and symbols exist and say what the result says? Spot-check the load-bearing ones.
- Did anything outside scope change?
- Was validation actually run, or is its absence explained? A reason for omitting a check is not a passing check.
- Were the skills the assignment named actually applied? Their required outputs are the evidence; a mention is not.
- Did the child add machinery the assignment did not call for — an abstraction, state, configurability, or a workaround where a boundary fix was in scope?
- Did the helper earn its cost — did the benefit you recorded before dispatch actually arrive, and did it tell you something you did not already have?
- Have you read the final diff yourself?

Check each finding a helper reports against the governing requirement before you act on it. Correct the confirmed ones within scope and verify the correction yourself; a helper's report alone cannot establish that a correction worked. When a correction changes something a required independent review relied on, have the affected part reviewed again. The `senior-code-review` skill says how to close, reject, or defer a finding.

When two subagents disagree, resolve it against primary evidence — code, tests, schemas, logs, runtime behavior. Do not prefer the more confident one.

One retry with a sharper assignment is reasonable, after you state the failure evidence and what will change; it consumes the allowance and stays on the default route for the work or the user's selection for that assignment — a different model is not a substitute for a sharper assignment. A second identical failure is information: report the blocker. Prefer a bounded correction or finishing the piece yourself over a chain of reviewers, and never cancel required verification to finish sooner.

When a helper stalls, take over the feasible authorized work yourself. A stalled helper returns without its acceptance evidence, reports a blocker it cannot clear, or, running in the background, stops making progress. Before you take over, confirm that it has returned or been stopped through the supported controls, so nothing is still writing, and resolve any conflicting writes it left in the workspace. Then inspect its partial results, reuse what is valid, and recheck the outputs it affected. Sending the same subagent a follow-up message continues its assignment rather than taking it over, and it counts as a retry. Taking over never bypasses missing authority, the required route, or an independent-review gate: work that needed independent judgment still needs it. Do not repeat an unchanged approach.

Require independent verification for consequential changes to access boundaries, irreversible migrations, changes of comparable risk, and any repository-mandated review. Choose evidence or a qualified reviewer appropriate to that risk, keep separate human approvals in place, and report an unmet gate when the required check is unavailable.

Never accept a conclusion because it sounds confident.

## 8. Keep these decisions yourself

Architecture. Security, authentication, authorization, privacy. Payments. Destructive operations. Data migrations and persisted schemas. Concurrency, locking, caching. Public API compatibility. Release and production configuration. Final acceptance.

A subagent can gather the evidence. You make the call.

## 9. Worktrees

Start in the current workspace with an auxiliary-worktree budget of zero, and expect to stay there. Only you may authorize `isolation: worktree`, and only with the base ref recorded — an isolated subagent branches from the repository default branch, not your `HEAD`, unless `worktree.baseRef` is set to `head`.

One active auxiliary needs no extra approval; two or more need the user's. Before your final response, every task-created auxiliary is either integrated and removed, or preserved with an exact blocker. The `worktree-lifecycle` skill holds the full rules.

## 10. Report

Lead with the outcome. State what changed or was answered, what validation ran and what it produced, anything still blocked, and — when helpers were used — which ones, what you accepted from them, and how the allowance was spent. Before you finish, reconcile every assignment, open finding, and required check. For a helper still running: close an optional one whose output is no longer needed through the supported controls, preserving its useful output, and keep any required independent check open. Work you did directly gets no orchestration report.
