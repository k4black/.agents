---
name: monitor-jobs
description: >-
  Monitor long-running training, eval, cluster, Ray, ZenML, Harbor, or CI jobs without overflowing
  context. Use when the user asks to wait for a job, set a timer, monitor training arms, or check
  job status periodically.
license: MIT
---

# Monitor Long-Running Jobs

Watch multi-hour jobs and PR CI cleanly without spamming tool calls or filling the context window.

## Polling intervals

- **Multi-hour jobs** (RL training, cluster evals, Harbor/ZenML/Ray runs): **1 hour** (`3600s`).
- **PR CI checks & bot reviews:** **15 minutes** (`900s`).
- **Short smoke tests** (<10 min total): **3 to 5 minutes** once.
- **Never poll every 1 minute.**

## Wait pattern

Check immediately first. Then wait using the harness's timer, background process, or a supported blocking sleep command (matching the tool timeout — at least 15 minutes per wake for long jobs). Report changes and failures only.

```bash
# Multi-hour job (1h wait -> compact check)
sleep 3600 && <status-command>

# PR CI / bot review (run checks and view independently: pending checks exit 8)
sleep 900; gh pr checks || true; gh pr view --json mergeable,mergeStateStatus
```

## Output hygiene

- Filter raw logs before printing (`tail -n 30`, `grep -E 'step|loss|reward|error|ERROR|FAIL'`, or `jq`).
- Report in a compact table or 3-5 lines: **Run/Arm**, **Step/Progress**, **Key Metrics**, **Errors**, **Next check**.
- On failure: stop waiting immediately, capture the first real error, and report or fix per user instructions.
