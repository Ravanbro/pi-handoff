#!/usr/bin/env bash
# Create a fix branch for a GitHub issue.
# Usage: ./create-fix-branch.sh <issue-number> [base-branch]

set -euo pipefail

ISSUE_NUM="${1:?Usage: create-fix-branch.sh <issue-number> [base-branch]}"
BASE_BRANCH="${2:-main}"

# Fetch issue details to use in branch name
ISSUE_TITLE=$(gh issue view "$ISSUE_NUM" --json title --jq '.title' 2>/dev/null || echo "issue-$ISSUE_NUM")
SAFE_TITLE=$(echo "$ISSUE_TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//' | cut -c1-40)
BRANCH_NAME="fix/issue-${ISSUE_NUM}-${SAFE_TITLE}"

# Ensure base branch is up to date
git checkout "$BASE_BRANCH" 2>/dev/null || git checkout -b "$BASE_BRANCH"
git pull origin "$BASE_BRANCH" 2>/dev/null || true

# Create the fix branch
git checkout -b "$BRANCH_NAME"

echo "Created branch: $BRANCH_NAME"
echo "Issue #$ISSUE_NUM: $ISSUE_TITLE"
echo ""
echo "Now implement the fix, then run:"
echo "  gh pr create --title \"Fix #$ISSUE_NUM: $ISSUE_TITLE\" --body \"Fixes #$ISSUE_NUM\""