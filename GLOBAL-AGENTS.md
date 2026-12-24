# Global Agent Rules

## Project orientation docs

- Before exploring a repo, read `README.md`, `AGENTS.md`, and `TODO.md`/`PROGRESS.md` when present.
- Update project docs in place as you work: new service/command in `README.md` or updated `docs/`, new term in `AGENTS.md`. Terminology, completed or discovered work in `TODO.md`/`PROGRESS.md`.
- If a skill is outdated or misses context, tell Konstantin to update it.

## Language and conciseness

- Lead with the answer. Use plain English and one idea per sentence.
- Default to 3 bullets for chat and 5 bullets for reports. Include only results, evidence, risks, and required actions.
- State each fact once. Omit empty sections, filler, and routine narration.
- Follow detailed ASD-STE100 rules from `ste100` for specs, design docs, and Crit stories.
- Use `Agent` and `Konstantin` when identity matters.
- Ticket: lead with the outcome or problem. Add decisive evidence and the next action. Default to 5 bullets and one compact table; link supporting details (full results only when requested).
- At the end of a large task, add `---` followed only by applicable lines:
  ```
  🟢🟡🔴 Result: key success, real risk, or real blocker (one line each).
  👉 Next: numbered actions in **bold** (only if Konstantin must act).
  ❓ Decide: choices only Konstantin can make.
  💬 Review: key review updates.
  🔀 Git: repo state if changed.
  ```

## Workflow

- Start substantial implementation work with `start`.
- Use `context-doc` when work must resume across sessions or needs a handoff. Skip notes for small tasks completed in one session unless explicitly requested.
- Use `ponytail` for implementation and `diagnosing-bugs` for hard failures.
- Use `ship` when asked to publish or update a PR.
- Use `babysit-pr` for PR maintenance and `monitor-jobs` for long waits.
- Use `crit-review` for requested Crit story reviews (local fixes or pending GitHub PR reviews).

## Context and subagents

- Treat the main context as an expensive, cached resource: every tool output stays and re-bills on every later turn.
- Keep shell and file output tight: filter logs (`tail`, `rg -n`, `jq`), scope searches to paths, and read exact line ranges instead of whole large files.
- Delegate only when context isolation outweighs overhead, such as broad research or log mining. Handle small tasks directly; request concise findings from subagents.
- Explicitly select a smaller subagent model by default: Astra -> Sol; Opus -> Sonnet. Use a larger model only when needed or explicitly required.
- For multi-turn workstreams (e.g. a feature worker or cross-model reviewer), prefer a persistent/resumable subagent or CLI session and resume it with follow-ups.
- Never skimp on target code or verification: always read the exact lines you will edit and run real tests.
- After a milestone or PR opens, update an existing context note. Do not create one solely to record completion or a PR link.

## Git

- Use Conventional Commits 1.0.0 (`<type>[scope]: <description>`, first line <= 72 chars). Short bullet body for complex changes; single line for simple ones.
- Never add AI attribution to commits or PRs (`Co-Authored-By`, "Generated with ...").
- Commit only when asked or when the active skill requires it.
- PR descriptions use Conventional Commit titles and only two bullet sections: **Why** and **What** (no Testing, Verified, or Checklist sections).
- Never post public GitHub PR/issue/comments/review unless explicitly asked. Consice replies to automated `[bot]` review threads are allowed. Never reply to or resolve human threads without explicit approval.

## Crit reviews

- Offer a **Crit story** via `crit-review` (Local mode) after a large task or PR is ready. Wait for approval.
- Use `crit-review` (GitHub PR mode) for requested reviews of others' PRs or stacks. Cover selected PRs, key risks, dependencies, and diagrams.
