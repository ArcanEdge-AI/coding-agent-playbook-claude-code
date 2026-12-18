---
name: local-ci-preflight
description: Set up or run project-specific local validation before pushing code, opening a PR, or dispatching or retrying GitHub Actions. Use for local CI templates, workflow changes, locally reproducible CI failures, and Claude Code project hooks for recurring tool mistakes. Preserve read-only requests and remote deployment or acceptance gates.
---

# Local CI Preflight

For an ordinary local change under unchanged CI, run the applicable project checks directly. Verify the actual behavior, and report failures and skipped gates. Preserve required checks, user tests, and remote acceptance. For an authorized new code boundary, follow the setup in the `repository-assessment` skill; the project's public check command must enforce the boundary.

For CI setup, workflow edits, failure diagnosis, or a push, pull request, or CI dispatch, follow the [full preflight](references/preflight.md), including its authority limits, templates, and remote handoff. For a Claude Code project hook, follow [Project hooks](references/project-hooks.md). Keep audits read-only. This skill grants no authority to call cloud services, start shared services, deploy, publish, dispatch or rerun remote CI, download tools, or execute downloaded code.
