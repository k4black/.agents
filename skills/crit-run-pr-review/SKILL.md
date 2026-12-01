---
name: crit-run-pr-review
description: Help the user review a GitHub PR or stack in Crit. Show a story and draft findings, then create pending GitHub reviews for findings the user accepts.
argument-hint: "[PR number or URL | stack OWNER/REPO#NUMBER] [review focus]"
---

# Review a GitHub PR in Crit

Use short bullets. Use `ste100` Simplified Technical English for story and comments.

1. Read `crit-story` and `crit-cli`. Resolve the named PR, stack, or part of a stack. Use the current branch's PR when the target is clear. Verify the stack order from GitHub or linked branches. Count the first PRs from the stack base. Record each selected PR's URL and head commit.
2. Fetch each selected PR's conversation comments, review summaries, and inline review threads. Use paginated GitHub reads. Read this context before the review and give it to any requested reviewer.
3. Build one story for the selected changes with key changes and risks. For a contiguous set of PRs, use the first selected PR's base through the last selected PR's head. Use separate reviews for disjoint ranges. Import with `--no-open`. Add draft findings only when the user explicitly asks for a review. Follow **Optional reviewer** below.
4. Open the story and give the user the link. Ask the user to accept or reject findings in Crit. Attach with `crit --session <id> --no-open`. Keep this turn open until the command returns. If the shell yields a job ID, wait or poll that same job until **Finish Review**.
5. Read the same session's comments with `--json --all`. Skip resolved threads. Use the user's latest clear decision in this round. Select findings with replies such as `accept`, `accepted`, `valid`, or `to the review`. Resolve findings the user rejects with `not valid` or similar. Include new comments the user writes for the PR. Keep local notes and unclear decisions in Crit.
6. Recheck each selected anchor against its PR's current diff. Use a summary only for concerns with a clear owning PR. Keep uncertain anchors local.
7. Check the active `gh` account. Preserve its existing pending reviews. Append selected threads only on request. For a new review, use `gh api` with the current `commit_id` and selected `comments` or summary `body`. Omit `event`, confirm `PENDING`, and return the draft link. The user submits it in GitHub.

## Optional reviewer

Keep PR branches read-only. Use `ponytail review` for diff simplifications or `ponytail audit` for a requested repository audit. If the user names a CLI or model, read `agent-cli` and use the requested CLI and model in read-only mode. Pass the selected diff and PR discussion. Ask for each finding's PR, file, line, and text. Verify the findings and add them to the target Crit session. Reuse the session and its scope when the user asks to add findings to an existing story. Report unavailable reviewers or models.

[GitHub CLI `gh api`](https://cli.github.com/manual/gh_api) · [Stack lookup](https://docs.github.com/en/pull-requests/reference/stacked-pull-requests-apis-and-webhooks) · [Create a pending review](https://docs.github.com/en/rest/pulls/reviews#create-a-review-for-a-pull-request) · [Append a review thread](https://docs.github.com/en/graphql/reference/pulls#addpullrequestreviewthread)

[Conversation comments](https://docs.github.com/en/rest/issues/comments#list-issue-comments) · [Review summaries](https://docs.github.com/en/rest/pulls/reviews#list-reviews-for-a-pull-request) · [Review comments](https://docs.github.com/en/rest/pulls/comments#list-review-comments-on-a-pull-request)
