#!/usr/bin/env bash
# List open GitHub issues across repos or for a specific repo.
# Usage: ./check-issues.sh [repo] [state] [assignee]
#   repo:    "owner/repo" or omit for all accessible repos
#   state:   open, closed, all (default: open)
#   assignee: username or omit for any assignee

set -euo pipefail

REPO="${1:-}"
STATE="${2:-open}"
ASSIGNEE="${3:-}"

if [ -n "$REPO" ]; then
  gh issue list -R "$REPO" --state "$STATE" ${ASSIGNEE:+--assignee "$ASSIGNEE"} --limit 30 --json number,title,state,author,createdAt,comments,url --jq '.[] | "\(.number) | \(.title) | \(.state) | by \(.author.login) | \(.createdAt) | \(.comments) comments | \(.url)"'
else
  gh issue list --state "$STATE" ${ASSIGNEE:+--assignee "$ASSIGNEE"} --limit 50 --json number,title,state,author,createdAt,comments,url --jq '.[] | "\(.number) | \(.title) | \(.state) | by \(.author.login) | \(.createdAt) | \(.comments) comments | \(.url)"'
fi