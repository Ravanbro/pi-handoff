#!/usr/bin/env bash
# Merge a pull request.
# Usage: ./merge-pr.sh <pr-number> [method]
#   method: merge, squash, rebase (default: merge)

set -euo pipefail

PR_NUM="${1:?Usage: merge-pr.sh <pr-number> [method]}"
METHOD="${2:-merge}"

case "$METHOD" in
  merge|squash|rebase) ;;
  *) echo "Error: method must be merge, squash, or rebase" >&2; exit 1 ;;
esac

gh pr merge "$PR_NUM" --$METHOD --delete-branch

echo "PR #$PR_NUM merged using $method method."