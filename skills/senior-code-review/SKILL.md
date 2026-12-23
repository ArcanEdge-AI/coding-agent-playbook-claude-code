---
name: senior-code-review
description: Use before finalizing a meaningful code change. Reviews the final diff for correctness, scope control, maintainability, validation gaps, safety risk, performance risk, accessibility risk, and subagent claims that still need verification.
---

# Senior Code Review

Run this before you tell the user the work is done. You are looking for the thing you would be embarrassed to have shipped.

Review the diff you are about to hand over, not the diff you intended to write. Read it with `git diff` and go through it as a reviewer who did not write it.

Before you report a material finding, look for the strongest evidence against it: the governing requirement, the path that actually executes, and any safeguard that already prevents the failure. Reproduce the failure when that is feasible. Keep demonstrated defects separate from plausible risks. When a finding is disputed, run the same check again. Retain, narrow, or withdraw the finding on the evidence, and state any uncertainty that remains.

## What to look for

**Correctness** — logic errors, off-by-one, inverted conditions, unhandled `null` or error paths, races, resource leaks, wrong assumptions about an API's contract.

**Regressions** — behavior the change alters that nobody asked it to alter, including behavior covered only indirectly.

**Contracts** — public API shape, serialized formats, persisted schemas, migrations, event payloads, config keys. Breakage here is expensive and often silent.

**Test gaps and test excess** — the specific E2E case that would have caught the bug, not "add more tests"; and on the other side, redundant tests, fixtures, or mocks, tests that pin implementation details, and tests that only preserve an abandoned partial fix instead of the intended final behavior. Before recommending any test code, including a temporary harness, ask which specific wrong outcome the existing checks and direct observation would miss, and weigh the effort to write, debug, and maintain the check. Flag redundant work and consequential gaps as separate findings. A sufficient existing check can justify zero new tests. A finding is any of these: a new case with no credible wrong result the remaining checks would miss; a lasting focused test outside an explicit repository exception for a named rule that is impractical to cover at a supported entry point; an optional harness retried after one evidence-based setup correction already failed; a production change made solely to satisfy a mock; a task-created diagnostic test, or the support code only it used, left behind, or removed before passing coverage carries its required assertions. Prefer an existing E2E flow, investigate a failure against the supported contract, and preserve user-owned tests. Build, lint, type checking, and static validation remain valid evidence for what they check. Consolidation keeps every still-required assertion and repository gate, and deleting a failing test never resolves its failure.

**Code comments** — the default is no new comment. Classify each comment the diff adds, removes, or affects, and leave the rest of the file's comments alone:

- **Required**: keep legal notices, tool directives, required public API documentation, and comments that the project or the user requires.
- **Essential constraint**: keep a brief statement of a constraint that names, structure, types, and contracts cannot express, such as a limit in an external system. Record a significant architectural decision in the project's decision docs.
- **Redundant**: remove a comment that repeats the code, narrates its steps, or explains a poor name. Fix the name.
- **Stale**: verify the current behavior, then correct or remove the comment.
- **Excuse**: a comment that justifies unfinished work, a known defect, avoidable complexity, or speculative compatibility points at a problem in the code. Fix the problem within scope, or record its impact and a concrete follow-up outside the code, before you remove the comment.

When a comment's purpose is unclear, check the surrounding code, tests, or history before removing it. When a new temporary workaround must ship, reuse an existing issue or open one in the project's tracker when you are authorized to. Record the affected behavior, why the workaround is needed, the intended fix, and the condition for removing it, and link the issue in the change summary. When filing is unavailable or unauthorized, put a ready-to-file issue in the handoff.

**Scope creep** — changes with no traceable link to the request, unrelated refactors, formatting churn, edits to generated, vendored, compiled, or package-owned files.

**Cleanup correctness** — imports, variables, types, functions, and files your change actually orphaned. Pre-existing dead code stays.

**Safety** — authentication, authorization, injection, secret handling, unsafe deserialization, path traversal, privilege boundaries.

**Performance** — new work in a hot loop, N+1 access, unbounded growth, a synchronous call on a latency path.

