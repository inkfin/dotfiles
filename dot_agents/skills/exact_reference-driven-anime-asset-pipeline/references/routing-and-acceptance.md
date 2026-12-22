# Routing and acceptance

## Route matrix

| Request shape | Primary skill | Supporting work | Avoid |
| --- | --- | --- | --- |
| Reference-matched anime body, clothing, or shoes from a complete turnaround | `tripo-studio-mcp` | Godot fit audit, fixed-angle review | Starting from a single front image when the user expects 360-degree consistency |
| Locally editable character with controlled topology, materials, rigging, or animation | `blender-image-to-3d` | `3d-modeling` for mesh checks, Godot round-trip | Treating a quick cloud export as the final editable master |
| Small accessory, hard-surface prop, procedural part, or topology/export audit | `3d-modeling` | Blender or Godot only when needed | Using it as a general anime character generator |
| Imported asset, transform, scene layering, collision, or runtime behavior | Project-specific Godot scripts and tests | The chosen modeling skill for source fixes | Rebuilding geometry before checking the scene and transforms |
| Fixed-angle evidence, turntable, external review package, or upload compression | Review/render scripts and the project's independent-review workflow | Modeling skill only for a source correction | Calling a viewport glance an independent review |

## Minimum acceptance gates

### Reference gate

- Have a front, side, back, and at least one oblique reference, or state why a view is unavailable.
- Record the canonical facing direction, unit convention, camera, and the parts that are already approved.
- Compare silhouettes before adding material or small details.

### Geometry gate

- Confirm mesh statistics, normals, non-manifold status, transforms, and export format.
- Check the feet against the actual floor or plinth height in engine coordinates.
- Check that the active runtime scene contains one intended body and one intended clothing or footwear solution.

### Visual gate

- Render fixed angles plus a 36- or 72-frame turntable.
- Inspect side, rear-oblique, back, and pitch-extreme views.
- Review clothing boundaries, collar and neck transitions, shoe contact, hair silhouette, and duplicate geometry.

### Review gate

- Keep local masters at full quality.
- Create a compressed upload package with the user's bandwidth limit in mind.
- Record the reviewer status and any missing external score. `self_review=false` means the assistant is not the independent reviewer.

## Known failure patterns

- A shoe can be correctly imported and still look sunk when its outsole minimum Y is below the platform top. Measure both values.
- Blind chest scaling can break the garment shell and expose the torso. Match the reference silhouette through the clothing or body asset, then verify oblique angles.
- Segmentation can return a duplicate or incomplete body. Do not combine segmented output with the source body until duplicate geometry and attachment transforms are checked.
- A dense integrated mesh can pass visual review while remaining difficult to edit part by part. State that limitation in the handoff.
