#!/usr/bin/env bash
# Fetch a pull request's diff and metadata.
# Usage: ./fetch-pr-diff.sh <pr-number> [repo]

set -euo pipefail

PR_NUM="${1:?Usage: fetch-pr-diff.sh <pr-number> [repo]}"
REPO_FLAG="${2:+-R $2}"

echo "=== Pull Request #$PR_NUM ==="
gh pr view "$PR_NUM" $REPO_FLAG --json number,title,state,author,baseRefName,headRefName,createdAt,updatedAt,additions,deletions,changedFiles --jq '
  "Number: \(.number)\nTitle: \(.title)\nState: \(.state)\nAuthor: \(.author.login)\nBase: \(.baseRefName) <- Head: \(.headRefName)\nCreated: \(.createdAt)\nUpdated: \(.updatedAt)\nChanges: \(.additions) additions, \(.deletions) deletions, \(.changedFiles) files"
'

echo ""
echo "=== Files changed ==="
gh pr diff "$PR_NUM" $REPO_FLAG --name-only

echo ""
echo "=== Diff (first 200 lines) ==="
gh pr diff "$PR_NUM" $REPO_FLAG | head -200