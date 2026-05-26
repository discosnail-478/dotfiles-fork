---
name: tw:prototype
description: Prototype phase of the SDLC. Builds throwaway code to answer a specific approach question. Skip when the approach is already clear from Research. Use when explicitly entering the Prototype phase.
---

# Prototype

## When to use

Use when there is a specific approach question that can't be answered by reasoning alone.
Skip entirely when Research already resolved the approach — go straight to Plan.

## Before writing any code

State the question the prototype must answer. If you can't write it in one sentence,
the question isn't sharp enough yet.

Good prototype questions:
- "Can I parse X format with library Y without hitting performance issues?"
- "Does this state machine handle edge case Z correctly?"
- "Which of these two UI layouts actually feels right in use?"

## Two prototype types

**Logic / state prototype** — a runnable terminal app or script.
- Use real data shapes, not mocks
- Cover the specific edge cases in question
- Stop when the question is answered — do not add features

**UI / layout prototype** — multiple variations of the same screen or flow.
- Build 2-3 distinct approaches, accessible from one route
- Make them radically different, not minor variations
- Stop when there's enough to decide — do not polish

## Done

A prototype is done when the question is answered. Then:
1. State the answer clearly: "Approach A works because X" or "Approach A fails because Y."
2. Throw it away — do not carry prototype code into Build.
3. Move to Plan with the answer in hand.

If the prototype is clean enough to ship after minor cleanup, that's Polish, not a
prototype. Name it correctly and treat it accordingly.

## Next phase

Prototype leads to Plan. Once the question is answered, state the answer clearly and
suggest the user invoke `tw-plan` with the answer in hand.
