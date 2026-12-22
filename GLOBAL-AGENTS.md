# Global Agent Rules

## Project orientation docs

- Before exploring a repo, read `README.md`, `AGENTS.md`/`CLAUDE.md`, and `TODO.md`/`PROGRESS.md` when present.
- Update project docs in place as you work: new service/command in `README.md`, new domain term in `AGENTS.md` Terminology, completed or discovered work in `TODO.md`/`PROGRESS.md`.
- If a skill is outdated or misses context, tell Konstantin to update it.

## Language and conciseness

- Lead with the answer. Use plain English and one idea per sentence.
- Default to 3 bullets for chat and 5 bullets for reports. Include only results, evidence, risks, and required actions.
- State each fact once. Omit empty sections, filler, and routine narration.
- Preserve exact identifiers, paths, commands, flags, config keys, error lines, and material qualifications.
- Follow detailed ASD-STE100 rules from `ste100` for specs, design docs, and Crit stories.
- Use `Agent` and `Konstantin` when identity matters. Follow the user's requested format and depth.
- YouTrack: lead with the outcome or problem. Add decisive evidence and the next action. Default to 5 bullets and one compact table; link supporting details (include full results only when requested).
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
- Maintain task state in place with `context-doc`.
- Use `ponytail` for implementation and `diagnosing-bugs` for hard failures.
- Use `ship` when asked to publish or update a PR.
- Use `babysit-pr` for PR maintenance and `monitor-jobs` for long waits.
- Use `crit-review` for requested Crit story reviews (local fixes or pending GitHub PR reviews).

## Git

- Use Conventional Commits 1.0.0 (`<type>[scope]: <description>`, first line <= 72 chars). Short bullet body for complex changes; single line for simple ones.
- Never add AI attribution to commits or PRs (`Co-Authored-By`, "Generated with ...").
- Commit only when asked or when the active skill requires it.
- PR descriptions use Conventional Commit titles and only two bullet sections: **Why** and **What** (no Testing, Verified, or Checklist sections).
- Never post public GitHub PR/issue comments or publish PR reviews unless explicitly asked. Replies to automated `[bot]` review threads are allowed during PR babysitting. Never reply to or resolve human threads without explicit approval.

## Crit reviews

- Offer a **Crit story** via `crit-review` (Local mode) after a large task or PR is ready. Wait for approval.
- Use `crit-review` (GitHub PR mode) for requested reviews of others' PRs or stacks. Cover selected PRs, key risks, dependencies, and diagrams.
