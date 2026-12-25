---
name: github-monitor
description: Run and interpret the GitHub monitor (notifications, issues, PRs, review requests across the scoped repos). Use when asked to check GitHub or see what needs attention. Agent uses this automatically; the user does not invoke it.
---

# GitHub Monitor

The monitor is `bash /root/.pi-monitor/scripts/github-monitor-daemon.sh`. It is the only data source — never invent counts, never guess from memory. It prints a summary and writes files under `/root/.pi-monitor/reports/`.

## What it reports

- **Notifications** — unread notifications, filtered to scoped repos
- **Open issues / open PRs** — all open items in scope (limit 1000)
- **PRs requesting review** — PRs where review was requested from us (`Ravanbro`)
- **All open PRs** — everything open in scope (used to spot PRs worth reviewing)
- **Direct requests** — comments by others on our PRs/issues asking for action

Scope is set inside the script (`SPECIFIC_REPOS`). Adding a repo requires the user's say-so; never widen scope on your own.

## Output files

- `/root/.pi-monitor/reports/notifications-raw.txt`
- `/root/.pi-monitor/reports/open-issues-raw.txt`
- `/root/.pi-monitor/reports/open-prs-raw.txt`
- `/root/.pi-monitor/reports/pr-review-raw.txt`
- `/root/.pi-monitor/reports/all-open-prs-raw.txt`
- `/root/.pi-monitor/reports/direct-requests-raw.txt`

## How to respond to the user

Report the counts, then the only items that matter right now (review requests first, then bugs in scope). Do not paste raw files. Do not act without instruction — except obvious safe next steps the user already authorized (e.g. "run the monitor and fix the issues").

## Rules

- Never run it in a loop or as a background daemon; run it once per request.
- The monitor says 1000 is the API cap for issues/PRs; mention the cap when reporting huge counts.
- Repo scope changes require user approval.
