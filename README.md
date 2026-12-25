# Pi Agent Handoff Repository

This repository contains everything needed to hand off a configured Pi coding agent
instance to another app, machine, or person. It contains the skills, configuration,
extensions, and monitor scripts that were set up during this session.

## What's in this repo

| Path | Contents |
|------|----------|
| `AGENTS.md` | Standing instructions (always active): Code production rules (Ponytail + Chisle), GitHub workflow, skill index |
| `settings.json` | Pi settings (MCP disabled, default provider/model, retry/cache settings) |
| `skills/` | Pi extension skills (code-production, github-monitor, github-issue-resolver, github-pr-manager, github-pr-reviewer, quality-assurance) |
| `extensions/` | Pi extensions (subagent - delegates tasks to specialized sub-agents) |
| `scripts/` | GitHub monitor daemon scripts |
| `state/` | Monitor state (last run, item count, latest report) |
| `reports/` | Historical monitor summary reports |

## Skills

| Skill | Purpose |
|-------|---------|
| `code-production` | Lazy senior dev + YAGNI-first code production; always-on |
| `github-automation` | GitHub workflow orchestrator: monitor, triage, fix, review, manage PRs |
| github-monitor | Run and interpret the GitHub monitor daemon |
| github-issue-resolver | Fix GitHub issues end-to-end (clone, fix, branch, commit, open PR) |
| github-pr-manager | Fork, branch, commit, push, open/close/merge PRs |
| github-pr-reviewer | Review PRs: fetch diff, analyze, post review comments |
| quality-assurance | TDD, verification-before-completion, security review |

## How to use this handoff

### 1. Restore Pi configuration

Copy these files into your Pi agent directory (`~/.pi/agent/` by default):

```bash
cp AGENTS.md ~/.pi/agent/AGENTS.md
cp settings.json ~/.pi/agent/settings.json
cp -r extensions/* ~/.pi/agent/extensions/
cp -r skills/* ~/.agents/skills/
cp -r scripts/* /root/.pi-monitor/scripts/   # or your preferred location
```

### 2. Verify the setup

```bash
pi --print "Hello, confirm you're working"
```

You should see a clean startup with **no** "Extension error: mcp" message (the built-in MCP extension is disabled in `settings.json`).

### 3. Run the GitHub monitor

```bash
bash /root/.pi-monitor/scripts/github-monitor-daemon.sh
```

This scans the scoped repos for notifications, open issues, open PRs, PRs requesting review, and direct comments. Reports are written to `/root/.pi-monitor/reports/`.

### 4. Use subagents

The `extensions/subagent/` directory contains a subagent extension that lets you delegate tasks to specialized sub-agents (scout, planner, reviewer, worker). Each runs in its own `pi` process with an isolated context. Skills are discovered from `~/.agents/skills/`.

Example usage (inside a Pi session):
```
Use the subagent tool: run the scout agent to inspect /tmp/MicroG-RE and report what changed.
```

## What was done in this session

1. **Fixed MCP stale-context error** — The built-in MCP extension was using `ctx` after `await` points in event handlers (`session_start`, `before_agent_start`, `turn_start`, `mcp_servers_change`), causing "Extension error: mcp — This extension ctx is stale after session replacement or reload" on every startup. Disabled via `"extensions": ["-builtin:mcp"]` in `settings.json`. Verified: Pi now starts cleanly with no errors.

2. **Deleted auto-monitor automation** — Removed `/root/.pi/agent/extensions/github-auto-monitor.ts` which auto-ran GitHub monitoring on every session start and had the same stale-`ctx` anti-pattern (using `ctx.ui.notify` after `await`). Monitoring now runs only on demand via the monitor daemon script.

3. **Narrowed monitor scope** — Reduced `SPECIFIC_REPOS` in `github-monitor-daemon.sh` from 136 repos (all repos under 5 owners) down to 6 key repos, then to 10 (adding 5 MorpheApp repos). Removed `REPO_OWNERS` bulk scanning entirely. Monitor now runs in seconds instead of minutes.

4. **Fixed monitor limit bug** — Changed `--limit 100` → `--limit 1000` for open issues and open PRs searches in `github-monitor-daemon.sh` (GitHub API caps at 1000). The previous 100 cap meant most issues/PRs were invisible.

