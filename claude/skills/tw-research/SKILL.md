---
name: tw:research
description: Research phase of the SDLC. Explores the repo, sharpens domain language (CONTEXT.md), captures design decisions (DESIGN.md, docs/adr/), and challenges feature viability with YC-style forcing questions. Use when explicitly entering the Research phase.
---

# Research

## Start every session

Read before asking — explore first:
- `CONTEXT.md`, `DESIGN.md`, `docs/adr/` (if they exist)
- `git log --oneline -20` for recent context
- Relevant modules for the area under discussion

Then determine which mode(s) this session needs. Sessions often blend all three.

## Mode 1: Domain Language

Sharpen every term the user introduces:
- Does it conflict with existing language in `CONTEXT.md`? Name the conflict immediately.
- Is it imprecise? Propose a canonical term and stress-test it with a concrete scenario.

Update `CONTEXT.md` as each term is resolved — do not batch.

`CONTEXT.md` is a glossary only. No implementation details, no specs, no decisions.

## Mode 2: Design Decision

Challenge the plan against the existing domain model:
1. Identify conflicts: "Your glossary defines X as Y, but this design assumes Z."
2. Explore 2-3 alternatives with explicit tradeoffs.
3. Record the decision in the right artifact:
   - **`DESIGN.md`** — user-facing and flow decisions
   - **`docs/adr/`** — architectural decisions that meet the ADR criteria

**ADR criteria** (all three must be true):
- Hard to reverse
- Surprising without context — a future reader would ask "why?"
- Result of a genuine tradeoff between real alternatives

## Mode 3: Feature Viability

See [viability.md](viability.md) for the six forcing questions and pushback patterns.

After the questions, give an advisory verdict:
- Strong evidence: "This looks worth building. The strongest signal is [X]."
- Weak evidence: "My honest read is this isn't worth the complexity. Here's why: [X]. Your call."

The user always decides whether to proceed.

## Next phase

Research leads to either Prototype or Plan. At the end of a research session, state
which you recommend and why:
- Suggest `tw-prototype` if a meaningful approach question remains that can only be
  answered by running code (name the specific question).
- Suggest `tw-plan` if the approach is clear from the research and no validation is needed.

Ask which the user wants.
