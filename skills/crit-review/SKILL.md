---
name: crit-review
description: >-
  Open a Crit story review for either your own work (Local mode: private feedback for the agent
  to fix) or another author's GitHub PR/stack (PR mode: creates pending GitHub reviews for
  accepted findings).
argument-hint: "[local | pr] [PR number/URL | stack OWNER/REPO#NUM | base..head] [review focus]"
---

# Crit Review (Local & GitHub PR)

Read `crit-story` and `crit-cli` for exact story and CLI syntax. Use short bullets and `ste100` Simplified Technical English for story sections and comments.

## Visual story rule

For every story section where architecture, data flow, state transitions, or PR dependencies help the reader grasp the change, include a concise **Mermaid or ASCII diagram** alongside the short description. Keep each diagram scannable (one idea, <=12 nodes).

## Shared setup

1. **Resolve scope:** Use the current diff, branch, named PR, range, or stack (verify stack order from base to head; use first selected PR's base through last selected PR's head for contiguous ranges; separate reviews for disjoint ranges).
2. **Offer a Crit story by name** and treat acceptance as the explicit story request for `crit-story` (use a plain diff only when requested).
3. **Optional reviewer (only when requested):**
   - Use `ponytail review` for diff simplifications (`ponytail audit` for whole repo).
   - If a CLI/model is named, read `agent-cli` and run read-only; verify returned `file:line` findings and add them to the Crit session. Reuse the existing session when adding findings to an open story.
4. **Wait for Finish Review:** Give the user the review link, attach with `crit --session <id> --no-open`, and keep the turn open until **Finish Review** returns.

## Mode A: Local review (agent fixes feedback)

Use for your own diff, branch, open PR, or stack:
1. Build and open the Crit story with key changes, risks, and diagrams. Add agent findings only when explicitly asked.
2. After **Finish Review**, address open threads in the original checkout/branch.
3. Reply with short bullets stating what changed or was checked, adding `--resolve` when completed or no action is needed. Leave threads open when work or user input remains.

## Mode B: GitHub PR review (pending review for another author)

Use when reviewing another author's PR or stack (keep PR branches read-only):
1. Fetch paginated PR conversation comments, review summaries, and inline threads first; pass this context to any optional reviewer.
2. Import the story with `--no-open`, add draft findings if requested, and open for the user to accept or reject findings in Crit.
3. After **Finish Review**, read comments with `--json --all` (skip resolved). Select threads with clear accept replies (`accept`, `accepted`, `valid`, `to the review`) and user-authored PR comments; resolve rejected findings (`not valid`); keep unclear notes local.
4. Recheck each selected anchor against its PR's current diff (keep uncertain anchors local).
5. Check the active `gh` account and preserve existing pending reviews. Create a **PENDING** review via `gh api` using the current `commit_id` and selected `comments`/summary `body` (omit `event` — never submit). Return the draft link so the user submits in GitHub.
