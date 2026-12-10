---
name: writing-for-humans
description: Write clear engineering docs for human readers (undergraduate level, jargon-free, visual).
disable-model-invocation: true
---

Reference for writing day-to-day engineering docs consumed by humans — design docs, READMEs, onboarding guides, postmortems, architecture notes. Distinct from [`writing-for-agents`](../writing-for-agents/SKILL.md) (which optimizes for agent routing) and from standalone shareable PDF/HTML publications.

## Audience & Tone

- **Calibrate to a smart undergraduate**: assume general CS fundamentals, not this codebase's history or tribal knowledge.
- **Unpack jargon and acronyms** on first use (e.g., "KV Cache (Key-Value Cache, storing prior attention tensors so the model doesn't recompute them)").
- **Lead with "why" before "how"**: state the problem, motivation, and trade-off before showing config, APIs, or implementation details.
- **Cut meta-commentary**: write directly about the system, not about the prompt or editing process.

## Structure & Visuals

- **Prefer visuals over prose walls**: whenever explaining a flow, state machine, ownership boundary, or comparison, add a diagram (Mermaid or clean ASCII) or a structured table. Include screenshots/plots when verifying UI or metrics.
- **Concrete examples first**: follow every abstract rule or interface with one minimal, realistic example.
- **Progressive reading**: open with a 3–5 line summary (what this is, who needs it, what problem it solves), then core mental model, then details/reference.
- **Keep agent plumbing out**: do not mix agent routing tables, prompt recipes, or internal CLI flags meant only for agents into human-facing docs.

## Code Comments (companion rule)

When adding comments in code for human readers:
- Write in **English** (multi-line is fine).
- Place them at **file/module header summaries** and **non-obvious decision points** (why this invariant, edge case, or workaround exists) — never narrate what the syntax already says.

## Completion Check

Before finishing a human doc, verify:
1. A reader unfamiliar with this repo can grasp the core idea from the first screen without opening another file.
2. Every domain acronym or internal codename is explained on first mention.
3. Complex flows or comparisons have a diagram or table rather than dense paragraphs.
