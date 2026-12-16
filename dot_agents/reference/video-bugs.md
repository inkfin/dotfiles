# Video bug analysis in Codex

For a supplied video, delegate bug localization, visual regression checks and
before/after comparisons to `venus_vlm` from the main thread. Include the video
path or storage reference and any requested behavior, model or time range.
Wait for the findings and synthesize them with the main session's model.

If delegation is unavailable or you are the assigned subagent, use the
`venus-video` MCP tool directly. Do not delegate again.
