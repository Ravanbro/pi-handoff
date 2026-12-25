#!/usr/bin/env bash
# Open a pull request that fixes a GitHub issue.
# Usage: ./open-fix-pr.sh <issue-number> [base-branch] [pr-title] [pr-body]

set -euo pipefail

ISSUE_NUM="${1:?Usage: open-fix-pr.sh <issue-number> [base-branch] [pr-title] [pr-body]}"
BASE_BRANCH="${2:-main}"
PR_TITLE="${3:-Fix issue #$ISSUE_NUM}"
PR_BODY="${4:-Fixes #$ISSUE_NUM}"

CURRENT_BRANCH=$(git branch --show-current)

# Push the branch
git push -u origin "$CURRENT_BRANCH"

# Create the PR
PR_URL=$(gh pr create --base "$BASE_BRANCH" --head "$CURRENT_BRANCH" --title "$PR_TITLE" --body "$PR_BODY" --json url --jq '.url')

echo "Pull request opened: $PR_URL"
echo "Linked to issue #$ISSUE_NUM"

# Add a comment to the issue linking the PR
gh issue comment "$ISSUE_NUM" --body "🔧 Fix ready: $PR_URL" 2>/dev/null || true