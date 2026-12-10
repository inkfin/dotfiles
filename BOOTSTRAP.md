# Machine Bootstrap Routing

> Entry point for setting up a fresh machine right after `chezmoi init --apply`.
> Inspect the referenced scripts directly before running — this file only routes.

## By Environment

| Environment | Packages & Base Setup | Extra References |
| --- | --- | --- |
| `macos` | `.run_once_install-packages.sh`, `scripts/env_init/executable_macos_setup.sh`, `scripts/env_init/executable_auto-install-homebrew.sh` | `README.md` |
| `linux-server` | `.run_once_install-packages.sh`, `scripts/env_init/executable_auto-install-*.sh` | `AGENTS.md` (Profiles: `server-work` / `server-personal`) |
| `windows` | `README.md` (Scoop pre-install), `run_once_install-packages.ps1`, `scripts/env_init/bootstrap-ucrt64.sh` | `dot_agents/skills/exact_remote/references/wsl-ssh.md` |
| `windows-wsl` | Linux scripts above + Windows interop | `dot_local/scripts/executable_setup-wsl-ssh.ps1`, `dot_local/scripts/executable_start-wsl-sshd.sh` |

## Harness & Memory Setup

- **Claude Code + Magpie gateway** (local or remote): `dot_local/scripts/executable_magpie-claude-setup` (`~/.local/scripts/magpie-claude-setup --help`)
- **Host context**: fill in `~/.agents/host.md` (created once by `dot_agents/create_host.md.tmpl`)
- **Memory repos**: clone `WorkNotes` and `Notes` per `~/.agents/AGENTS.md` if not present locally
