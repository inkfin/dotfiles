---
name: game-asset-iteration
description: Generate or refine a game model through Tripo or Blender, compare revisions, test deformation and verify exported assets in Godot or Unreal. Use for character and prop optimization, not general gameplay tuning.
---

# Iterate on a game asset

1. Identify the reference, target engine, gameplay camera distance, scale, intended motion and project budgets. Preserve the original and the last approved revision. For existing assets start with an audit. For new assets use consistent views and a neutral pose. If using Tripo, check live tool schemas and cost, record task IDs, and recover pending tasks before retrying. Stay within authorized uploads and spending.
2. Capture a baseline in Blender. Lock camera, lens, lighting, pose and framing across revisions. Render front, side, back, three-quarter and gameplay-distance views. Include silhouette and wireframe. Record evaluated triangles per LOD, material slots, texture dimensions, transforms and bounds. Inspect normals, UVs, seams and relevant rig data. Judge intentional overlaps and open surfaces against the design.
3. Pick one defect with visible evidence. Regenerate only for fundamental shape errors. Repair local geometry and materials locally. For dense meshes retain a high-resolution source, simplify a copy, preserve outline and joint loops, then check UVs and rebake affected maps. Compare identical views before accepting a lower cost. Profile in engine before claiming a frame-time gain.
4. For characters finalize major topology before binding. If topology changed on a rigged mesh, transfer or rebuild weights and retest. Check missing weights, influence limits, rest pose, root motion and scale. Inspect shoulders, elbows, knees and clothing in extreme poses and during idle, walk, turn and crouch. Compare planted foot drift against world motion. For props test pivot, collision and attachment instead.
5. Export using project conventions, typically GLB for Godot or FBX for Unreal. Reimport into an empty scene to check dimensions, axes, materials, bones and clips. Then test in the target engine with the same camera and input route. For humanoids inspect Godot BoneMap or Unreal IK Rig and Retargeter as appropriate. If deformation is correct in Blender but wrong in engine, inspect import and animation settings before editing the mesh.
6. Keep the candidate only if the targeted defect improves without unacceptable visual or runtime regressions. Otherwise retain the previous best and change the hypothesis. Stop at acceptance, exhausted budget or a blocked check. Label engine verification pending if unavailable.

Save alongside the project's review outputs, outside the library:

`revision | source/task ID | target and budget | defect | edit | matched views | metrics delta | pose/clip | engine result | decision`

Example: if a lighter jacket clips only on crouch, compare the same crouch frame on both meshes, inspect lost loops and weights near the hip, repair the affected area and retest crouch plus walking. Hand off the accepted export, import settings and reproducible test scene to gameplay testing.
