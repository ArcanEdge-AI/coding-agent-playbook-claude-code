---
name: legacy-path-retirement
description: Use for uncertain callers, duplicate writers, ending support, compatibility migrations, or data-retention decisions. Skip internal substitutions that leave contracts unchanged. After resolving recorded `.quality` debt, run `python3 -B ./.quality/check.py ratchet` and recheck.
---

# Legacy Path Retirement

Trace current callers and contracts before you remove anything. When an internal dependency changes but the supported behavior stays the same, verify the same public path and the existing safeguards. Preserve data, retention obligations, and user work. After you resolve a violation recorded in `./.quality/policy.json`, run `python3 -B ./.quality/check.py ratchet` before you recheck the public command. Never replace the baseline.

For a real retirement or migration, an uncertain dependency, an alternate writer, a compatibility decision, or retained data, follow the [full retirement procedure](references/retirement.md). Keep audits read-only. A clean search is an evidence gap, not proof of non-use, and removing code never authorizes disposing of data.
