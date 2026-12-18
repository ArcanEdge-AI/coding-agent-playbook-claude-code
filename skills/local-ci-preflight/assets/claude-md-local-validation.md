<!-- Project CLAUDE.md snippet. The playbook's global instructions apply local-ci-preflight for CI work and before a push, pull request, or CI dispatch, and run the existing checks directly for ordinary local edits. Merge this snippet into a project that should run the full preflight for every meaningful change, or whose agents lack those instructions. -->

## Local validation before remote CI

For meaningful code or workflow changes and before an authorized push, PR, remote CI dispatch or retry, apply the available `local-ci-preflight` skill and the project's `LOCAL_VALIDATION.md` or existing equivalent. Where the skill is not installed, follow that project contract directly; the skill is portable Markdown guidance, not a required executor.

Run applicable cheap checks first, then the build and complete affected local E2E flows. Use required CI/native profiles when platform, graphics, SDK, browser, services or environment behavior differs. Preserve existing required checks and authentic remote acceptance. Reuse commands and runtime ownership rather than creating another stack or CI implementation.

Fix locally reproducible failures before using remote CI as the next debugging iteration. Record tested inputs, commands, results and gaps. A missing required tool/profile, skipped assertion or zero tests is not a pass. For a real blocker, state the prerequisite and use a remote exception only when the task authorizes it. Preserve read-only, deployment, access, spending and release boundaries.
