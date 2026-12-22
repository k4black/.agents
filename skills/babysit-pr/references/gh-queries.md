# GitHub Queries and Reply Commands for `babysit-pr`

## Fetch unresolved review threads (with author type & pagination)

```bash
OWNER_REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
OWNER=${OWNER_REPO%/*}
REPO=${OWNER_REPO#*/}

gh api graphql -F owner="$OWNER" -F repo="$REPO" -F pr=<number> -f query='
query($owner:String!,$repo:String!,$pr:Int!,$threadCursor:String){
  repository(owner:$owner,name:$repo){
    pullRequest(number:$pr){
      reviewThreads(first:100, after:$threadCursor){
        pageInfo{hasNextPage endCursor}
        nodes{
          id isResolved isOutdated path line
          comments(first:50){
            pageInfo{hasNextPage endCursor}
            nodes{databaseId author{__typename login} body url}
          }
        }
      }
    }
  }
}'
```

Page `reviewThreads` with `threadCursor` while `hasNextPage` is true. If a thread's `comments.pageInfo.hasNextPage` is true, paginate comments before deciding whether any human replied.

## Reply to and resolve a bot-only review thread

Only auto-reply/resolve when the thread was opened by a `Bot` (or `[bot]` login) AND has **no human replies** (`__typename == "User"`). Push fixes before replying/resolving. `<comment_id>` is the `databaseId` of the first comment:

```bash
gh api "repos/$OWNER_REPO/pulls/<number>/comments/<comment_id>/replies" \
  -f body='- Fixed in <sha>: <concise action>'

gh api graphql -f id='<thread_id>' -f query='
mutation($id:ID!){
  resolveReviewThread(input:{threadId:$id}){thread{isResolved}}
}'
```

## Inspect CI checks (safe against exit code 8)

```bash
gh pr checks --required || true
gh pr checks --json name,link,state,workflow
gh run view <run-id> --log-failed
```
