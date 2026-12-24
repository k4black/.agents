# .agents

Shared skills, instructions, permissions, and tools for Claude Code, Codex, OpenCode, and Pi.

## Setup

The [Homelab MacBook playbook](https://github.com/k4black/homelab) installs the required tools.

Required commands: `claude`, `codex`, `opencode`, `pi`, `jq`, `dart`, `crit`.

Run from the repository root:

```bash
./scripts/install.sh
```

Run the installer again after you install a CLI or change the installer configuration.
New skills require no installation. Restart an existing agent session if it does not discover them.

## Configuration

All four agents share `GLOBAL-AGENTS.md` and `skills/`.

| Agent | Global instructions | Skill directories |
|---|---|---|
| Claude Code | `~/.claude/CLAUDE.md` | `~/.claude/skills` |
| Codex | `~/.codex/AGENTS.md` | `~/.codex/skills`, `~/.agents/skills` |
| OpenCode | `~/.config/opencode/AGENTS.md` | `~/.claude/skills`, `~/.agents/skills` |
| Pi | `~/.pi/agent/AGENTS.md` | `~/.agents/skills` |

`scripts/link-skills.sh` links the three skill directories to this repository.
On first setup, it imports local skills and backs up conflicting entries as `*.pre-agentic-tools.*.bak`.

The installer also configures:

- **Claude Code** — plugins, project `AGENTS.md` support, permissions, and empty commit and PR attribution.
- **Codex** — command approval rules and automatic approval review.
- **OpenCode and Pi** — guards against destructive commands.
- **Pi** — web search, MCP, subagents, user questions, YouTrack, and Slack messaging and search.
- **Crit** — review integrations for all four agents.
- **MCP** — Dart and Flutter for Claude Code and Codex, plus FreeCAD when available.

The installer disables automatic session recaps in both CLIs. It sets
`tui.auto_recap = false` in `~/.codex/config.toml` and `awaySummaryEnabled: false`
in `~/.claude/settings.json`. Codex `/recap` remains available on demand.

## Workflow

| Stage | Skill | Result |
|---|---|---|
| Start | `start` | Project context and an isolated worktree |
| Track | `context-doc` | A current note for work across sessions or a handoff |
| Implement | `ponytail` | The smallest complete change |
| Verify | `code-review`, `critique-loop` | Findings against requirements and code quality |
| Publish | `ship` | A checked branch and a PR |
| Review | `crit-review` | Private Crit story or pending GitHub PR review |
| Maintain | `babysit-pr` | Passing CI and resolved bot feedback |
| Clean up | `cleanup-git` | Removal of merged worktrees and branches |

### Worktrees

The installer links executable helpers from `bin/` into `~/.local/bin`.
Include that directory in `PATH`.

```bash
wt-new <title> [branch] [base] [--share-venv]
```

Create a sibling worktree or reuse the checkout for an existing branch:

```bash
cd "$(wt-new fix-timeouts)"
cd "$(wt-new fix-timeouts k4black/fix-timeouts origin/master)"
```

- Directory name: `<repo>-YYYYMMDD-<title>`.
- Default branch: `k4black/<title>`.
- Default base: the remote default branch, with local fallbacks.
- Standard output contains only the worktree path.

Keep a separate `.venv` for each worktree with editable installations.
Use `--share-venv` only when the environment has no editable installations.

### Project files

| Path | Purpose |
|---|---|
| `AGENTS.md` | Project rules, terminology, commands, and known pitfalls |
| `README.md` | Setup, commands, and project structure |
| `TODO.md`, `PROGRESS.md` | Outstanding and completed work |
| `.context/YYYYMMDD-*.md` | Current task state, design section, decisions, evidence, and next action |
| `docs/plan/<slug>/` | Local plans and decision tickets |
| `docs/<slug>.html` | HTML reports and prototypes |

Create context notes for work that must resume across sessions, needs a handoff, or when explicitly requested.
Skip new notes for small tasks completed in one session.
Keep `.context/` in the main checkout so notes survive worktree removal.
Update each note in place. Target 30 lines and compress it at 50.

## Skills

Keep `skills/<name>/SKILL.md` flat on disk because Claude Code only discovers immediate child folders.

### Workflow

| Skill | Purpose |
|---|---|
| `start` | Load project and ticket context. Create or reuse a worktree. |
| `context-doc` | Maintain state for work across sessions or a handoff in `.context/`. |
| `ship` | Check the branch, publish the PR, and offer a Crit story. |
| `babysit-pr` | Fix CI failures, rebase conflicts, and address bot feedback. |
| `monitor-jobs` | Monitor long jobs, CI, and bot reviews. |
| `cleanup-git` | Remove merged worktrees, branches, and unused scratch directories. |
| `wayfinder` | Split large projects into decisions and tasks across sessions. |

### Review and quality

| Skill | Purpose |
|---|---|
| `code-review` | Check changes against project standards and requirements. |
| `critique-loop` | Get an independent review from another model. Resume earlier reviews. |
| `crit-review` | Visual Crit story review for local changes or pending GitHub PR/stack reviews. |
| `ponytail` | Simplify code and tests. Review a diff or audit a repository. |
| `diagnosing-bugs` | Find the cause of failures and performance regressions. |
| `test-driven-dev` | Develop features and fixes through failing tests. |

### Engineering and documentation

| Skill | Purpose |
|---|---|
| `grill-me` | Challenge assumptions and settle open decisions. |
| `prototype` | Test a design question with a disposable prototype. |
| `research` | Investigate primary sources and write cited findings. |
| `html-artifact` | Build a self-contained HTML report, diagram, or prototype. |
| `ste100` | Write and audit technical prose in Simplified Technical English. |
| `improve-agents-md` | Create, audit, and simplify project instructions. |
| `improve-codebase-architecture` | Identify module boundaries that can simplify the codebase. |
| `github-project-setup` | Configure branch protection, merge rules, Dependabot, and PR title checks. |

### Personal and tools

| Skill | Purpose |
|---|---|
| `agent-cli` | Run another agent CLI with the correct model, permissions, and session settings. |
| `anki-connect` | Create, find, and update Anki flashcards. |
| `freecad-mcp` | Create, inspect, and export FreeCAD models. |
| `hex` | Run bounded, resumable agent loops with the `hex` CLI. |

`skills/hex` links to `../../hex/skills/hex`. Keep the `hex` repository beside this checkout.

Project-specific skills belong in the target repository's `.agents/skills/` directory.

## Integrations

### Crit

Run `crit check` to check the installation.

- Use `crit-review` (Local mode) for feedback the implementation agent will address.
- Use `crit-review` (PR mode) to review another author's PR and create pending GitHub reviews.
- Add agent findings only when requested.

The installer configures Codex first because the integrations share skill directories.
If `crit check` reports different shared skill versions, avoid `--force`.

For manual plan reviews, keep the Crit **Stop** hook disabled in Codex.
The installer sets `CRIT_PLAN_REVIEW=off` in Claude Code.

[Crit integrations](https://github.com/tomasz-tomczyk/crit/blob/main/integrations/README.md) · [Story mode](https://crit.md/modes/story)

### FreeCAD

The installer registers [freecad-mcp](https://github.com/neka-nat/freecad-mcp) when `/Applications/FreeCAD.app` and `uvx` exist.

Install the FreeCAD 1.1 addon once:

```bash
git clone --depth 1 --branch v0.1.27 https://github.com/neka-nat/freecad-mcp.git /tmp/freecad-mcp
cp -R /tmp/freecad-mcp/addon/FreeCADMCP ~/Library/Application\ Support/FreeCAD/v1-1/Mod/
```

Restart FreeCAD. Select **MCP Addon → Start RPC Server**.

Keep **Remote Connections** off. The server listens on `127.0.0.1:9875` without authentication.
Its `execute_code` tool runs Python with your user permissions.

## Permissions

| File | Purpose |
|---|---|
| `permissions/claude-allow.json` | Claude Code command allowlist |
| `permissions/codex.rules` | Codex command approval rules |
| `permissions/check_destructive.sh` | Claude Code guard for destructive commands |
| `plugins/check-destructive.js` | OpenCode guard for destructive commands |
| `extensions/check-destructive.ts` | Pi guard for destructive commands |

The shared rules preapprove common read-only commands.
Projects control test runner permissions. `gh api` requires separate approval because it can write data.

## Development

Add a skill under `skills/<name>/SKILL.md`.
Keep the description specific to the task that triggers the skill.
Put optional details in `references/` and executable helpers in `scripts/`.

Use `agents/openai.yaml` for Codex metadata and invocation policy.

Run the same checks as CI:

```bash
./scripts/validate-skills.sh
python3 -m unittest discover -s tests
```

[Agent Skills specification](https://agentskills.io/specification) · [Claude Code](https://code.claude.com/docs/en/skills) · [Codex](https://developers.openai.com/codex/skills/) · [OpenCode](https://opencode.ai/docs/skills/) · [Pi](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/skills.md)

## Credits

Adapted skills and references:

- Workflow and review — [gzaripov/agent-skills](https://github.com/gzaripov/agent-skills), [mattpocock/skills](https://github.com/mattpocock/skills), [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail).
- HTML — [effective-html](https://github.com/plannotator/effective-html), [agent-html-skills](https://github.com/f-labs-io/agent-html-skills), [agentic-engineering-patterns](https://github.com/memorysaver/agentic-engineering-patterns), [html-artifact-best-practices](https://github.com/ClawEnable/html-artifact-best-practices).
- Technical English — [cortex-ai-skills](https://github.com/alexander-danilenko/cortex-ai-skills), [asd-ste100-skill](https://github.com/DotDebian/asd-ste100-skill).

Upstream licenses are MIT, except `html-artifact-best-practices` (Apache-2.0).
[ASD-STE100](https://www.asd-ste100.org) is a trademark of ASD.
