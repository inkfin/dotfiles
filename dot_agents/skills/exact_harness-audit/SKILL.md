---
name: harness-audit
description: Adversarial, skeptical audit of global harness/chezmoi or a project's agent setup, sessions, and workflows.
disable-model-invocation: true
---

Run a skeptical, fresh-context audit to find **reusable patterns worth capturing**, **stale/redundant configs or rules to prune**, and **friction points to fix**. Never run automatically — user-invoked only.

## Step 1: Lock Scope Before Scanning

Confirm the audit scope (from the user's prompt, or ask in one concise message if unspecified):

1. **Scope**:
   - **Global**: `~/.local/share/chezmoi` (global skills, `AGENTS.md`, harness configs, bootstrap/scripts), `~/.agents/host.md`, and memory repos (`WorkNotes`, `Notes`).
   - **Project**: current git repo's local `AGENTS.md` / `CLAUDE.md`, project skills, project knowledge base (e.g., `grill-with-docs` ADRs/glossary), and project scripts — strictly isolated from global rules.
2. **Time window**: default last 7–14 days of git history and local agent sessions (`~/.claude/history.jsonl`, `~/.codex/history.jsonl`, `~/.gemini/antigravity-cli/history.jsonl`).
3. **External web check** (optional, off by default): only run if the user explicitly asks AND specifies a bounded topic list (e.g., "check releases for weavon, claude-code, neovim"). Never do open-ended web browsing.

## Step 2: Adversarial Evidence Collection

Adopt a **skeptical** stance: assume every existing rule, skill, and script has sediment until proven useful. Inspect read-only:

- Recent git commits and diffs in the scoped repo(s).
- Recent session history / recurring prompts / repeated manual corrections.
- Current skills, configs, and scripts: look for overlap, dead paths, version drift, or workarounds for bugs that no longer exist.
- Chezmoi `remove_*` placeholders (including retired skill removals): check `git log -1 --format=%ci` and flag any older than 3 months for cleanup once active machines have synced.
- If bounded external check was requested: verify latest versions / breaking changes / new capabilities strictly within the named topics.

## Step 3: Classify Every Finding by Boundary

Never blur boundaries. Tag every finding with **both** axes — if ambiguous, mark `CONFIRM` and ask the user instead of guessing:

| Axis | Options |
| --- | --- |
| **Ownership** | `Global (chezmoi)` vs `Project (this repo)` vs `Host-local (~/.agents/host.md)` |
| **Git tracking** | `Commit to git` vs `Local-only / untracked` (secrets, machine quirks, host paths) |

Rule of thumb:
- Friction specific to one codebase's architecture/domain → **Project** (project knowledge base / ADR / repo `AGENTS.md`), never global.
- Machine-specific paths, proxies, OS/WSL quirks → **Host-local** (`~/.agents/host.md`, untracked).
- Cross-project reusable workflow, skill, or harness config → **Global** (chezmoi).

## Step 4: Output Ranked Action List (Read-Only by Default)

Produce a concise report grouped into:
1. **Capture** — repeated manual workflows worth turning into a script, skill, or doc.
2. **Prune / Update** — stale rules, redundant skills, outdated tool configs or versions.
3. **Friction** — recurring errors/corrections with concrete root cause and target home.
4. **External Updates** *(only if bounded web check was requested)* — concrete version/method shifts with links.

Each item states: **evidence** (commit/session/file), **boundary tag** (`Ownership` + `Git tracking`), and **proposed action**.

## Step 5: Handoff / Inbox

Do **not** mutate configs, skills, or repos during the audit. Ask the user which items to:
- record into `~/WorkNotes/inbox.md` (or project backlog) — treat `inbox.md` as an active todo list: keep unfinished items, and remove each item once completed,
- dispatch for implementation right now, or
- drop.
