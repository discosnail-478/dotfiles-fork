---
name: tw:verify
description: Verify phase of the SDLC. Confirms all tests pass and automated checks are clean. Verify is about automated correctness — code quality and design belong in Polish. Use when explicitly entering the Verify phase.
---

# Verify

## Evidence before claims

Before stating that tests pass, a fix works, or any phase is complete:
1. Run the command.
2. Read the full output.
3. Count failures.
4. State the result with the evidence.

Never say "should pass", "looks correct", "probably fine". If you have not run the
command in this message, you cannot claim it passes.

| Claim | Requires | Not sufficient |
|---|---|---|
| Tests pass | Test output: 0 failures | Previous run, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Bug fixed | Original symptom now passes | Code changed |
| Requirements met | Check each task in the plan | Overall tests passing |

## Run the full suite

Run all tests and static analysis checks for the project. For this repo:

```bash
mix test
mix credo
```

Add `mix dialyzer` if type checking is configured.

For each failure:
1. Diagnose the root cause — do not patch symptoms
2. Fix with the smallest change that resolves the failure
3. Re-run to confirm the fix did not introduce new failures

Do not move to Polish until the full suite is clean.

## Check for regressions

If the feature touches existing behavior, verify that previously-passing tests still
pass. A test that was green before Build and is now red is a regression to fix,
not to skip or suppress.

## Done

Verify is done when:
- All tests pass
- All static analysis checks pass
- No regressions in existing tests

If any check cannot be made to pass, surface the blocker explicitly. Do not proceed
to Polish with a known failure.

## Next phase

Verify leads to Polish. Once the suite is clean, suggest the user invoke `tw-polish`.
If failures remain, stay in Build — suggest `tw-build` and name the specific failures
that need addressing.
