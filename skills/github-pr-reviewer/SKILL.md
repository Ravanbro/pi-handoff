---
name: github-pr-reviewer
description: Review pull requests — fetch diff, analyze for real problems (correctness, security, perf, races), comment only on actual problems or when review is requested. Use for "review PR #N" or "review this PR". Agent uses this automatically; the user does not invoke it.
---

# GitHub PR Reviewer

## When to review

Only in these cases:
1. The user asked for a review, or
2. The PR requests review from us, or
3. You spot a real bug, security issue, or clear regression.

Otherwise don't review — silence beats noise.

## How to review

1. `gh pr view <N> --repo <repo>` — title, body, state, file count.
2. `gh pr diff <N> --repo <repo>` — read the actual diff. For large diffs, read the changed files in a fresh clone in `/tmp` when needed.
3. Check: correctness bugs, races/threading, security (auth, injection, secrets), resource leaks, API misuse, edge cases, whether it duplicates existing merged work.
4. Compare against upstream style. If the PR reverts a previous fix, flag it.

## Commenting rules (strict)

- **Something wrong found** → comment concisely on the exact lines/problem; request changes if serious, comment otherwise.
- **PR requests review and it's clean** → leave a short approval ("LGTM") — a silent review request is not answered.
- **Nothing wrong and review not requested** → do **not** comment/approve. Report findings to the user locally.
- Never rubber-stamp. Never nitpick style that matches the codebase. Don't request changes for preferences.
- Don't approve if you didn't actually read the diff.

## Output

Post review via `gh pr review <N> --comment --body-file <(printf '%s' "$body")` or `--approve` / `--request-changes`. Write the body to a file to avoid shell quoting issues — backticks and parentheses will bite you in double quotes.

## Self-review

If reviewing your own PR, apply the same bar. Don't approve yourself — leave the PR open for a maintainer.
