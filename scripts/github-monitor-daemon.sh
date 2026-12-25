#!/usr/bin/env bash
#
# github-monitor-daemon.sh
# Automated GitHub account monitoring for 24x7 operation.
# Scopes to specific repos:
#   aayush2622/Dartotsu
#   komikku-app/komikku
#   every repo under MorpheApp, Doze-off, recloudstream
#
# Also monitors comments on PRs/issues for direct requests
# (e.g. "stop reviewing my PR", "review this repo too").
#

set -euo pipefail

STATE_DIR="$HOME/.pi-monitor/state"
REPORT_DIR="$HOME/.pi-monitor/reports"
TIMESTAMP=$(date -u +%Y%m%dT%H%M%SZ)
REPORT_FILE="$REPORT_DIR/monitor-$TIMESTAMP.json"
LAST_RUN_FILE="$STATE_DIR/last-run.txt"

# Repo scope — keep a few main repos from each owner
REPO_OWNERS=()

# Specific repos (key ones per owner)
SPECIFIC_REPOS=(
  "aayush2622/Dartotsu"
  "komikku-app/komikku"
  "MorpheApp/morphe-patches"
  "MorpheApp/morphe-desktop"
  "MorpheApp/MicroG-RE"
  "MorpheApp/morphe-manager"
  "MorpheApp/morphe-patcher"
  "MorpheApp/morphe-patches-library"
  "MorpheApp/morphe-documentation"
  "recloudstream/cloudstream"
  "anilbeesetti/nextplayer"
)

mkdir -p "$STATE_DIR" "$REPORT_DIR"

# Initialize last-run if missing
if [ ! -f "$LAST_RUN_FILE" ]; then
  date -u -d "1 hour ago" +%Y-%m-%dT%H:%M:%SZ > "$LAST_RUN_FILE"
fi

LAST_RUN=$(cat "$LAST_RUN_FILE")

echo "=== GitHub Monitor Daemon ==="
echo "Time: $TIMESTAMP"
echo "Last run: $LAST_RUN"
echo ""

# --- Collect all repos to scan ---
REPO_LIST=""

# Add specific repos
for r in "${SPECIFIC_REPOS[@]}"; do
  REPO_LIST="$REPO_LIST
$r"
done

# Add all repos under each owner
REPO_FILE=$(mktemp)
for owner in "${REPO_OWNERS[@]}"; do
  gh repo list "$owner" --limit 100 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null >> "$REPO_FILE" || true
done

# Combine and deduplicate
{
  echo "$REPO_LIST"
  cat "$REPO_FILE"
} | sort -u | grep -v '^$' > "$REPO_FILE.dedup"

REPO_LIST=$(cat "$REPO_FILE.dedup")
rm -f "$REPO_FILE" "$REPO_FILE.dedup"

REPO_COUNT=$(echo "$REPO_LIST" | grep -c . || echo 0)
echo "Repos to scan: $REPO_COUNT"

# Build repo qualifier string for gh search
REPO_QUALIFIER=""
for repo in $REPO_LIST; do
  REPO_QUALIFIER="$REPO_QUALIFIER repo:$repo"
done

echo ""

# --- 1. Notifications (filtered to scope) ---
echo "--- Checking notifications (scope-filtered) ---"
gh api notifications --jq '.[] | {
  repo: .repository.full_name,
  title: .subject.title,
  type: .subject.type,
  updated_at: .updated_at,
  url: .url
}' 2>/dev/null | while IFS= read -r line; do
  repo=$(echo "$line" | grep -o '"repo":"[^"]*"' | head -1 | sed 's/"repo":"//;s/"//')
  for scoped in $REPO_LIST; do
    if [ "$repo" = "$scoped" ]; then
      echo "$line"
      break
    fi
  done
done > "$REPORT_DIR/notifications-raw.txt" || true

NOTIF_COUNT=$(wc -l < "$REPORT_DIR/notifications-raw.txt" 2>/dev/null || echo 0)
echo "Notifications: $NOTIF_COUNT"

# --- 2. Open issues across scoped repos ---
echo "--- Checking open issues ---"
> "$REPORT_DIR/open-issues-raw.txt"
gh search issues --state open $REPO_QUALIFIER --limit 1000 --json number,title,repository,createdAt,url,author \
  --jq '.[] | {
    repo: .repository.name,
    number: .number,
    title: .title,
    author: .author.login,
    created_at: .createdAt,
    url: .url
  }' 2>/dev/null >> "$REPORT_DIR/open-issues-raw.txt" || true

ISSUE_COUNT=$(wc -l < "$REPORT_DIR/open-issues-raw.txt" 2>/dev/null || echo 0)
echo "Open issues: $ISSUE_COUNT"

# --- 3. Open PRs across scoped repos ---
echo "--- Checking open PRs ---"
> "$REPORT_DIR/open-prs-raw.txt"
gh search prs --state open $REPO_QUALIFIER --limit 1000 --json number,title,repository,createdAt,url,author \
  --jq '.[] | {
    repo: .repository.name,
    number: .number,
    title: .title,
    author: .author.login,
    created_at: .createdAt,
    url: .url
  }' 2>/dev/null >> "$REPORT_DIR/open-prs-raw.txt" || true

