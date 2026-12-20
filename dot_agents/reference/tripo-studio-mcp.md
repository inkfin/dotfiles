# Tripo Studio MCP

This is a reference to the local Tripo integration. Keep the plugin skill local
and use this file as the chezmoi-managed setup pointer. Do not copy the plugin's
skill files into chezmoi.

## Ownership and locations

- Local instruction skill: `~/.codex/skills/tripo-studio-mcp/SKILL.md`
- MCP connector: the `mcp__tripo` tool namespace exposed by Codex
- Global routing skill: `~/.agents/skills/reference-driven-anime-asset-pipeline/SKILL.md`
- Current observed local skill release: `0.1.15`

The Tripo instruction skill and MCP connector are managed by the Codex plugin
or skill manager. Their version can change independently from this chezmoi
repository. Read the installed `SKILL.md` and its relevant references before
using the connector.

## When to use it

Use Tripo when a task has a complete turnaround or four-view reference and
needs a fast reference-matched body, clothing, footwear, segmentation, edit,
rig, animation, or exported model. Use the routing skill first when the task
could instead require local Blender control or a mesh-only audit.

## Configuration and recovery checklist

1. Confirm that `~/.codex/skills/tripo-studio-mcp/SKILL.md` exists and record
   its installed version.
2. Confirm that the `mcp__tripo` tools are available in the current session.
3. Read the Tripo skill and only the relevant workflow references. Four-view
   modeling uses the multiview workflow. Local transfers and Blender imports
   use the delivery workflow. Credit or plan questions use the credit rules.
4. Keep credentials, signed URLs, task exports, and private reference images
   out of this repository and out of shared documentation.
5. For a character rebuild, keep one canonical runtime asset and run the
   project fit, turntable, and independent-review checks after export.

## If the local skill is missing

Use the plugin or skill manager to install or update `tripo-studio-mcp`. Do not
recreate the plugin skill in `~/.agents/skills`, and do not edit the cached
plugin copy as a persistent fix. Update this reference only when the install
path, connector name, or routing contract changes.
