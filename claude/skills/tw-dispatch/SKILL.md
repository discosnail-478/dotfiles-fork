---
name: tw:dispatch
description: Dispatch phase. Reads the plan's task JSON, creates git worktrees and tmux sessions for all currently-runnable tasks, and writes an AGENT.md with karpathy guidelines and task context for each. Use after tw-plan when you want to run tasks in parallel across isolated worktrees.
---

# Dispatch

## When to use

After `tw-plan`. Dispatch spawns a tmux session + git worktree per ready task and
hands each agent its own `AGENT.md` with context and instructions.

For a single task with no parallelism, you can invoke `tw-build` directly instead.

## Read the task list

Parse the tasks JSON from the plan file. A task is **ready** when:
- `"status": "pending"`
- Every id in `"depends_on"` has `"status": "done"` (or `depends_on` is `[]`)

## For each ready task

### 1. Create a worktree and branch

```bash
git worktree add .worktrees/<task-id> -b feature/<task-id>
```

### 2. Write AGENT.md

Write `.worktrees/<task-id>/AGENT.md` with the three sections below, substituting
`<task-id>`, `<title>`, `<verify>`, and `<plan-path>` for the task's actual values.

```markdown
# Karpathy Guidelines

## 1. Think Before Coding

Don't assume. Don't hide confusion. Surface tradeoffs.

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

Minimum code that solves the problem. Nothing speculative.

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

Touch only what you must. Clean up only your own mess.

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

## 4. Goal-Driven Execution

Define success criteria. Loop until verified.

For multi-step tasks, state a brief plan:
1. [Step] → verify: [check]
2. [Step] → verify: [check]

Strong success criteria let you loop independently.

---

# Your Task

**ID:** <task-id>
**Title:** <title>
**Verify:** <verify>
**Plan file:** <plan-path>

---

# Instructions

You are a build agent working in an isolated git worktree on a single task.

Run the following phases in order, invoking each skill when you reach it:

1. **tw-build** — implement the task using TDD on thin vertical slices
2. **tw-verify** — confirm all tests and static analysis pass
3. **tw-polish** — merge into main, remove this worktree, mark the task done in the plan

Do not do any work beyond the task described above. When tw-polish is complete,
your session is finished.
```

### 3. Spawn a tmux session

```bash
tmux new-session -d -s "tw-<task-id>" -c "$(pwd)/.worktrees/<task-id>"
tmux send-keys -t "tw-<task-id>" \
  'claude --model claude-haiku-4-5-20251001 --system-prompt "$(cat AGENT.md)"' \
  Enter
```

## After spawning

Report to the user:
- Which sessions were spawned and what each is working on
- How to observe any session: `tmux attach -t tw-<task-id>` (detach with `Ctrl-b d`)
- That tw-dispatch should be re-run once tasks complete to pick up newly-unblocked work

## Re-dispatch

When an agent finishes and marks its task `"status": "done"` in the plan, previously-
blocked tasks may become ready. Re-run `tw-dispatch` to spawn agents for the next wave.