PR_COUNT=$(wc -l < "$REPORT_DIR/open-prs-raw.txt" 2>/dev/null || echo 0)
echo "Open PRs: $PR_COUNT"

# --- 4. PRs requesting your review ---
echo "--- Checking PRs requesting review ---"
> "$REPORT_DIR/pr-review-raw.txt"
gh search prs --state open --review-requested Ravanbro $REPO_QUALIFIER --limit 50 --json number,title,repository,createdAt,url \
  --jq '.[] | {
    repo: .repository.name,
    number: .number,
    title: .title,
    created_at: .createdAt,
    url: .url,
    review_type: "requested"
  }' 2>/dev/null >> "$REPORT_DIR/pr-review-raw.txt" || true

REVIEW_COUNT=$(wc -l < "$REPORT_DIR/pr-review-raw.txt" 2>/dev/null || echo 0)
echo "PRs requesting review: $REVIEW_COUNT"

# --- 5. ALL open PRs for review ---
echo "--- Checking ALL open PRs for review ---"
> "$REPORT_DIR/all-open-prs-raw.txt"
gh search prs --state open $REPO_QUALIFIER --limit 1000 --json number,title,repository,createdAt,url,author \
  --jq '.[] | {
    repo: .repository.name,
    number: .number,
    title: .title,
    author: .author.login,
    created_at: .createdAt,
    url: .url,
    review_type: "all_open"
  }' 2>/dev/null >> "$REPORT_DIR/all-open-prs-raw.txt" || true

ALL_PR_COUNT=$(wc -l < "$REPORT_DIR/all-open-prs-raw.txt" 2>/dev/null || echo 0)
echo "All open PRs: $ALL_PR_COUNT"

# --- 6. Comments on your PRs and issues (direct requests from others) ---
echo "--- Checking comments for direct requests ---"
> "$REPORT_DIR/direct-requests-raw.txt"

# Fetch all comments in parallel across scoped repos
COMMENT_DIR=$(mktemp -d)
for repo in $REPO_LIST; do
  (
    # PR review comments
    gh api "repos/$repo/pulls/comments" --jq '.[] | {
      repo: "'"$repo"'",
      type: "pr_review_comment",
      author: .user.login,
      body: .body,
      created_at: .created_at,
      url: .html_url,
      pr_number: .pull_request_number
    }' 2>/dev/null >> "$COMMENT_DIR/$repo-pr.jsonl" || true

    # Issue comments
    gh api "repos/$repo/issues/comments" --jq '.[] | {
      repo: "'"$repo"'",
      type: "issue_comment",
      author: .user.login,
      body: .body,
      created_at: .created_at,
      url: .html_url,
      pr_number: null
    }' 2>/dev/null >> "$COMMENT_DIR/$repo-issue.jsonl" || true
  ) &
done
wait

# Combine all comments and filter for others (not Ravanbro)
if [ -d "$COMMENT_DIR" ] && [ "$(ls -A "$COMMENT_DIR" 2>/dev/null)" ]; then
  cat "$COMMENT_DIR"/*.jsonl 2>/dev/null | while IFS= read -r line; do
    author=$(echo "$line" | grep -o '"author":"[^"]*"' | head -1 | sed 's/"author":"//;s/"//')
    if [ "$author" != "Ravanbro" ] && [ -n "$author" ]; then
      echo "$line" >> "$REPORT_DIR/direct-requests-raw.txt"
    fi
  done
fi

rm -rf "$COMMENT_DIR"

REQUEST_COUNT=$(wc -l < "$REPORT_DIR/direct-requests-raw.txt" 2>/dev/null || echo 0)
echo "Comments from others: $REQUEST_COUNT"

# --- 7. Update last run ---
date -u +%Y-%m-%dT%H:%M:%SZ > "$LAST_RUN_FILE"

# --- 8. Write summary ---
TOTAL=$((NOTIF_COUNT + ISSUE_COUNT + PR_COUNT + REVIEW_COUNT + ALL_PR_COUNT + REQUEST_COUNT))
cat > "$REPORT_DIR/summary-$TIMESTAMP.txt" <<EOF
GitHub Monitor Summary - $TIMESTAMP
====================================
Scope owners: ${REPO_OWNERS[*]}
Scope repos: ${SPECIFIC_REPOS[*]}
Repos scanned: $REPO_COUNT
Notifications:           $NOTIF_COUNT
Open issues:             $ISSUE_COUNT
Open PRs:                $PR_COUNT
PRs requesting review:   $REVIEW_COUNT
All open PRs for review: $ALL_PR_COUNT
Direct requests from others: $REQUEST_COUNT
Total items:             $TOTAL

Files:
  $REPORT_DIR/notifications-raw.txt
  $REPORT_DIR/open-issues-raw.txt
  $REPORT_DIR/open-prs-raw.txt
  $REPORT_DIR/pr-review-raw.txt
  $REPORT_DIR/all-open-prs-raw.txt
  $REPORT_DIR/direct-requests-raw.txt
EOF

echo ""
echo "$(cat "$REPORT_DIR/summary-$TIMESTAMP.txt")"

# Save latest report path for the agent
echo "$REPORT_FILE" > "$STATE_DIR/latest-report.txt"
echo "$TOTAL" > "$STATE_DIR/item-count.txt"

echo "Monitoring complete. Report: $REPORT_FILE"