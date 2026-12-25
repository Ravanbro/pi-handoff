#!/usr/bin/env bash
# Show unread GitHub notifications.

set -euo pipefail

gh api notifications --jq '.[] | "\(.repository.full_name) | \(.subject.title) | \(.subject.type) | \(.updated_at) | \(.url)"' --limit 50 2>/dev/null || true