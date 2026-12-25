#!/usr/bin/env bash
# List open pull requests with review status.
# Usage: ./check-prs.sh [repo]
#   repo: "owner/repo" or omit for all accessible repos

set -euo pipefail

REPO="${1:-}"

if [ -n "$REPO" ]; then
  gh pr list -R "$REPO" --state open --limit 30 --json number,title,state,author,createdAt,reviews,url --jq '.[] | "\(.number) | \(.title) | by \(.author.login) | \(.createdAt) | reviews: \(([.reviews[] | .state] | join(","))) | \(.url)"'
else
  gh pr list --state open --limit 50 --json number,title,state,author,createdAt,reviews,url --jq '.[] | "\(.number) | \(.title) | by \(.author.login) | \(.createdAt) | reviews: \(([.reviews[] | .state] | join(","))) | \(.url)"'
fi