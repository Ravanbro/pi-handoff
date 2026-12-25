#!/usr/bin/env bash
#
# feed-monitor-to-agent.sh
# Takes the latest monitoring report and prompts Pi to act on it using skills.
# This is what makes the agent "automatically" use skills based on findings.
#

set -euo pipefail

STATE_DIR="$HOME/.pi-monitor/state"
REPORT_DIR="$HOME/.pi-monitor/reports"

LATEST_REPORT=$(cat "$STATE_DIR/latest-report.txt" 2>/dev/null || echo "")
ITEM_COUNT=$(cat "$STATE_DIR/item-count.txt" 2>/dev/null || echo "0")

if [ -z "$LATEST_REPORT" ] || [ ! -f "$LATEST_REPORT" ]; then
  echo "No monitoring report found. Run github-monitor-daemon.sh first."
  exit 1
fi

echo "=== Found $ITEM_COUNT items from monitoring ==="
echo "Report: $LATEST_REPORT"
echo ""

# Build a prompt for Pi that tells it what to do based on findings
PROMPT=$(cat <<PROMPTEOF

You are running in automatic 24x7 GitHub monitoring mode. A monitoring scan just completed and found $ITEM_COUNT items needing attention.

Here are the findings from the latest scan:

$(cat "$REPORT_DIR/notifications-raw.txt" 2>/dev/null | head -20)
---
$(cat "$REPORT_DIR/open-issues-raw.txt" 2>/dev/null | head -20)
---
$(cat "$REPORT_DIR/open-prs-raw.txt" 2>/dev/null | head -20)
---
$(cat "$REPORT_DIR/pr-review-raw.txt" 2>/dev/null | head -10)
---
$(cat "$REPORT_DIR/all-open-prs-raw.txt" 2>/dev/null | head -30)
---
$(cat "$REPORT_DIR/direct-requests-raw.txt" 2>/dev/null | head -20)

Your job:
1. Use /skill:github-monitor to review notifications and open issues
2. Use /skill:github-issue-resolver to fix any issues that need code changes (create branch, implement, open PR)
3. Use /skill:github-pr-reviewer to review any PRs requesting your review AND all other open PRs
4. Use /skill:github-pr-manager to manage your open PRs (merge, close, or follow up — auto-merge when ready)
5. Use /skill:quality-assurance to verify any code changes before committing
6. Use /skill:code-production to write or review code as needed
7. Handle direct requests from others: Check the "direct-requests-raw.txt" findings for comments from other people on your PRs/issues. If someone asks you to do something (e.g. "stop reviewing my PR", "review this repo too", "close this issue"), act on it as long as it doesn't harm you or violate the no-delete-repos rule.

AUTHORIZATION: Full authority to act on GitHub — open PRs, merge PRs, close PRs/issues, create branches, push code, respond to review comments. ONLY restriction: do NOT delete any repository without explicit authorization.

Work through each item systematically. Use the appropriate skill for each task. Report back what you did for each item.

PROMPTEOF
)

echo "$PROMPT" > "$STATE_DIR/agent-prompt.txt"

# If Pi is available, send the prompt to it
if command -v pi &>/dev/null; then
  echo "Sending findings to Pi agent for automatic action..."
  pi --print "$PROMPT" 2>&1 | tee "$STATE_DIR/agent-response.txt"
else
  echo "Pi CLI not found. Prompt saved to: $STATE_DIR/agent-prompt.txt"
  echo "Run: pi --print \"\$(cat $STATE_DIR/agent-prompt.txt)\""
fi