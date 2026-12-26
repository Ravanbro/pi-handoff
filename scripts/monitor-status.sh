#!/usr/bin/env bash
#
# monitor-status.sh
# Health check for the 24x7 GitHub monitoring loop.
# Shows: whether the loop is running, last heartbeat, last run, item counts,
# pending findings, and acted items.

set -euo pipefail

STATE_DIR="$HOME/.pi-monitor/state"
REPORT_DIR="$HOME/.pi-monitor/reports"

echo "=== GitHub Monitor Status ==="
echo ""

# Is the loop running?
if pgrep -f "github-monitor-loop.sh" >/dev/null 2>&1; then
  echo "Loop: RUNNING (pid $(pgrep -f 'github-monitor-loop.sh' | head -1))"
else
  echo "Loop: NOT RUNNING  (start with: nohup bash /root/.pi-monitor/scripts/github-monitor-loop.sh &)"
fi
echo ""

# Heartbeat
if [ -f "$STATE_DIR/heartbeat.txt" ]; then
  echo "Last heartbeat: $(cat "$STATE_DIR/heartbeat.txt")"
else
  echo "Last heartbeat: never"
fi
echo ""

# Last run / item count
if [ -f "$STATE_DIR/last-run.txt" ]; then
  echo "Last monitor run: $(cat "$STATE_DIR/last-run.txt")"
fi
if [ -f "$STATE_DIR/item-count.txt" ]; then
  echo "Last item count: $(cat "$STATE_DIR/item-count.txt")"
fi
echo ""

# Latest report
if [ -f "$STATE_DIR/latest-report.txt" ]; then
  echo "Latest report: $(cat "$STATE_DIR/latest-report.txt")"
fi
echo ""

# Pending findings
if [ -f "$STATE_DIR/pending-findings.txt" ]; then
  PENDING_CYCLES=$(grep -c '^=== Cycle' "$STATE_DIR/pending-findings.txt" 2>/dev/null || echo 0)
  echo "Pending finding cycles: $PENDING_CYCLES"
else
  echo "Pending finding cycles: 0"
fi
echo ""

# Acted items
AISSUES=0; APRS=0
[ -f "$STATE_DIR/acted-issues.txt" ] && AISSUES=$(wc -l < "$STATE_DIR/acted-issues.txt")
[ -f "$STATE_DIR/acted-prs.txt" ] && APRS=$(wc -l < "$STATE_DIR/acted-prs.txt")
echo "Acted issues: $AISSUES"
echo "Acted PRs:    $APRS"
echo ""

# Latest summary
LATEST_SUMMARY=$(ls -t "$REPORT_DIR"/summary-*.txt 2>/dev/null | head -1)
if [ -n "$LATEST_SUMMARY" ]; then
  echo "Latest summary ($LATEST_SUMMARY):"
  cat "$LATEST_SUMMARY"
fi
