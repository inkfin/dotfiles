# Tripo Studio MCP setup reference

This file is a portable setup reference for agents. It records where to find
the official installation instructions and how to connect Tripo Studio MCP on
a new machine. It does not vendor the plugin, copy a local skill, or record a
machine-specific path or installed version.

## Official sources

- [Official installation guide](https://github.com/Tripo-Developer/Tripo-Studio-MCP/blob/main/INSTALL.md)
- [Tripo Studio MCP setup guide](https://www.tripo3d.ai/help/mcp/getting-started-with-tripo-studio-mcp)
- [Tripo MCP and CLI documentation](https://developers.tripo3d.ai/en/mcp)
- Official skill and plugin source `https://github.com/Tripo-Developer/Tripo-Studio-MCP`

## Connection defaults

- Hosted MCP endpoint `https://msapi.tripo3d.ai/mcp`
- Transport Streamable HTTP
- Authentication OAuth with Dynamic Client Registration
- No API key, fixed client ID, or fixed callback port is required by the current hosted setup

## Installation decision

Choose one installation route for a client. Do not install the same Tripo skill
through both a native plugin and the Skills CLI in one client, because duplicate
skill entries can cause ambiguous routing.

### Skills CLI

Requires the Node.js version stated in the official installation guide.

```bash
npx skills add Tripo-Developer/Tripo-Studio-MCP --skill tripo-studio-mcp
```

Add the client selector from the official guide when needed. Add `-g` for a
user-wide install or omit it for a project-scoped install.

### Codex

Use the native plugin route from the official guide:

```bash
codex plugin marketplace add Tripo-Developer/Tripo-Studio-MCP
codex plugin add tripo-studio-mcp@tripo-studio
```

Then connect the hosted MCP server and finish the browser authorization:

```bash
codex mcp add tripo --url https://msapi.tripo3d.ai/mcp
```

Open a new session after authorization. If an existing connection has old
static OAuth flags, remove and recreate it according to the official guide.

### Claude Code

Use the native plugin route or the hosted MCP route from the official guide.
The hosted route is:

```bash
claude mcp add --transport http --scope user tripo https://msapi.tripo3d.ai/mcp
claude mcp login tripo
```

### OpenCode or another MCP client

Use the client's plugin or skill installer when it supports the official GitHub
skill. Otherwise add a remote MCP server with the connection defaults above.
The client must support Streamable HTTP and OAuth Dynamic Client Registration.
Follow that client's own configuration schema instead of copying a Codex or
Claude configuration file.

## Verification

1. Start a new agent session after installing or updating the skill.
2. Confirm that the Tripo tools are visible to the agent.
3. Ask for a read-only connection check, such as listing up to two recent tasks
   or assets. Empty results are valid when the account is new.
4. For a modeling request, read the installed Tripo skill and only the relevant
   workflow reference before spending credits.

## Update and recovery

- Check for skill updates with the Skills CLI or the client's plugin manager.
- Follow the official installation guide for plugin upgrade and removal commands.
- If the skill is missing, reinstall from the official GitHub source. Do not
  reconstruct the plugin files inside this repository.
- Keep credentials, OAuth tokens, signed download URLs, private reference
  images, and task exports outside this reference and outside Git.

## Modeling workflow handoff

Use the reference-driven anime asset routing skill before invoking Tripo. It
decides whether Tripo, local Blender, mesh validation, or engine integration is
the correct phase. Tripo handles the generation and export operation. The
project's own fit, turntable, and independent-review checks remain required.
