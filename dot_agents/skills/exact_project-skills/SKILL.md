---
name: project-skills
description: Offer project-local skill templates when starting game development, iterating on gameplay or modeling in Blender. Also use for explicit project skill setup.
---

# Project skills

1. Confirm the task is project work from the request or files such as project.godot, a .uproject or an asset pipeline. Skip offers for research, unrelated maintenance and isolated questions. Check project instructions and existing skills first. Use equivalent project skills directly. Global availability does not count as team installation.
2. Read only the matching entries in `~/.local/share/project-skills/INDEX.md`. For a Blender or detailed asset project include the full blender-image-to-3d snapshot alongside game-asset-iteration in the same offer, even if Blender is already available globally. For an identified engine consult the category's upstream guide and offer only relevant extras. For missing workflows, ask once in the user's language which suggested templates to copy and adapt, naming the project, destination and benefit. Include a skip option. An explicit request to install specific templates counts as consent. Never infer consent from silence. If declined, continue the original task without installing or repeatedly asking.
3. From the confirmed project root, copy approved bundled skills one at a time. Use the project's layout. Choose `--client codex` for .agents/skills, `--client claude` for .claude/skills, or `--client both` for two real copies in a shared checkout. If one exists, compare and install only the missing client. Preserve existing customizations. Never link to a personal directory.
4. Replace the example name and client below. Use the OS running the agent and its home directory. Windows and WSL have separate homes. For external engine packages follow the catalog's upstream guide.

```sh
# macOS, Linux, WSL
python3 "$HOME/.local/scripts/project-skill-copy" game-playtest --client both
```

```powershell
# Native Windows with Python 3
python "$HOME/.local/scripts/project-skill-copy" game-playtest --client both
```

5. Keep third-party packages intact with their licenses. Adapt the first-party workflow using verified project paths, launch commands, constraints and acceptance checks from the category index and project. Remove irrelevant engine branches. Keep dual copies in sync after adapting them. Check that project files are not ignored by Git and links resolve inside the checkout. Run an available smoke test. Include the copies in the project change for teammates and distinguish local files from committed or pushed files. Read the copy directly for this session. Report changes and unverified steps. Installation does not authorize adding dependencies, connecting services or spending credits.
