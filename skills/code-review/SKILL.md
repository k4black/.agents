---
name: code-review
description: Review a branch, PR, commit range, or uncommitted changes against requirements and repository standards.
license: MIT
---

Two-axis review of the diff between `HEAD` and a fixed point the user supplies:

- **Standards** — does the code conform to this repo's documented coding standards?
- **Spec** — does the code faithfully implement the originating design doc / issue?

Both axes run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings.

## Process

### 1. Pin the fixed point

Whatever the user said is the fixed point — a commit SHA, branch name, tag, `main`, `HEAD~5`, etc. If they didn't specify one, ask for it.

Capture the diff command once:
- Committed range: `git diff <fixed-point>...HEAD` plus `git log <fixed-point>..HEAD --oneline`.
- Uncommitted / WIP changes: `git diff HEAD` plus untracked files from `git status --short`.

Confirm the fixed point resolves (`git rev-parse <fixed-point>`) and the diff is non-empty before spawning sub-agents.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. A matching `.context/YYYYMMDD-*.md` note under the main checkout (including its `## Design` and `## Decisions and evidence` sections).
2. Issue references in the commit messages (`#123`, `Closes #45`, etc.) — fetch via `gh`.
3. A path the user passed as an argument.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

### 3. Identify the standards sources

Collect repo docs that specify coding standards (`AGENTS.md`/`CLAUDE.md`, `CODING_STANDARDS.md`, `CONTRIBUTING.md`).

The Standards axis also uses the Fowler code smell baseline in `references/smell-baseline.md`. Pass its path to the Standards sub-agent so it reads it directly (documented repo standards always override the baseline; smells are judgement calls).

### 4. Spawn both sub-agents in parallel

**Standards sub-agent prompt** — include:

- The full diff command and commit list.
- The list of standards-source files you found in step 3, plus the path to `references/smell-baseline.md` to read directly.
- The brief: "Report — per file/hunk where relevant — (a) every place the diff violates a documented standard: cite the standard (file + the rule); (b) any baseline smell you spot: name it and quote the hunk; and (c) code that could be simpler or shorter — duplication to dedup, a stdlib/one-line replacement — name the shorter form. Distinguish hard violations from judgement calls — documented-standard breaches can be hard, but baseline smells and simplifications are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces. Under 400 words."

**Spec sub-agent prompt** — include:

- The diff command and commit list.
- The path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

If the spec is missing, skip the Spec sub-agent and note this in the final report.

### 5. Aggregate

Present the two reports under `## Standards` and `## Spec` headings, deduplicating any overlapping findings. End with a one-line summary: total findings per axis and the worst issue within each axis.
