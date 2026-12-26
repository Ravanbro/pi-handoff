---
name: github-monitor
description: Run and interpret the GitHub monitor (notifications, issues, PRs, review requests across the scoped repos). Use when asked to check GitHub or see what needs attention. Runs on a 30-minute loop for 24x7 operation; agent uses it automatically; the user does not invoke it.
---

# GitHub Monitor

The monitor is `bash /root/.pi-monitor/scripts/github-monitor-daemon.sh`. It is the only data source — never invent counts, never guess from memory. It prints a summary and writes files under `/root/.pi-monitor/reports/`.

## Schedule

- `github-monitor-loop.sh` runs the daemon every 30 minutes (`MONITOR_INTERVAL=1800`) via cron `*/30 * * * *`.
- State lives in `/root/.pi-monitor/state/`; reports in `/root/.pi-monitor/reports/`.
- Run on demand with the daemon script; the loop runs background for 24x7.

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

## Auto-act categories (24x7)

- **Auto** — small bugs, docs, typos, test fixes with a clear root cause and passing checks. Open PR + comment link. Auto-merge own PR when CI green + no conflicts.
- **Manual** — features, refactors, breaking changes, anything ambiguous. Report to user, wait for instruction.

## How to respond to the user

Report the counts, then the only items that matter right now (review requests first, then bugs in scope). Do not paste raw files. Do not act without instruction — except obvious safe next steps the user already authorized (e.g. "run the monitor and fix the issues"). In 24x7 mode, act on auto-category items without asking; report what was done.

## Rules

- Run it once per request in interactive mode; the loop runs every 30 minutes for 24x7.
- The monitor says 1000 is the API cap for issues/PRs; mention the cap when reporting huge counts.
- Repo scope changes require user approval.
- Dedup: track acted items in `/root/.pi-monitor/state/acted-*.txt` so the same issue/PR isn't re-processed every cycle.
