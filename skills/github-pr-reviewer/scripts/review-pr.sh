#!/usr/bin/env bash
# Analyze a PR and generate review comments.
# Usage: ./review-pr.sh <pr-number> [repo]

set -euo pipefail

PR_NUM="${1:?Usage: review-pr.sh <pr-number> [repo]}"
REPO_FLAG="${2:+-R $2}"

echo "=== PR #$PR_NUM Summary ==="
gh pr view "$PR_NUM" $REPO_FLAG --json number,title,author,baseRefName,headRefName,additions,deletions,changedFiles --jq '
  "PR #\(.number): \(.title)\nAuthor: \(.author.login)\n\(.baseRefName) <- \(.headRefName)\n\(.additions) additions, \(.deletions) deletions across \(.changedFiles) files"
'

echo ""
echo "=== Changed files ==="
gh pr diff "$PR_NUM" $REPO_FLAG --name-only

echo ""
echo "=== Review checklist ==="
echo "- [ ] Does the code follow project conventions?"
echo "- [ ] Are there tests for the changes?"
echo "- [ ] Is the documentation updated?"
echo "- [ ] Are there any breaking changes?"
echo "- [ ] Is the PR description clear?"