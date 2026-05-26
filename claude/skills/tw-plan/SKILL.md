---
name: tw:plan
description: Plan phase of the SDLC. Produces a written implementation plan for a feature. Use when explicitly entering the Plan phase.
---

# Plan

## Before planning

Read the relevant code — don't plan from memory. Understand:
- What already exists that the feature touches
- What must change vs. what can stay the same
- Any constraints from `CONTEXT.md` (domain language) or `docs/adr/` (prior decisions)

## Plan structure

Write to `docs/plans/<feature-name>.md` or the repo root if no plans directory exists.

The document has four prose sections followed by a JSON task list:

**## Goal** — One sentence. What does this feature do for the user?

**## Approach** — 2-4 sentences. How will it work? What is the core mechanism?

**## Out of scope** — What this feature explicitly does NOT include.

**## Open questions** — Anything that needs answering before or during Build.

**## Tasks** — A JSON array:

```json
[
  {
    "id": "T1",
    "title": "Short imperative description",
    "verify": "How to know this task is done",
    "depends_on": [],
    "status": "pending"
  },
  {
    "id": "T2",
    "title": "...",
    "verify": "...",
    "depends_on": ["T1"],
    "status": "pending"
  },
  {
    "id": "T3",
    "title": "...",
    "verify": "...",
    "depends_on": ["T1"],
    "status": "pending"
  }
]
```

Tasks with the same `depends_on` set and no mutual dependency can run in parallel.
Tasks with non-empty `depends_on` must wait for those ids to reach `"status": "done"`.
Polish marks tasks done after the branch is merged.

## Quality checks

Before finishing, confirm:
- Could a developer implement each task without asking clarifying questions?
- Does every task have a clear, testable verify condition?
- Is the dependency graph a DAG — no cycles?
- Does anything here contradict `CONTEXT.md` or an existing ADR?

If any answer is no, tighten the plan before moving to Build.

## Next phase

Plan leads to Dispatch. Suggest the user invoke `tw-dispatch` to spawn worktrees and
tmux sessions for all currently-runnable tasks. If there are open questions that
require validation of an approach first, suggest `tw-prototype` instead and explain why.
