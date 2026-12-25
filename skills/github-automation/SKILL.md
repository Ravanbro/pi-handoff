---
name: github-automation
description: GitHub workflow for this account — monitor repos, triage open issues/PRs, fix bugs end-to-end, open PRs from forks. Use for any "check GitHub", "what needs doing", "fix this issue", "review PRs" request. Agent uses this automatically; the user does not invoke it.
---

# GitHub Automation

Entry point for all GitHub work in this setup. `gh` is authenticated as `Ravanbro`; upstream repos are read-only, so push to `Ravanbro/<repo>` forks. Clone fresh into `/tmp` per task — never reuse previous clones blindly, and never work in `/root/projects/default` for upstream repos.

## Triage flow (what "run the monitor" means)

1. `bash /root/.pi-monitor/scripts/github-monitor-daemon.sh` — prints counts; scope is set in the script (`SPECIFIC_REPOS`). Don't widen scope without asking.
2. Read `/root/.pi-monitor/reports/` for details (notifications, issues, PRs, review requests).
3. Report counts + the one or two items that actually matter (usually: PRs requesting review; fresh issues with actionable bugs).
4. Act only on real items. Never comment on issues/PRs just to acknowledge them.

## Issue fix flow

1. **Check if already fixed first** (this bit is mandatory): search merged PRs and recent commits for the issue number/title, check open PRs, check dev builds if the repo has them. If fixed or in progress — report, don't duplicate.
2. Clone the repo fresh into `/tmp`, read the issue + repro.
3. Fix root cause with the smallest diff. Match upstream style.
4. Verify: build/tests if they exist and are runnable; otherwise the closest check you can run (e.g. compile the changed module, run a linter). State plainly what you did and didn't verify.
5. Branch `fix/<slug>`, commit, push to `Ravanbro/<repo>` fork (create it with `gh repo fork` if missing).
6. Open PR against upstream with `Fixes #NNN` in the body. If PR creation says max PRs reached, note it and move on to review work instead of retrying.
7. Comment on the issue **only** with the PR link (one line). Never comment anything else on issues.

## PR review flow

- Review a PR when: requested by the user, the PR explicitly requests review from us, or something is objectively wrong (bug/security/perf regression).
- Fetch diff + metadata (`gh pr diff`, `gh pr view`), analyze against the actual code path, then decide: approve / request changes / comment.
- If nothing is wrong and review wasn't requested → **say nothing on GitHub**. Report findings to the user locally.
- Never rubber-stamp. If good, a short approval or silence beats a wall of prose.

## Commenting rules (strict)

- Issues: comment only when you submit a fix (link PR). Never on feature requests you didn't implement. Never +1s or "looking into it".
- PRs: comment only on problems, or when review was requested (then always reply, even "LGTM").
- If you posted something wrong, delete it immediately (`gh api -X DELETE repos/{owner}/{repo}/issues/comments/<id>`) without being asked twice.

## What this skill is not for

- Not for silent merges (never merge/close someone else's PR without being asked).
- Not for feature design — scope comes from the issue; don't gold-plate.

## Sub-skills

- `github-monitor` — monitor internals and report format
- `github-issue-resolver` — the fix loop in detail
- `github-pr-reviewer` — review details
- `github-pr-manager` — branch/push/PR mechanics
- `quality-assurance` — verify before claiming done
