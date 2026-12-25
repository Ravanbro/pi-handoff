---
name: quality-assurance
description: Verification discipline before claiming anything is done — tests, security review, and honest reporting. Run before saying "done", "fixed", or "works". Use for verification of bugs, fixes, builds, and claims. Agent uses this automatically; the user does not invoke it.
---

# Quality Assurance

## The one rule

**Evidence before claims, always.** "Done" means you ran it, saw it pass, and can point at the command and output. No "should", "probably", "seems to work". If you couldn't verify something, say exactly that.

## Verification loop

1. **Identify** the command that proves the claim (build, test, lint, typecheck, run the app, read the log).
2. **Run** it. Fresh, complete output — not cached impressions.
3. **Read** the whole output; count failures. Exit codes from `bash` results are ground truth.
4. **Then** claim done, with what-was-verified and what-wasn't.

## Test-driven fixes

For real logic bugs: reproduce (failing test or minimal repro) → fix → confirm it now passes. For UI/Android/platform bugs where a test harness doesn't exist, state what you manually verified instead.

## Security checklist (apply to anything touching auth, input, network, files, secrets)

- No hardcoded secrets; use env/config; never commit tokens/keys.
- Validate and bound all external input; beware path traversal, injection, SSRF.
- Don't log secrets or user data.
- Privilege: least permission; don't widen permissions silently.
- Dependencies: don't add one for a few lines of code.

## Differential review (before opening a PR)

1. `git diff main...HEAD` — read every line you changed.
2. No debug code, stray prints, commented-out code, TODO leftovers.
3. Diff only what the issue needs — revert unrelated edits.
4. If the fix is a workaround, say so in the PR body.
5. Check none of your changes break existing callers of touched functions.

## Red flags — stop and reassess

- Output shows errors you haven't addressed
- "Tests pass" but you never saw them run
- Fix touched a file you haven't read
- Claim based on the PR author's description rather than the diff
