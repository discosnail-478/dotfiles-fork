---
name: tw:build
description: Build phase of the SDLC. Implements a feature using TDD with end-to-end tests on thin vertical slices, starting with a tracer bullet. Use when explicitly entering the Build phase.
---

# Build

## Default: TDD with vertical slices

One end-to-end test → one implementation → repeat. Never write all tests first.

Tests exercise behavior through the outermost public interface of the slice — the same
path a real caller would take. Config changes, glue code, and wiring have no direct
tests; they are covered by the behaviors they enable.

**Wrong (horizontal — do not do this):**
```
RED:   test1, test2, test3, test4
GREEN: impl1, impl2, impl3, impl4
```

**Right (vertical slices):**
```
RED → GREEN: test1 → impl1
RED → GREEN: test2 → impl2
```

Tests written in bulk test imagined behavior. Vertical slices test actual behavior
because you just wrote the code and know exactly what matters.

## Before writing any code

- Read `CONTEXT.md` — use its vocabulary in test names and public interfaces
- Read `docs/adr/` — respect prior decisions in the area you are touching
- Confirm the public interface from the plan
- List the behaviors to test, prioritized by importance
- Get explicit approval on the list before starting

## The tracer bullet

Write ONE test that confirms ONE behavior end-to-end. This proves the path works
before building out the rest.

```
RED:   First meaningful behavior → test fails
GREEN: Minimal code to pass → test passes
```

Then continue with the incremental loop.

## Test philosophy

Tests verify behavior through public interfaces, not implementation details. A good
test survives a refactor. If renaming an internal function breaks a test, that test
is testing implementation, not behavior.

## When you want to skip the test

| Excuse | Reality |
|---|---|
| "Too simple to test" | Simple code breaks. The tracer bullet covers it. |
| "Config / glue code doesn't need a test" | The behavior it enables does. Test through the slice. |
| "I'll write tests after to verify it works" | Tests passing immediately prove nothing — you never saw them fail. |
| "Already manually tested" | Manual tests don't run on every change. |
| "This is just wiring" | Wiring that is wrong breaks the slice. The E2E test catches it. |

If you find yourself reaching for one of these, write the test first.

## Done

Build is done when:
- All planned behaviors have passing tests
- The implementation matches the plan scope — nothing extra

## Next phase

Build leads to Verify. State that you are ready to run the full suite and suggest the
user invoke `tw-verify`, or ask if there is more to build first.
