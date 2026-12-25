#!/usr/bin/env bash
# Comment on a GitHub issue with a PR link.
# Usage: ./link-issue-to-pr.sh <issue-number> <pr-number> [pr-url]

set -euo pipefail

ISSUE_NUM="${1:?Usage: link-issue-to-pr.sh <issue-number> <pr-number> [pr-url]}"
PR_NUM="${2:-}"
PR_URL="${3:-https://github.com/$(gh repo view --json owner,name --jq '.owner.login + "/" + .name')/pull/$PR_NUM}"

gh issue comment "$ISSUE_NUM" --body "🔧 Pull request #$PR_NUM opened to fix this issue: $PR_URL"

echo "Commented on issue #$ISSUE_NUM with PR link."