**Accessibility and interaction** — for UI changes: semantics, labels, contrast, keyboard reachability, visible focus, focus order, and where focus goes when a dialog closes or a view changes. When correctness depends on timing or motion, look for evidence of the whole sequence. Stills of the start and end do not show what happens between them.

**Maintainability and design** — naming that hides intent; new code that duplicates a component, dialog, hook, validator, or utility the project already had and the change could have reused or extended; an abstraction, layer, dependency, or piece of state that no concrete current requirement justifies; a substantial replacement of a working flow without evidence of a significant benefit over improving it once migration, verification, and maintenance costs are counted; speculative configurability; a duplicated source of truth or hidden coupling; a symptom patch where a root-cause fix at the correct boundary was in scope; a change that would ripple through unrelated components on a small requirement change; a pattern that fights the surrounding code.

**Completeness** — the integration and verification the change needed: an unconverted caller, a missed call site, a check that was required but never run. A smaller diff that leaves these behind is unfinished, not simpler, and a passing check for a partial fix or a mocked integration does not establish that the affected flow works. Neither does a success response on its own: where a duplicate or partial write is a credible risk, look for evidence of the resulting state.

**Legacy paths and data** — a compatibility path or fallback kept without a demonstrated dependency or explicit retention requirement, or removed while a consumer is still unresolved; a support commitment invented for a hypothetical user, an old test account, a fixture, or an intermediate development version; code retirement that discards useful data or configuration without authority, or drops a correctness safeguard the old path provided.

**Unrecorded tradeoffs** — material technical debt (a compatibility shim, a staged migration, a deferred cleanup) accepted without its scope, rationale, and follow-up condition written into the plan, the change description, or the project's docs. Minor implementation choices do not need this; material ones do.

**Unverified subagent claims** — anything a subagent asserted that you never checked against evidence. This is the most common gap in delegated work: a confident summary of a file, accepted without opening the file. Include the route: every dispatch went to a bundled role with a model passed explicitly — the default route for the work, or the specific model the user or an authorized maintainer selected for that assignment — and nothing suggests a forced or substituted model answered instead. Include the cost: a helper whose concrete benefit did not justify its context, coordination, and review overhead is a finding too.

**Self-review presented as independent review** — a required independent-verification gate claimed satisfied by your own reread, including one made through a role's perspective.

**Unreconciled workspaces** — task-created auxiliary worktrees without integration evidence and a final `removed` or `preserved` disposition.

**Unmet skill and graph deliverables** — a skill you selected whose required checks or outputs were never produced; a graph node or approval gate still open. Naming a skill is not applying it.

## The test

```text
Would I approve this in review, from someone else?
```

If not, keep the assessment itself read-only: report each risk with its proposed fix. When you are authorized to change the work, account for every material finding:

- **Confirmed**: correct it within scope, verify that the original failure is gone, and rerun the affected checks. The finding stays open until that evidence exists.
- **Rejected**: name the requirement, safeguard, or evidence that rules it out.
- **Deferred or blocked**: state the remaining risk and the next action.

Before you recommend approval, confirm that any required independent review still covers the corrected result. When a correction invalidates the evidence behind that review, have the affected part reviewed again. Do not hand over a change whose problems you can already name.

## Validation honesty

State exactly what you ran and what happened.

- Name the command and the result.
- Separate checks run now from historical results, pre-existing failures, and behavior you did not verify. A passing subset does not establish a new feature.
- If a relevant check did not run, say so and why. Do not describe an unrun check as passing.
- If a check failed and you could not fix it in scope, report the failure with its output.

A reported failure is a good outcome. A claimed pass that nobody observed is the worst thing this skill exists to prevent.

## Report

Follow the requested review format and any fields the project requires. Lead with actionable findings in severity order, each with its location, consequence, evidence, and recommended correction. If there are none, say so and name any material gaps. For a self-review, fold the result into your task response rather than a separate report.

Use this template when it helps summarize implementation work, and omit unused sections:

```text
Summary:
- [What changed, and what it does now that it did not before.]

Verification:
- Ran: [exact command]
  Result: [pass / fail / not run, with the reason]

Risks and notes:
- [Assumptions, remaining risk, unrelated issues you noticed but did not fix,
   subagent work you accepted and how you checked it, follow-ups.]
```
