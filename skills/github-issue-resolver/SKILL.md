---
name: github-issue-resolver
description: Fix a GitHub issue end-to-end — check if already fixed, clone, branch, fix, verify, push to fork, open PR, comment on the issue with the PR link. Supports manual (`fix issue #N`) and automatic 24x7 auto-fix. Agent uses it automatically; the user does not invoke it.
---

# GitHub Issue Resolver

## Triage before touching code (mandatory)

1. `gh issue view <N> --repo <owner>/<repo>` — read the issue fully.
2. **Check whether it's already fixed or in progress**: `gh pr list --repo <repo> --state merged --search "<issue-number>"`, `gh pr list --repo <repo> --state open --search "<issue title keywords>"`, recent commits on default branch, and open PRs touching the same files. If it's already fixed/in flight, say so and stop. Do not open a duplicate.
3. Check whether the bug exists in the released/dev build the issue references (tags are `vX.Y.Z`). Often "fixed in dev" is the answer.
4. Check `/root/.pi-monitor/state/acted-issues.txt` — if the issue number is listed, skip (already handled in a prior cycle).

## Fix loop

1. Clone fresh into `/tmp/<repo>` (`gh repo clone <owner>/<repo> -- --depth 1`). Never edit in the user's existing checkout unless asked.
2. Reproduce or at least locate the code path; understand the actual root cause before writing code.
3. Fix minimally, matching the project's style (look at neighboring code).
4. Verify as far as possible: compile/build if feasible, run the repo's tests if cheap, otherwise state clearly what was and wasn't verified. Don't claim success you didn't see.
5. Branch `fix/<slug>`, commit (sign off not required), push to the `Ravanbro` fork. If the fork is missing, `gh repo fork <owner>/<repo> --clone=false` then push to `Ravanbro/<repo>`. If push fails, report — do not push to upstream.
6. Open PR against upstream with `Fixes #NNN` in the body. If PR creation says max PRs reached, note it and move on.
7. Comment on the issue **once**: one sentence + PR link. Nothing else. Never comment "working on it".

## Auto-fix eligibility (24x7)

Eligible when all of: bug label or clear bug report, repro present or code path locatable, diff is small (<50 lines), tests/build pass or closest check passes. Not eligible: features, refactors, breaking changes, ambiguous root cause.

## Auto-merge own PR (24x7)

May auto-merge own PR when: CI green, no conflicts, pre-approved auto-category scope, no review-requested changes pending. Never merge someone else's PR.

## State tracking

Append handled issue numbers to `/root/.pi-monitor/state/acted-issues.txt` (one per line) after opening the PR. Append merged PR numbers to `/root/.pi-monitor/state/acted-prs.txt`.

## Commit style

Short imperative subject, `fix(): summary (#N)` if the project uses that, body explains root cause. No AI attribution spam in body unless the project does it.

## After the PR

Follow the PR, but never merge your own PR without explicit user approval unless auto-merge conditions above are met in 24x7 mode.
