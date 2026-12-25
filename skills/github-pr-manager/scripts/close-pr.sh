#!/usr/bin/env bash
# Close a pull request.
# Usage: ./close-pr.sh <pr-number> [comment]

set -euo pipefail

PR_NUM="${1:?Usage: close-pr.sh <pr-number> [comment]}"
COMMENT="${2:-}"

if [ -n "$COMMENT" ]; then
  gh pr comment "$PR_NUM" --body "$COMMENT"
fi

gh pr close "$PR_NUM"

echo "PR #$PR_NUM closed."