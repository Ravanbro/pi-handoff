#!/usr/bin/env bash
#
# feed-monitor-to-agent.sh
# Takes the latest monitoring report and queues findings for the agent to act on.
# Runs per 30-minute loop cycle. Feeds only NEW items since the last run (dedup via state/acted-*.txt).
# Findings accumulate in state/pending-findings.txt until the agent acts on them
# (the agent only runs when you message it; there is no background agent in OpenCode).
# OpenCode-native: writes a prompt file for the agent, no `/skill:` or `pi --print`.

set -euo pipefail

STATE_DIR="$HOME/.pi-monitor/state"
REPORT_DIR="$HOME/.pi-monitor/reports"
LOG_FILE="$REPORT_DIR/monitor-loop.log"
PENDING_FILE="$STATE_DIR/pending-findings.txt"

mkdir -p "$STATE_DIR" "$REPORT_DIR"

LATEST_REPORT=$(cat "$STATE_DIR/latest-report.txt" 2>/dev/null || echo "")
ITEM_COUNT=$(cat "$STATE_DIR/item-count.txt" 2>/dev/null || echo "0")
CYCLE=$(date -u +%Y-%m-%dT%H:%M:%SZ)

if [ -z "$LATEST_REPORT" ] || [ ! -f "$LATEST_REPORT" ]; then
  echo "[$CYCLE] No monitoring report found. Run github-monitor-daemon.sh first." | tee -a "$LOG_FILE"
  exit 1
fi

echo "[$CYCLE] Found $ITEM_COUNT items from monitoring" | tee -a "$LOG_FILE"
echo "[$CYCLE] Report: $LATEST_REPORT" | tee -a "$LOG_FILE"

# Load already-acted IDs for dedup
ACTED_ISSUES=""
ACTED_PRS=""
[ -f "$STATE_DIR/acted-issues.txt" ] && ACTED_ISSUES=$(cat "$STATE_DIR/acted-issues.txt")
[ -f "$STATE_DIR/acted-prs.txt" ] && ACTED_PRS=$(cat "$STATE_DIR/acted-prs.txt")

is_acted() {
  local id="$1" list="$2"
  echo "$list" | grep -qx "$id" && return 0 || return 1
}

# Build the pending-findings entry for this cycle
{
  echo "=== Cycle $CYCLE ($ITEM_COUNT items) ==="
  echo "--- notifications ---"
  cat "$REPORT_DIR/notifications-raw.txt" 2>/dev/null | head -20
  echo "--- open issues ---"
  cat "$REPORT_DIR/open-issues-raw.txt" 2>/dev/null | head -20
  echo "--- open PRs ---"
  cat "$REPORT_DIR/open-prs-raw.txt" 2>/dev/null | head -20
  echo "--- PRs requesting review ---"
  cat "$REPORT_DIR/pr-review-raw.txt" 2>/dev/null | head -10
  echo "--- all open PRs ---"
  cat "$REPORT_DIR/all-open-prs-raw.txt" 2>/dev/null | head -30
  echo "--- direct requests ---"
  cat "$REPORT_DIR/direct-requests-raw.txt" 2>/dev/null | head -20
  echo "=== end cycle $CYCLE ==="
  echo ""
} >> "$PENDING_FILE"

echo "[$CYCLE] Findings appended to $PENDING_FILE" | tee -a "$LOG_FILE"

# Build a prompt for the agent that tells it what to do based on findings
PROMPT=$(cat <<PROMPTEOF

You are running in automatic 24x7 GitHub monitoring mode. A monitoring scan just completed (cycle $CYCLE) and found $ITEM_COUNT items. All pending findings are queued in $PENDING_FILE.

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
1. Use github-monitor to review notifications and open issues
2. Use github-issue-resolver to fix any issues that need code changes (create branch, implement, open PR) — only auto-eligible items (small bugs, docs, typos, test fixes with clear root cause and passing checks)
3. Use github-pr-reviewer to review any PRs requesting your review AND all other open PRs — auto-approve clean ones
4. Use github-pr-manager to manage your open PRs — auto-merge own PR when CI green + no conflicts + pre-approved scope; never merge others' PRs
5. Use quality-assurance to verify any code changes before committing
6. Use code-production to write or review code as needed
7. Handle direct requests from others: check direct-requests-raw.txt for comments from other people on your PRs/issues. Act on reasonable requests; never delete repos.

Restrictions:
- Do NOT auto-merge someone else's PR.
- Do NOT close issues without a linked fix.
- Do NOT comment on things you didn't do (no +1s, no "looking into it").
- Do NOT widen repo scope without user approval.
- Skip any issue/PR already listed in state/acted-issues.txt or state/acted-prs.txt.
- Comment on an issue ONLY when submitting a fix (link the PR, one line).
- After handling an item, append its number to state/acted-issues.txt or state/acted-prs.txt so it isn't re-processed.

Work through each item systematically. Use the appropriate skill for each task. Report back what you did for each item.

PROMPTEOF
)

echo "$PROMPT" > "$STATE_DIR/agent-prompt.txt"
echo "[$CYCLE] Prompt saved to: $STATE_DIR/agent-prompt.txt" | tee -a "$LOG_FILE"

echo "[$CYCLE] Feed complete. Agent will act on the prompt when next invoked." | tee -a "$LOG_FILE"
