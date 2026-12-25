#!/usr/bin/env bash
# Show recent activity across watched repositories.

set -euo pipefail

echo "=== Recent pull requests ==="
gh pr list --state open --limit 10 --json number,title,author,createdAt --jq '.[] | "PR #\(.number): \(.title) by \(.author.login) | \(.createdAt)"'

echo ""
echo "=== Recent open issues ==="
gh issue list --state open --limit 10 --json number,title,author,createdAt --jq '.[] | "Issue #\(.number): \(.title) by \(.author.login) | \(.createdAt)"'

echo ""
echo "=== Your recent PR activity ==="
gh pr list --author "@me" --state all --limit 10 --json number,title,state,updatedAt --jq '.[] | "PR #\(.number): \(.title) | \(.state) | updated \(.updatedAt)"'