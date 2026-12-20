---
name: reference-driven-anime-asset-pipeline
description: Use when rebuilding or improving a stylized anime game character from reference images and the task includes engine integration, 360-degree evidence, or independent visual review. Route Tripo, Blender, headless mesh checks, and Godot integration by phase. Do not use for isolated props, generic CAD, Tripo-only requests, or ordinary Godot bug fixes.
---

# Reference-Driven Anime Asset Pipeline

Use this skill to coordinate a reference-driven anime character asset from visual contract through engine verification. It is a routing skill. Load only the specialist skill required for the current phase.

## Route the work before editing

1. Read the project `AGENTS.md`, identify the engine, and inspect the current asset and scene paths.
2. Establish a visual contract from a turnaround or four-view reference. Record the canonical facing direction, unit scale, camera, silhouette, clothing layers, footwear shape, and approved head or face assets.
3. Choose one modeling route.
   - Use `tripo-studio-mcp` when a four-view reference exists, cloud generation is available for the task, and the goal is a fast reference-matched body, clothing, or footwear base.
   - Use `blender-image-to-3d` when the asset must be locally editable, needs controlled topology, materials, rigging, animation, or a local-only workflow. Read its phase gates and relevant references before modeling.
   - Use `3d-modeling` when the task is a hard-surface or small prop, a procedural mesh, or a mesh-level audit such as normals, non-manifold geometry, contact, or GLB export checks. Do not use it as the default full-body anime generator.
4. Preserve already-approved character parts when they are visually better than a replacement. A generated body should not replace an approved head without a direct comparison and explicit acceptance.

## Integration invariants

- Keep one canonical runtime asset path for the character. Do not load an old body, a replacement clothing body, and separate shoes together unless a fit test explicitly proves that layering is intended.
- Verify transforms, bounding boxes, foot contact, floor or plinth height, scale, facing, and material assignment in the engine. A successful import and a front screenshot do not establish fit.
- Treat chest and body proportions as a silhouette problem. Do not apply blind body-slider multipliers when they can break garment continuity or expose gaps.
- Keep segmented-model experiments outside the main scene until duplicate bodies, seams, and attachment transforms have passed review.

## Skill ownership

- This routing skill, `3d-modeling`, and `blender-image-to-3d` are managed in the chezmoi global source and deployed under `~/.agents/skills`.
- `tripo-studio-mcp` is managed by the Codex Tripo MCP or plugin installation under `~/.codex/skills`. Read the installed version before using it, and do not copy or edit it through the chezmoi skill tree.
- The two trees are complementary. The routing skill decides when Tripo is appropriate, while `tripo-studio-mcp` provides the Tripo-specific tool instructions and schemas.

## Evidence and review

- Produce fixed-angle 2D evidence and a full turntable. Include rear-oblique angles and the pitch extremes that can reveal neck, collar, footwear, or garment failures.
- Use a review manifest with `self_review=false` when independent review is requested. Automated tests establish file integrity and coverage. They do not replace visual review.
- Compress review images before uploading when the user has a narrow upload link. Preserve a lossless local master and a small review package.
- Do not claim commercial readiness from a single render. Report missing external scores, untested gameplay paths, or non-editable integrated meshes.

## Read only the relevant reference

- Read `references/routing-and-acceptance.md` when selecting a modeling route, planning evidence, or diagnosing a failed fit.
- Read the specialist skill named by the route before invoking its tools.
