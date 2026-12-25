#!/usr/bin/env bash
#
# github-monitor-loop.sh
# Continuous GitHub monitoring loop. Runs the monitor daemon every 30 minutes
# and feeds findings to the Pi agent. Run this in a background terminal or
# via nohup for 24x7 operation.
#

set -euo pipefail

INTERVAL_SECONDS="${MONITOR_INTERVAL:-1800}"  # default 30 minutes
STATE_DIR="$HOME/.pi-monitor/state"
LOG_FILE="$HOME/.pi-monitor/reports/monitor-loop.log"

mkdir -p "$STATE_DIR" "$(dirname "$LOG_FILE")"

echo "=== GitHub Monitor Loop Started ==="
echo "Interval: ${INTERVAL_SECONDS}s ($((${INTERVAL_SECONDS} / 60)) minutes)"
echo "Log: $LOG_FILE"
echo "Ctrl+C to stop"
echo ""

while true; do
  TIMESTAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  echo "[$TIMESTAMP] Running GitHub monitor scan..." | tee -a "$LOG_FILE"

  # Run monitor daemon
  if bash "$HOME/.pi-monitor/scripts/github-monitor-daemon.sh" >> "$LOG_FILE" 2>&1; then
    ITEM_COUNT=$(cat "$STATE_DIR/item-count.txt" 2>/dev/null || echo "0")
    echo "[$TIMESTAMP] Found $ITEM_COUNT items" | tee -a "$LOG_FILE"

    if [ "$ITEM_COUNT" -gt 0 ]; then
      # Feed to agent
      bash "$HOME/.pi-monitor/scripts/feed-monitor-to-agent.sh" >> "$LOG_FILE" 2>&1 || true
      echo "[$TIMESTAMP] Findings fed to agent" | tee -a "$LOG_FILE"
    fi
  else
    echo "[$TIMESTAMP] Monitor script failed" | tee -a "$LOG_FILE"
  fi

  echo "[$TIMESTAMP] Sleeping ${INTERVAL_SECONDS}s..." | tee -a "$LOG_FILE"
  sleep "$INTERVAL_SECONDS"
done