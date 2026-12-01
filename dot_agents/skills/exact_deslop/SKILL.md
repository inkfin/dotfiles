---
name: deslop
description: >-
  Strip the per-step gates, verification ceremony and blanket hashing that
  GPT-style agents add to code, so the core logic is readable again. Use when
  the user says the code is drowning in checks/hashes/gates, asks to de-slop or
  simplify agent-written code, or when deciding how much validation new code
  should carry. Not a bug hunt.
---

# Deslop

Agent-written code often wraps every step in a gate (validate → act → verify →
record) and stamps a hash on every artifact. Each piece looks responsible; the
sum hides the ten lines that actually do the work.

The rule: **build the core first, harden at the end, and harden only where a
real failure would otherwise go unnoticed.**

## Two phases

Ask which phase the code is in (or infer from the user's wording). The phase
decides how much checking is allowed.

| Phase | Priority | Checks allowed |
|---|---|---|
| **Iterating** — feature not done, shape still moving | Core function works end to end | Almost none. Let it crash with a real traceback. |
| **Wrapping up** — feature works, about to merge/ship | Robustness at real boundaries | Only the ones in *Keep* below, each with a reason. |

While iterating, do not add gates, retries, manifests, or hashes "for later".
Note them as a short TODO list for the wrap-up pass instead. Later often shows
most of them were never needed.

## Remove

- **Per-step gates**: a check before every step that re-validates what the
  previous step in the same process just produced. Trust your own output.
- **Verify-after-write**: re-reading a file / re-querying a row right after
  writing it to confirm it is there.
- **Precondition walls**: ten `if not x: raise` lines at the top of an internal
  function whose callers are all in this repo. Types and the first real use
  already fail loudly.
- **Blanket hashing**: sha256/md5 of every intermediate file, config, prompt or
  dict "for traceability", fingerprint fields nobody reads, manifest files
  that only list other files' hashes.
- **Idempotency keys / run IDs / checkpoints** on steps that are cheap to rerun.
- **Swallow-and-continue**: `try/except: log; continue`, `?? default` masking a
  value that must exist. Prefer the crash.
- **Status ceremony**: `step_1_ok = True`, phase enums, "preflight" scripts,
  summary JSON that restates what the logs already say.
- **Comments narrating the gate** ("Verify integrity before proceeding").

## Keep (wrap-up phase)

A check survives when you can name the failure it catches **and** that failure
would otherwise be silent or expensive:

- Input crossing a trust boundary: user input, network responses, files from
  outside the repo, CLI args.
- Before an irreversible or costly action: delete, deploy, payment, long GPU job.
- Where a wrong value would produce plausible-looking wrong output instead of a
  crash (silent corruption beats a stack trace for damage).

## When a hash is actually needed

Hash only when **content identity is the thing the code decides on**:

- Cache key: skip recompute if inputs are unchanged, and recompute is expensive.
- Dedup: same content must collapse to one entry.
- Integrity of something fetched from outside (download, artifact, model weights)
  where a published checksum exists to compare against.
- Reproducibility record the user explicitly asked for (e.g. an experiment
  config fingerprint that gets compared across runs).

If nothing ever **compares** the hash, it is decoration — delete it. Prefer
hashing at one boundary (the cache lookup, the download) over threading a hash
field through every function.

## Procedure

1. Scope: the current diff (`git diff` / `git diff main...HEAD`) unless the
   user names files. Read whole files, not just hunks.
2. Decide the phase. Iterating → remove nearly all gating. Wrapping up → apply
   the *Keep* test to each check; drop the rest.
3. For each hash: find the code that compares it. No comparer → remove it and
   the field/plumbing it travels through.
4. Collapse what remains: guard clauses instead of nesting, one validation
   point at the boundary instead of one per step.
5. Behaviour stays the same on the happy path. Run the project's tests or the
   smallest real invocation once afterwards.
6. Report in a few lines: what was removed by category, which checks/hashes
   were kept and why. Do not commit.

## Prior art

- Cursor `deslop`: <https://github.com/cursor/plugins/blob/main/cursor-team-kit/skills/deslop/SKILL.md>
- cyanheads `code-simplifier` (defensive code for impossible states, masking
  defaults, swallowed errors): <https://github.com/cyanheads/claude-config/blob/main/skills/code-simplifier/SKILL.md>

Neither addresses phase timing or hashing; that is this skill's addition.
