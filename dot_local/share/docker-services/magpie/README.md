# Magpie Service (Docker Compose)

Local LLM gateway (`:3425`) and Web UI (`:3430`) deployed for `work` / `server-work` profiles.

## File Layout

- **Blueprint (managed by chezmoi)**: `~/.local/share/docker-services/magpie/`
  - `compose.yaml` — base service definition
  - `.env.example` — environment template
  - `compose.override.example.yaml` — optional devcloud extra mounts (plugin, host `codex` binary)
- **Runtime state & secrets (machine-local, untracked)**: `~/.local/share/magpie/`
  - `.env` — `MAGPIE_WEB_KEY`, `MAGPIE_WEB_URL`, etc. (`chmod 600`)
  - `compose.override.yaml` — optional host-specific volume mounts
  - `config/` — persistent Magpie configuration

## First-Time Setup

```sh
mkdir -p ~/.local/share/magpie/config
chmod 700 ~/.local/share/magpie

cp ~/.local/share/docker-services/magpie/.env.example ~/.local/share/magpie/.env
chmod 600 ~/.local/share/magpie/.env
# Edit ~/.local/share/magpie/.env and set MAGPIE_WEB_KEY (and MAGPIE_WEB_URL on devcloud)

# Optional on devcloud (for plugin + host codex binary mounts):
git clone git@git.woa.com:vinkyli/magpie-tencent-plugin.git /data/workspace/toolings/magpie-tencent-plugin
cp ~/.local/share/docker-services/magpie/compose.override.example.yaml ~/.local/share/magpie/compose.override.yaml
```

## Operations

Start or recreate with the base blueprint only:

```sh
docker compose \
  -f ~/.local/share/docker-services/magpie/compose.yaml \
  --env-file ~/.local/share/magpie/.env \
  up -d
```

Start or recreate on devcloud (with `compose.override.yaml`):

```sh
docker compose \
  -f ~/.local/share/docker-services/magpie/compose.yaml \
  -f ~/.local/share/magpie/compose.override.yaml \
  --env-file ~/.local/share/magpie/.env \
  up -d
```

Other common commands:

```sh
# Pull a newer image and recreate
docker compose -f ~/.local/share/docker-services/magpie/compose.yaml --env-file ~/.local/share/magpie/.env pull
docker compose -f ~/.local/share/docker-services/magpie/compose.yaml -f ~/.local/share/magpie/compose.override.yaml --env-file ~/.local/share/magpie/.env up -d

# Run Magpie CLI inside the container
docker exec magpie magpie --help

# Sync Claude Code settings against this gateway
~/.local/scripts/magpie-claude-setup
```

## Plugins

Plugins are registered inside the running container (persisted in `~/.local/share/magpie/config/magpie/plugins.json`). After starting the container on a fresh machine, install the plugins below and sign in via Web UI or `magpie plugin login`:

```sh
# Community plugins
docker exec magpie magpie plugin add @magpie-community/opencode-agy-cli-auth@latest
docker exec magpie magpie plugin add @magpie-community/opencode-cursor-auth@latest

# Internal plugin (devcloud / work, mounted via compose.override.yaml)
# Upstream: git@git.woa.com:vinkyli/magpie-tencent-plugin.git (use upstream `main` branch)
docker exec magpie magpie plugin add /opt/magpie-tencent-plugin

# Verify installed plugins & sign-in status
docker exec magpie magpie plugin list
```
