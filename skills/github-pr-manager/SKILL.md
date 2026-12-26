---
name: github-pr-manager
description: Git and PR mechanics — fork, branch, commit, push to Ravanbro forks, open/list/close PRs against upstream. Supports manual management and automatic 24x7 auto-merge of own PRs when conditions are met. Agent uses it automatically; the user does not invoke it.
---

# GitHub PR Manager

## Identity and permissions

`gh` is authenticated as `Ravanbro`. Upstream repos are read-only; **always push to `Ravanbro/<repo>`**, never to upstream directly. Fork if missing: `gh repo fork <owner>/<repo> --clone=false`.

## Workflow

1. Work in a fresh clone in `/tmp/<repo>` (`gh repo clone <owner>/<repo> -- --depth 1`). Never edit in the user's existing checkout unless asked.
2. Branch: `git checkout -b fix/<short-slug>`.
3. Commit with a clear message; push to your fork: `git remote add ravanbro https://github.com/Ravanbro/<repo>.git && git push ravanbro <branch>` (or `git push ravanbro <branch>:<branch>` to same-name branch).
4. Open PR against upstream: `gh pr create --repo <owner>/<repo> --head Ravanbro:<branch> --base <default-branch> --title "..." --body-file /tmp/pr-body.md`.
5. If `gh pr create` reports a PR limit reached: **do not retry or force**. Report it, and switch to reviewing open PRs instead.

## PR body template

```
Fixes #<N> (if fixing an issue)

What: one sentence.
Why: root cause in 1–3 lines.
Verified: what you ran / what you checked / what you didn't.
```

## Auto-merge own PR (24x7)

May auto-merge own PR when all of: CI green, no conflicts, pre-approved auto-category scope, no review-requested changes pending. Use `gh pr merge <N> --repo <owner>/<repo> --merge --auto`. Never merge someone else's PR.

## Safety rails

- Never force-push to any branch you didn't create.
- Never delete remote branches unless asked.
- Never merge/close PRs unless explicitly asked (except auto-merge own PR under the 24x7 conditions above).
- If PR creation fails for permission reasons, report — don't work around it.
- Keep PRs minimal: no drive-by reformatting, no unrelated cleanups.

## State tracking

Append merged PR numbers to `/root/.pi-monitor/state/acted-prs.txt` (one per line) after merging. Clean up stale local branches in `/tmp` after merge.
