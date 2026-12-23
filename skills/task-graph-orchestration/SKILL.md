---
name: task-graph-orchestration
description: Plan work whose handoffs, conflicting writes, approval gates, or verification dependencies affect what can proceed or must be rechecked. Keep linear work lightweight, including mechanical changes across many files.
---

# Task Graph Orchestration

For work complicated enough that "what can start now?" stops being obvious, write the topology down before you execute it.

This is a planning discipline expressed in Markdown. It adds **no** graph database, scheduler, runner, schema package, or orchestration framework. You still do the ordinary work yourself, with an optional bounded helper only where one earns its cost; the graph is how you keep track of what is ready, what is blocked, and what a failure invalidated — whether one agent or several execute the nodes.

## When it earns its cost

Use a formal graph when several of these hold:

- Multiple independent investigations can run concurrently.
- One agent must carry many interdependent items without losing track of which are ready, or several helpers will be involved.
- Many similar items must be audited or transformed with no omissions.
- Results need layered consolidation.
- Implementation branches share contracts, schemas, interfaces, or mutable state.
- A schema or interface change creates downstream consumers.
- The result is hard for the user to verify by eye.
- The task ends in deployment, deletion, publication, outbound communication, or another approval-gated action.

What decides it is whether handoffs, conflicting writes, layered consolidation, or separate verification and approval gates affect what can proceed or which work a failure invalidates. File count alone is not enough: a mechanical change across many files can stay linear, while a two-file migration can need a graph when its rollout order matters.

Skip it when the work is small, genuinely linear, dominated by one coherent design judgment, confined to tightly coupled writes, or simply cheaper to do than to model, unless the user or a governing skill asks for a formal graph. Skipping the graph does not mean skipping the skills that apply, the verification, or the normal engineering loop.

## Preflight

1. Read the request, the repository state, the applicable `CLAUDE.md`, the validation surfaces, and who already owns what.
2. **Run `multi-session-coordination` first** if other sessions, branches, worktrees, pull requests, or active-work records might touch this. Treat their work as external constraints; your graph does not control it.
3. State the goal and the observable success criteria. Distinguish the requested result from any method the request suggests, and note which parts can still proceed if a dependency fails.
4. Select the skills whose triggers apply to this work, read each entrypoint before the work it covers, and note which nodes each skill governs.
5. Set the helper launch and retry allowance before any node is assigned to a helper. Zero is a valid allowance; most graphs the root executes itself need none.
6. Note the main session's model for provenance only, where you can observe it. It does not set a helper's route — a helper's model is chosen for its work on a default route, or is the user's selection for that assignment, and its effort comes from its definition.
7. Identify every action that will need explicit approval — audience-facing, destructive, irreversible, sensitive, production-affecting, materially costly, or outside current authority.
8. Read `references/templates/task-graph.md` before creating a graph artifact.
9. Use the `worktree-lifecycle` skill if any node proposes or already uses an auxiliary checkout.
10. Use the `feature-branch-lifecycle` skill if any node creates, integrates, promotes, or deletes a branch. A branch is not automatically a node.

Keep a medium graph in your working plan. For long-running, multi-phase, or multi-session work, write `.claude/coordination/task-graphs/<task-slug>.md` when repository policy allows a local coordination artifact. Do not create a repository artifact for an informational question or a task that does not authorize changes.

## Define the nodes

Each node gets:

- a stable ID
- one bounded goal
- an executor — yourself by default; a named subagent role only where the node's bounded output has a concrete benefit from a helper (independent evidence, genuine parallelism, or reading you would rather keep out of your context). Orchestration, integration, verification, approval, and final acceptance are always yours.
- the skills that govern its method and required checks, if any
- its authoritative inputs
- a declared output shape and acceptance condition
- only the upstream nodes whose **accepted output it actually consumes**
- read scope, and write ownership if it edits
- an exact workspace
- a verification gate proportionate to the risk
- a status

A node describes work and its dependencies, never an agent hierarchy. When a helper executes one, its role, model, effort, permission mode, tool boundary, and write ownership belong in a separate helper-assignment record — see the template — so the topology stays readable and a node never implies a dispatch.

## Audit every edge

For each proposed dependency, ask one question:

> **Can the downstream node begin correctly without an accepted output or decision from the upstream node?**

If yes, there is no data dependency. Delete the edge. Narrative order is not dependency, and every false edge costs you parallelism.

Then look separately for the constraints that do not appear as data edges:

- overlapping file or mutable-state writes
- schemas, migrations, interfaces, public contracts
- shared ports, services, environments, locks, credentials, rate limits
- cost or resource ceilings
- active ownership in another session or worktree
- worktree base-state requirements
- destructive, irreversible, production, or audience-facing actions

Add explicit consolidation nodes where several outputs must combine. Add independent verification nodes for high-risk claims. Add approval nodes immediately before actions that need authorization. Then identify the path that actually controls completion, and the initial ready set.

## Execute only what is ready

A node is ready when every declared dependency has an **accepted** output and every hidden constraint is satisfied.

A blocked node holds only the nodes that depend on it. Keep executing every other ready node, and keep the task active while any authorized work can proceed.

