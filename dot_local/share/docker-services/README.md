# Local Docker Services

Declarative Docker Compose blueprints managed by chezmoi under `~/.local/share/docker-services/<service>/`.

## Convention

Each service directory is self-contained and separates tracked blueprints from machine-local runtime state:

- **Tracked (chezmoi)**: `~/.local/share/docker-services/<service>/` — `README.md`, `compose.yaml`, `.env.example`, optional `Dockerfile` and `compose.override.example.yaml`.
- **Untracked (machine-local)**: `~/.local/share/<service>/` — `.env` (secrets, `chmod 600`), `compose.override.yaml` (host-specific mounts/ports), and persistent data volumes.

## Catalog

| Service | Profile | Ports | Blueprint |
| --- | --- | --- | --- |
| `magpie` | `work`, `server-work` | `3425` (API), `3430` (Web UI) | `magpie/README.md` |
