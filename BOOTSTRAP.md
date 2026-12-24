# Machine Bootstrap Checklist

> Declarative fresh-machine setup list — no `run_once_` scripts.
> After `chezmoi init --apply`, an agent reads this checklist and installs items for the current environment (`macos`, `linux-server`, `windows`, `windows-wsl`).
> Trim or annotate items directly here as preferences evolve.

## 1. Package Managers & Dotfiles Core

| Tool | macOS | Linux Server / WSL | Windows | Preferred Source |
| --- | --- | --- | --- | --- |
| Package manager | `brew` | `brew` (linuxbrew) + system `apt`/`dnf` | `scoop` + `winget` | Official install script (`scripts/env_init/executable_auto-install-homebrew.sh`, `irm get.scoop.sh \| iex`) |
| `chezmoi` | `brew` | `brew` or `~/.local/bin` release | `scoop` | Package manager / official release |
| `git` | Xcode CLT / `brew` | system / `brew` | `scoop` | Package manager |
| Shell & terminal | `zsh` (built-in) | `zsh` (system) | `pwsh` + Windows Terminal (`winget`) | System / `winget` |

## 2. C++ Toolchain

| Tool | macOS | Linux Server / WSL | Windows | Preferred Source |
| --- | --- | --- | --- | --- |
| Compiler (`clang` / `gcc`) | Xcode CLT / `brew install llvm` | system `gcc`/`clang` or `scripts/env_init/executable_auto-install-clang.sh` | MSYS2 UCRT64 (`scripts/env_init/bootstrap-ucrt64.sh`) or VS Build Tools | System / official |
| `cmake`, `ninja` | `brew` | `brew` / system | `scoop` | Package manager |
| `clangd`, `clang-format` | `llvm` (`brew`) | `llvm` / system | `llvm` (`scoop` / MSYS2) | Package manager |
| `ccache`, `universal-ctags` | `brew` | `brew` / system | `scoop` (optional) | Package manager |
| `xmake` *(optional)* | `brew` | `brew` / official script | `scoop` | Package manager / official |

## 3. Python & Runtimes

| Tool | Preferred Source (all platforms) | Notes |
| --- | --- | --- |
| `uv` | Official installer (`curl -LsSf https://astral.sh/uv/install.sh \| sh`) or `brew` / `scoop` | Primary Python & tool manager |
| `python3` | `uv python install` (fallback: `brew` / `scoop`) | Avoid polluting system Python |
| `ruff` | `uv tool install ruff` | Lint & format |
| `node` / `npm` | `brew` / `scoop` / `fnm` | Required for MCP servers, `tclaude`, `tcodex` |
| `rustup` *(optional)* | Official installer (`rustup.rs`) | Only when building Rust crates |

## 4. Daily CLI, Editor & Docs

| Tool | macOS / Linux / WSL | Windows | Preferred Source |
| --- | --- | --- | --- |
| `neovim` (`nvim.mini`) | `brew` or GitHub release → `~/.local/bin` | `scoop` | Package manager / release |
| `tree-sitter-cli` | `brew` / `cargo` | `scoop` | Package manager |
| `ripgrep`, `fd`, `fzf`, `bat`, `lsd`, `zoxide`, `jq` | `brew` | `scoop` | Package manager |
| `lazygit`, `git-delta`, `gh`, `starship` | `brew` | `scoop` | Package manager |
| `tmux` | `brew` / system | *(Unix / WSL only)* | Package manager |
| `typst` | `brew` | `scoop` | Package manager |
| `weavon` | GitHub release → `~/.local/bin/weavon` | `scoop` (`weavon` bucket) | Release binary (zero LaTeX) |
| `sculta` *(optional)* | GitHub release → `~/.local/bin/sculta` (Linux musl) or `cargo install --git https://github.com/wrong-nebula/sculta` | `cargo install --git https://github.com/wrong-nebula/sculta` | Native CLI for headless 3D modeling |

## 5. Secrets & Credentials

- **Target direction**: **1Password CLI (`op`)** (`brew install --cask 1password-cli` / `winget install AgileBits.1Password`) as the default secret provider when `.zshenv` / `.zprofile` / local env has no explicit value.
- **Legacy / fallback**: `age` (`~/.config/chezmoi/age.key`) for existing `.age` encrypted dotfiles.

## 6. AI Harnesses & Optional Gateway

| Item | Scope | Preferred Source |
| --- | --- | --- |
| Claude Code (`claude`) | All | Official installer (`claude.ai/install.sh` / `.ps1`) |
| Antigravity CLI (`agy`) | All | Official installer → `~/.local/bin/agy` |
| Codex (`codex`) | All | Official installer / `brew` |
| `tclaude`, `tcodex`, `wecom-cli` | **Work only** | Internal npm registry (`@tencent/tclaude`, `@tencent/tcodex`, `@wecom/cli`) |
| **Magpie gateway** *(optional)* | **Work**: point to devcloud (`~/.local/scripts/magpie-claude-setup --gateway-url http://ink.devcloud.woa.com:3425`) or run locally via `~/.local/share/docker-services/magpie/README.md`.<br>**Personal**: not required by default (uses DeepSeek API, Codex subscription, or AGY directly). | `~/.local/scripts/magpie-claude-setup`, `~/.local/share/docker-services/magpie/` |

## 7. Post-Install Machine Steps

1. Record each verified checkout in `~/.agents/host.md`, including defaults.
   Use the registry name, e.g. `- Notes: ~/Documents/Notes`. This local file
   also holds gateways and machine quirks.
   If upgrading from the old table, copy any nonempty **Actual path** values
   there before applying the update.
2. Register shared repos in `dot_agents/reference/repo-router.md.tmpl`. Each
   harness reads the same short index from `dot_agents/AGENTS.md`. Agents read
   the registry and local notes on demand.
3. On Windows WSL: run `dot_local/scripts/executable_setup-wsl-ssh.ps1` / `executable_start-wsl-sshd.sh` per `dot_agents/skills/exact_remote/references/wsl-ssh.md`.
