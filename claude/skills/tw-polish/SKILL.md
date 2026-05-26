---
name: tw:polish
description: Polish phase of the SDLC. Prepares working, verified code for merge — code review, security review, formatting, then merge and worktree cleanup. Polish is the gap between "it works" and "it is merged." Use when explicitly entering the Polish phase.
---

# Polish

## Code review

- [ ] Every changed line traces directly to the feature — no scope creep
- [ ] No dead code introduced; remove imports, variables, and functions YOUR changes made unused
- [ ] Naming is clear and matches the project's domain language (`CONTEXT.md`)
- [ ] No comments explaining WHAT — only comments explaining WHY when the why is non-obvious to a future reader
- [ ] No abstractions added for hypothetical future requirements
- [ ] No backwards-compatibility shims for things that no longer exist

## Security review

- [ ] No user input reaches a shell command, query, or template without validation
- [ ] No secrets or credentials in code or logs
- [ ] External API calls validate responses before using the data
- [ ] No new permissions or scopes beyond what the feature requires
- [ ] Auth checks are present at every new entry point or action

## Formatting

Run the project's formatter and linter:

```bash
mix format
mix credo --strict
```

Fix all issues. Do not merge with formatting warnings.

## Merge

When both checklists are clean and formatting passes:

```bash
# From inside the worktree — confirm you are not on main/master
git branch --show-current

# Merge into main
git -C "$(git rev-parse --git-common-dir)/.." checkout main
git -C "$(git rev-parse --git-common-dir)/.." merge "$(git branch --show-current)"
```

Run the full test suite on the merged result before removing the worktree:

```bash
mix test
```

If tests pass, remove the worktree:

```bash
WORKTREE_PATH=$(git rev-parse --show-toplevel)
MAIN_ROOT=$(git -C "$(git rev-parse --git-common-dir)/.." rev-parse --show-toplevel)
cd "$MAIN_ROOT"
git worktree remove "$WORKTREE_PATH"
git worktree prune
```

## Task tracking

After merging, update the plan file in the main repo: set `"status": "done"` on each
task this work covered. If all tasks are done, the feature is complete. If tasks
remain, they are available for the next agent.

Polish is done when the branch is merged, the worktree is removed, and all completed
tasks are marked done in the plan.