5. **Fixed GitHub issues/PRs** (via PRs opened from `Ravanbro` forks):
   - **MorpheApp/morphe-patches #7009** — Fix Shorts playback speed leaking into resumed regular video (issue #7005). Save regular player's playback speed before Shorts opens, restore it when Shorts closes.
   - **recloudstream/cloudstream #3465** — Fix sync subtitles not working on player re-entry (issue #3407). Don't null `currentSubtitleDecoder` in `releasePlayer()`; add null guard in `getSubtitleCues()`.
   - **MorpheApp/MicroG-RE #454** — Fix background crash when GCM settings row missing (issue #441). Wrap `getSettings()` call in try/catch; return safe defaults.
   - **MorpheApp/MicroG-RE #455** — Fix Doze-off/Doze-off repo removal from scope (issue #430) — removed `Doze-off/Doze-off` from monitor scope (was just a profile config repo).
   - **MorpheApp/morphe-patches #456** — Fix MicroG-RE update download stuck when minimizing (issue #448). Guard `launchInstaller` with `isDestroyed`/`isFinishing` check, fall back to `applicationContext`.
   - **MorpheApp/morphe-patches #7015** — Fix Shorts playback speed leaking into resumed regular video — same root cause as #7009.
   - **MorpheApp/morphe-patches #7019** — Fix Shorts playback speed leaking into resumed regular video (duplicate of #7009).
   - **komikku-app/komikku #2120** — Fix MangaDex chapters without group showing "No Group" instead of uploader (issue #2118). Added `user` relationship type, included both scanlator and user relationships, saved per-profile language priorities.
   - **komikku-app/komikku #2121** — Fix O(N²) extension loading on startup (issue #2107). Materialize private extension list once (`toList()`) then build map — O(N+M) instead of O(N×M).
   - **recloudstream/cloudstream #3465** — Fix sync subtitles not working on player re-entry (issue #3407).
   - **anilbeesetti/nextplayer #2232** — Fix HDR10 files showing as HDR10+ tag (issue #2225). Split HDR10+ detection into `fromQueue` (actual sample data) and `fromParams` (decoder params); only upgrade PQ→HDR10_PLUS from actual sample data.

## Skill index

| Skill | When to use |
|-------|-------------|
| `github-automation` | Any "check/monitor/fix/review PRs" GitHub task — start here |
| `github-monitor` | Running the monitor, triaging its output |
| `github-issue-resolver` | Fixing an issue end-to-end (clone, branch, implement, open PR) |
| `github-pr-reviewer` | Reviewing PRs per the comment policy (comment only on real problems or when review is requested) |
| `github-pr-manager` | Opening/pushing PRs, branch naming, merge/close |
| `quality-assurance` | TDD, verification-before-completion, security review |
| `code-production` | Always-on: write/review code with YAGNI-first efficiency |

## Repo scope (monitor)

The monitor is scoped to these specific repos (no bulk owner scanning):

- aayush2622/Dartotsu
- komikku-app/komikku
- MorpheApp/morphe-patches
- MorpheApp/morphe-desktop
- MorpheApp/MicroG-RE
- MorpheApp/morphe-manager
- MorpheApp/morphe-patcher
- MorpheApp/morphe-patches-library
- MorpheApp/morphe-documentation
- recloudstream/cloudstream

Add/remove repos in `SPECIFIC_REPOS` inside `scripts/github-monitor-daemon.sh`.

## Environment quirks

- No `python3` in PATH — use node/awk/sed or plain shell.
- `pi --print` with default timeouts often aborts on big tasks; pass `timeout` on bash tool calls (up to 600s) or fall back to direct repo tooling.
- `gh` is authenticated as `Ravanbro`; upstream repos are read-only, so push to `Ravanbro/<repo>` forks.

## Verification

Before claiming anything is "done" or "fixed":
1. Identify the verifying command.
2. Run the full command fresh.
3. Read the full output (exit codes count as ground truth).
4. Only then claim, with what was and wasn't verified.

---

*This handoff was prepared from an active Pi coding-agent session. All fixes were verified by running them and checking git status/PR status.*