- Execute ready nodes yourself, in an order that respects the edges. A node is not a reason to launch a helper.
- Hand a ready node to a helper only when the executor decision above holds, the allowance has room, and there is runtime, safety, permission, and ownership capacity. Concurrent-subagent limits are backpressure, not a reason to queue speculative work.
- If parallelism is unavailable, run ready nodes sequentially while preserving dependencies.
- Keep architecture, security judgment, destructive operations, migrations, concurrency design, public API compatibility, and final acceptance with yourself.
- For helper-executed nodes: use `plan` mode roles for exploration, research, and review; `default` for write-capable roles. Remember `plan`-mode subagents cannot reliably run suites — route execution to `test-triager`.
- For helper-executed nodes: first confirm the helper is worth its cost for that node — a graph node is never a reason by itself. Then pass the model explicitly on every dispatch — chosen for the node's work (by default `haiku` for lookup or extraction, `opus` for judgment), or the specific model the user selected for that assignment — and use a bundled role so its definition's effort applies. The default routes are the same at every layer, for retries, and for replacements; a forced subagent model or an allowlist substitution is a constraint to report, not a substitute to accept.
- Start in the shared workspace with an auxiliary-worktree budget of zero. Only you may authorize `isolation: worktree`, and descendants never request it.

When a helper executes a node, write the assignment with the `subagent-orchestration` skill and add:

```text
Graph node:
Depends on (accepted outputs consumed):
Declared inputs:
Applicable skills (name and entrypoint path, read before the covered work):
Output shape and acceptance condition:
Read scope / write ownership:
Model: [haiku or opus, chosen for this node's work]
Role (its definition sets the effort, unless the user selected a level):
Permission mode and tools:
Exact workspace:
Verification gate:
```

A subagent must not restructure your graph, consume undeclared inputs, widen its own capabilities, or report a blocked dependency as complete. A `local-orchestrator` manages only its declared subtree, and returns its output or an exact gap.

## Update state after every node completes

1. Check the output against its acceptance condition and the primary evidence.
2. Record status, evidence, artifacts, and any assumption that changed.
3. Keep dependents blocked while an output is missing, failed, or rejected.
4. Recompute the ready set, and start the newly ready work without waiting for another instruction.
5. Before consolidating, write down which node IDs you expected, received, are missing, failed, or blocked.

For large fan-out, consolidate in layers. Preserve node IDs, paths, evidence references, counts, severity, and confidence. Do not collapse specific findings into a vague summary — that is where completeness silently disappears. Confirm every expected node appears exactly once or is explicitly listed as ready, running, missing, failed, blocked, or superseded.

## Recover and resume

When a node is blocked, record the affected nodes, the outstanding result, the exact obstacle, each recovery attempt with its result, the condition for resuming, and the first action after that condition is rechecked.

When you resume — after a blocker clears, an interruption, or compaction — work from the task record rather than from memory:

1. Find the last verified state, the open gates, and the earliest unresolved dependency.
2. Recheck what may have changed: inputs, file ownership, repository state, permissions, and approvals. Return a blocked node to `Ready` only after that check.
3. Reuse accepted results whose inputs still hold. Reopen a completed node only when changed evidence or a changed dependency invalidates it.
4. Invoke this skill again after compaction when you still need its later steps. Claude Code keeps only the start of each invoked skill in the compacted context.

## Verify and retry narrowly

Use an independent `senior-reviewer` or `test-triager` node when risk, blast radius, or unverifiable synthesis warrants it. Give the verifier the source artifacts and the acceptance criteria — **not** the producer's summary. A verifier handed a summary verifies the summary.

When a gate fails:

- Keep accepted outputs from unrelated nodes.
- Keep independent work moving. When the chosen method caused the failure, try a different authorized method instead of repeating it.
- Preserve the agreed outcome and acceptance criteria. Get the user's approval before substituting a different result.
- Rerun or rework the failed node after stating the failure evidence and what will change. If a helper ran it, the retry stays on the same route — the default for the work, or the user's selection for that assignment — and consumes the allowance; a different model is not a substitute for a sharper assignment, and effort is never raised to make it pass.
- Rerun downstream nodes **only** where the input they consumed actually became invalid.
- Update the affected portion of the graph when the failure reveals a missing dependency or a wrong decomposition.
- Stop retrying when the same failure repeats, and record the blocker.
- When a correction changes what an independent verification covered, rerun that verification for the affected part before you accept the node.

Use the graph to inform progress updates. Tell the user about changes to the expected result, dependencies, timing, or decisions they can still influence, and keep routine node transitions in the task record.

Before completion, compare the result with the original request and every later instruction, not only with the graph. Verify combined behavior and the final diff, confirm the completeness counts, and confirm that no required node, finding, deliverable, or approval gate is still open. Reconcile every task-created auxiliary worktree.

Report the task as blocked only when no remaining authorized action can advance the requested outcome. Then state what is unfinished, the obstacle, what you tried, the smallest decision, permission, or external change needed, and the first action to resume.

## Approval gates

Do the safe inspection, reversible preparation, and validation before the gate.

Immediately before the gated action, check whether an explicit request or a still-valid approval covers its exact target, scope, consequences, audience, and material cost. When it does, proceed and state what you did. When authority is missing, or a binding rule calls for a separate confirmation, state the exact target, scope, consequences, cost, audience, and rollback path, and ask; keep the independent work moving while you wait. Any expansion needs authority for the new scope.

The active permission mode still applies, and you never change or bypass it to avoid a prompt. Approval of the plan, or of an earlier node, does not authorize a broader or different irreversible action.

## What this is not

Soft semantics, not a scheduler. Concurrency may be unavailable, graph state can drift, your dependency classification can be wrong, and there is no caching or transactional state. Recheck repository state, ownership, node inputs, permission mode, and approval status at every consequential transition.

The graph authorizes nothing by itself — not helpers, not nesting, not worktrees, not spending. Each of those has its own gate.

Do not describe the result to the user as a graph runtime or a mechanically enforced workflow. It is a plan you are keeping honestly.
