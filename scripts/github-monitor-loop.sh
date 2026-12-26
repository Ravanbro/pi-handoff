#!/usr/bin/env bash
#
# github-monitor-loop.sh
# Continuous GitHub monitoring loop. Runs the monitor daemon every 30 minutes
# and feeds findings to the Pi agent. Run via nohup for 24x7 operation:
#   nohup bash /root/.pi-monitor/scripts/github-monitor-loop.sh &
# (cron is not available in this environment; use nohup instead.)
#

set -euo pipefail

INTERVAL_SECONDS="${MONITOR_INTERVAL:-1800}"  # default 30 minutes
STATE_DIR="$HOME/.pi-monitor/state"
REPORT_DIR="$HOME/.pi-monitor/reports"
LOG_FILE="$REPORT_DIR/monitor-loop.log"
HEARTBEAT="$STATE_DIR/heartbeat.txt"
MAX_REPORTS=50  # rotate old summary/report files to prevent disk fill

mkdir -p "$STATE_DIR" "$REPORT_DIR" "$(dirname "$LOG_FILE")"

echo "=== GitHub Monitor Loop Started ==="
echo "Interval: ${INTERVAL_SECONDS}s ($((${INTERVAL_SECONDS} / 60)) minutes)"
echo "Log: $LOG_FILE"
echo "Heartbeat: $HEARTBEAT"
echo "Ctrl+C to stop"
echo ""

# Rotate old reports (keep newest MAX_REPORTS summary files)
rotate_reports() {
  ls -t "$REPORT_DIR"/summary-*.txt 2>/dev/null | tail -n +$((MAX_REPORTS + 1)) | xargs -r rm -f --
  ls -t "$REPORT_DIR"/monitor-*.json 2>/dev/null | tail -n +$((MAX_REPORTS + 1)) | xargs -r rm -f --
}

while true; do
  TIMESTAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  echo "[$TIMESTAMP] Running GitHub monitor scan..." | tee -a "$LOG_FILE"
  date -u +%Y-%m-%dT%H:%M:%SZ > "$HEARTBEAT"

  # Run monitor daemon
  if bash "$HOME/.pi-monitor/scripts/github-monitor-daemon.sh" >> "$LOG_FILE" 2>&1; then
    ITEM_COUNT=$(cat "$STATE_DIR/item-count.txt" 2>/dev/null || echo "0")
    echo "[$TIMESTAMP] Found $ITEM_COUNT items" | tee -a "$LOG_FILE"

    if [ "$ITEM_COUNT" -gt 0 ]; then
      # Feed to agent (appends to pending queue)
      bash "$HOME/.pi-monitor/scripts/feed-monitor-to-agent.sh" >> "$LOG_FILE" 2>&1 || true
      echo "[$TIMESTAMP] Findings fed to agent" | tee -a "$LOG_FILE"
    fi
  else
    echo "[$TIMESTAMP] Monitor script failed" | tee -a "$LOG_FILE"
  fi

  rotate_reports

  echo "[$TIMESTAMP] Sleeping ${INTERVAL_SECONDS}s..." | tee -a "$LOG_FILE"
  sleep "$INTERVAL_SECONDS"
done