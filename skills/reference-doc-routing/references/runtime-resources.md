# Shared Runtime Resources

Use this reference when a task starts, recovers, uses, or stops a local runtime: a browser, test workers, a development server, containers, a virtualized environment, or an image build. Apply only the steps relevant to the resource. Keep identifiers and ownership in the existing task record when one is maintained.

## Identify and recover the environment

1. Inspect the project's running, stopped, and unhealthy resources, including ones an earlier session left behind. Verify the backend, project identity, configuration, ports, mounts, data, current source or image, isolation, and consumers as they apply. An unreachable backend does not establish that its resources are gone, and an earlier agent's resource is not out of bounds for recovery merely because another session created it.
2. Use the project's supported lifecycle tools. Restore backend connectivity first, then start stopped project services or restart the narrowest unhealthy resource. Routine, non-destructive recovery of a verified project resource is within scope when the task needs the environment. Obtain authority before you interrupt unrelated work, or restart a shared backend or the machine, when the impact is unresolved.
3. Set a bounded readiness wait, and verify the intended behavior after each recovery. Use at most two recovery cycles unless a project runbook sets a different finite limit. Use the failure evidence to choose a changed next action instead of repeating an unchanged failure. If recovery stays blocked, report the exact target, the actions taken, the failure, and the next step. Retries count against the same allowance even when a runner or candidate name changes.
4. Keep the established names, identity, configuration, mounts, and data. Create an additional environment only for a missing resource, a demonstrated isolation need, or evidence that recovery cannot meet the task. Apply changed source, image, or configuration through the narrowest supported update or recreation, and preserve or migrate required data first. A healthy but stale runtime cannot verify the current change.

## Share capacity and preserve isolation

- Set a finite concurrency budget for heavy work. Account for the user's own CPU and memory needs, test-runner workers, helpers, and overlapping builds or jobs from other sessions on the same machine. Run conservatively or serialize when capacity is unresolved, and raise concurrency only for an identified need and verified capacity. Obtain authority before you cancel or reconfigure another owner's work.
- Start browser tests with one worker when capacity is unknown or other heavy jobs overlap, unless the required scenario needs more. Reuse a compatible browser, page, or isolated context through the tool's supported attachment, and keep authentication boundaries, test isolation, and ownership intact; do not force an unsupported attachment or reuse another owner's mutable session. Prefer a tool that leaves the user's active application in focus when it can perform and verify the task.
- Reuse compatible images and build caches. Keep handles for reuse and teardown. When a task record exists, record the reason for any additional instance, including the verified isolation or replacement need and its ownership. An available CPU count or one failed start does not establish capacity or justify an additional stack.

## Release task-owned resources

Use failure-safe teardown on success and on failure. Stop task-owned temporary services, and release only the connections, pages, contexts, and other children your task borrowed from a shared runtime. Remove task-owned scratch files once nothing needs them for verification or handoff.

Preserve user-owned and shared services, persistent data, reusable images, and caches unless their exact removal is authorized. Use supported, ownership-scoped controls, and avoid broad process termination, pruning, or deletion. Recovering an existing environment does not make it task-created or disposable. If teardown is blocked, preserve the affected resource and report its exact identifier, owner, state, and next action.
