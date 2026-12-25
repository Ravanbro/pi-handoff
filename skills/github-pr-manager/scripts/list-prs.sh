#!/usr/bin/env bash
# List pull requests by state.
# Usage: ./list-prs.sh [state]
#   state: open, closed, all, draft (default: open)

set -euo pipefail

STATE="${1:-open}"

gh pr list --state "$STATE" --limit 50 --json number,title,state,author,createdAt,url,draft --jq '.[] | "\(if .draft then "[DRAFT] " else "" end)#\(.number) | \(.title) | \(.state) | by \(.author.login) | \(.createdAt) | \(.url)"'