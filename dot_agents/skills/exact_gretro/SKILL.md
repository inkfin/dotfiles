---
name: gretro
description: "Review project, global chezmoi, and host-local improvements only when the user explicitly invokes gretro."
disable-model-invocation: true
---

The user has asked for a **retrospective**. You are suggesting improvements to the coding agent's **environment** to improve future runs. Stay read-only until the user picks which changes to apply.

## Steps

1. Call the Skill tool with `writing-for-agents` for the style guide to steering files.

2. Read the primary sources for the scope the user specifies — another session's logs, a range of commits/PRs, or global harness configs (`~/.local/share/chezmoi`). If the user doesn't specify a scope, default to the current session.

3. Look for candidates for improvement in these categories.

- **Navigation**: how easy was it for the agent to find the right files? Are there hidden dependencies between files? Would a **navigation pointer** make it easier? _Use when_ the session took a long time to find a piece of information.
- **Automated checks**: are there automated checks that could catch errors the agent made? Linting, typing, tests, filesystem linters? Read the repo's own check command first (its `package.json`/build-tool `lint`/`check` scripts, its CI workflow), so a check that already exists but sits unwired or silently broken is the finding, not a reinvention. A repo with no **guardrail** (no pre-commit hook and no CI job running its lint/typecheck/test command) is itself a finding: an un-linted repo is a standing missed opportunity, not a neutral default. _Use when_ the agent made a mistake an automated check could have caught, or the repo has no guardrail at all.
- **Coding standards**: should the **reviewer agent** be given a new rule to enforce? Should an existing rule be removed or clarified? Classify the violation first: a **mechanical** one (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check, full stop: a custom rule in the repo's own linter, a new pre-commit hook, or a new CI job, whichever the repo's language and existing guardrail make cheapest. Default to building the check over writing the rule. Reserve `CODING_STANDARDS.md` for genuine **judgement calls** (cross-file consistency, "matches the surrounding style," anything no guardrail could ever substitute for). _Use when_ the reviewer agent failed to catch a mistake.
- **Global AGENTS.md**: are there any steering instructions that should be moved to coding standards (or automated checks) instead? _Use when_ the AGENTS.md file is particularly large — in the repo OR the user's global scope (`~/.local/share/chezmoi`).
- **Tool economy**: did the agent make expensive tool calls that could be streamlined? Is there any custom tooling (CLIs, MCPs) that is particularly token-inefficient? _Use when_ the agent made an expensive tool call.
- **No-ops**: look for instructions in steering files, skills, or configs that don't modify the agent's behavior, are stale, or overlap with existing tools. _Use when_ the steering files or harness configs have accumulated sediment.
- **Information access**: look for opportunities to increase the agent's access to information. Teeing dev server logs, readonly access to third-party services. _Use when_ a crucial piece of information was not available to the agent.

4. Tag every candidate with its **ownership boundary** (`Project`, `Global (chezmoi)`, or `Host-local (~/.agents/host.md)`) — if ambiguous, mark `CONFIRM` instead of guessing. Present candidates in order of severity with concrete evidence and the proposed target file/action.

5. Ask the user which items to apply now, record in the appropriate notebook’s `inbox.md` via `~/.agents/reference/repo-router.md`, or drop.

## Reference

### Ownership Boundaries

Never blur where an improvement belongs:

- **Project** (current repo, committed to project git): single-codebase architecture/domain rules, navigation pointers, linters/CI guardrails, `CODING_STANDARDS.md`, project skills, and project docs. Never leak project-specific rules into global config.
- **Global** (`~/.local/share/chezmoi`, committed to dotfiles git): cross-project skills, reusable workflows, global `AGENTS.md`/`CLAUDE.md`, and shared harness configs.
- **Host-local** (`~/.agents/host.md`, untracked / never committed): machine-specific paths, gateways, proxies, OS/WSL quirks, and local service endpoints.

### Implementation vs Review

Remember that all work goes through two stages: implementation and review. The implementation agent has the most **context pressure**. They are responsible for exploration, writing code, and debugging failures.

The review agent has the least context pressure — it receives a diff, so no exploration is needed. It often does not need to write code or debug.

This means that the review agent should be responsible for imposing coding standards, not the implementation agent.

### Files

You have access to several files in the repo:

- `CLAUDE.md`/`AGENTS.md`: these files are pushed to the context window of any agent working in this repo. They should be used incredibly sparingly, usually only for **navigation pointers** to other files.
- `CODING_STANDARDS.md`: this file is read during review, not implementation. Add **navigation pointers** to docs folders if the standards file gets more than 1,000 lines long.
- Docs: use docs as reference files, pointed to by other files. Look for existing docs before writing new ones.
- Skills: use skills for docs (since their description goes into the agent's context window), or for user-invoked commands. Follow the advice in the `writing-for-agents` skill.
