#!/usr/bin/env bash
# Post a review on a GitHub pull request.
# Usage: ./post-review.sh <pr-number> <event> [body] [repo]
#   event: APPROVE, REQUEST_CHANGES, or COMMENT

set -euo pipefail

PR_NUM="${1:?Usage: post-review.sh <pr-number> <event> [body] [repo]}"
EVENT="${2:?Event must be APPROVE, REQUEST_CHANGES, or COMMENT}"
BODY="${3:-}"
REPO_FLAG="${4:+-R $4}"

# Validate event
case "$EVENT" in
  APPROVE|REQUEST_CHANGES|COMMENT) ;;
  *) echo "Error: event must be APPROVE, REQUEST_CHANGES, or COMMENT" >&2; exit 1 ;;
esac

# Build the review command
if [ -n "$BODY" ]; then
  gh pr review "$PR_NUM" $REPO_FLAG --$EVENT --body "$BODY"
else
  gh pr review "$PR_NUM" $REPO_FLAG --$EVENT
fi

echo "Review posted: $EVENT on PR #$PR_NUM"