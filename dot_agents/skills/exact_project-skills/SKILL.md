---
name: project-skills
description: Offer project-local skill templates when starting game development, iterating on gameplay or refining 3D game assets. Also use for explicit project skill setup.
---

# Project skills

1. Confirm the task is project work from the request or files such as project.godot, a .uproject or an asset pipeline. Skip offers for research, unrelated maintenance and isolated questions. Check project instructions and existing skills first. Use an equivalent local skill directly.
2. Read only the matching entries in `~/.local/share/project-skills/INDEX.md`. For missing workflows, ask once in the user's language which suggested templates to copy and adapt, naming the project, destination and benefit. Include a skip option. An explicit request to install specific templates counts as consent. Never infer consent from silence. If declined, continue the original task without installing or repeatedly asking.
3. Copy only approved directories from the catalog into the confirmed project root. Use the project's skill layout, otherwise use `.agents/skills` for Codex or `.claude/skills` for Claude Code. For both, prefer one project copy with a relative link following repo conventions. Avoid writes through links outside the project. Never link back to the global templates.
4. For example, from the project root, substitute the selected catalog path and destination. Existing destinations fail closed. For updates compare first and preserve local edits.

```sh
src="$HOME/.local/share/project-skills/game-dev/game-playtest"
dst=".agents/skills/game-playtest"
python3 -c 'import shutil,sys; shutil.copytree(*sys.argv[1:])' "$src" "$dst"
```

5. Adapt the local copy using verified project paths, launch commands, constraints and acceptance checks from the category index and project. Remove irrelevant engine branches. Check links and run an available smoke test. Read the copy directly for this session. Report changes and unverified steps. Installation does not authorize adding dependencies, connecting services or spending credits.
