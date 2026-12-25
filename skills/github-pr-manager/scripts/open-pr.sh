#!/usr/bin/env bash
# Open a new pull request from the current branch.
# Usage: ./open-pr.sh <title> [body] [base-branch]

set -euo pipefail

TITLE="${1:?Usage: open-pr.sh <title> [body] [base-branch]}"
BODY="${2:-}"
BASE_BRANCH="${3:-main}"

CURRENT_BRANCH=$(git branch --show-current)

# Push the current branch
git push -u origin "$CURRENT_BRANCH"

# Build the PR creation command
if [ -n "$BODY" ]; then
  PR_URL=$(gh pr create --base "$BASE_BRANCH" --head "$CURRENT_BRANCH" --title "$TITLE" --body "$BODY" --json url --jq '.url')
else
  PR_URL=$(gh pr create --base "$BASE_BRANCH" --head "$CURRENT_BRANCH" --title "$TITLE" --json url --jq '.url')
fi

echo "Pull request opened: $PR_URL"
echo "From: $CURRENT_BRANCH -> $BASE_BRANCH"