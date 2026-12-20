---
name: 3d-modeling
description: >-
  Use for headless procedural 3D modeling, hard-surface or small props, and
  mesh or export audits such as normals, non-manifold checks, and GLB output.
  Use headless Blender when the project requires it or the task exceeds Sculta.
  Do not use as the default full-body anime character generator when a
  reference-driven Tripo or Blender image-to-3D workflow is the better route.
---

# 3D Modeling (Headless)

Generate watertight 3D models, previews, and blueprints without a GUI.

## 1. Engine Selection

Check in this exact order:

1. **Use Blender (`blender --background --python <script.py>`)** if ANY of the following holds:
   - The user explicitly asks for Blender or `.blend` native authoring.
   - The project requires Blender (existing `.blend` assets, `bpy` scripts, or repo docs specifying Blender).
   - `blender` is already installed on this machine (`command -v blender`).
   - The task exceeds Sculta's scope: organic sculpting, rigging/armatures, keyframe animation, Cycles/EEVEE photorealistic rendering, shader node graphs, image texture loading, scripts exceeding Sculta's hard limits (~4,096 statements / 512 cut positions), or complex geometry that repeatedly fails Sculta's strict boolean checks.
   - *If Blender is required but not installed*, do not silently install a ~950 MB Blender stack — explain why Sculta cannot handle the task and ask the user how to proceed.

2. **Otherwise, use Sculta native CLI (`sculta`)** *(default)*:
   - Lightweight (~1.7 MB binary, ~6–14 MB RAM, zero GPU), ideal for parametric hard-surface parts, brackets, enclosures, gears, threads, lofts, simple props, and 3D-printable meshes.
   - Prefer the native binary (`command -v sculta`). Note: pre-rename v0.4.6 release tarballs may unpack as `forma`; symlink to `~/.local/bin/sculta`.
   - If `sculta` is missing: install from `wrong-nebula/sculta` GitHub Releases (Linux musl static binary → `~/.local/bin/sculta`) or build via `cargo install --git https://github.com/wrong-nebula/sculta`. Use `npx -y sculta-3d` (WASM) only as a last-resort fallback when native install is unavailable.

## 2. Track A — Sculta Native CLI (Default)

### Discover exact syntax on demand

Do not guess unfamiliar operations — query the binary directly:

```bash
sculta spec                     # ~485-token core language reference
sculta spec --topic deform      # topics: deform | curves | uv | remesh | scene
```

### Evaluate, render, and export in one pass

Write a `.sculta` script and run `sculta eval` with `--strict` and `--scene`:

```bash
sculta eval --strict --scene \
  --out model.glb \
  --render preview.png --view quad \
  --draw blueprint.svg \
  model.sculta
```

- `--out`: `.glb`, `.stl`, `.obj`, `.3mf`, `.step` (analytic AP214 with planar fallback), `.blend` (requires local Blender bridge). Pass one `--out` per invocation (run `sculta eval` once per extra format).
- `--render`: zero-GPU PNG preview; `--view quad|front|back|right|left|top|iso`.
- `--draw`: dimensioned SVG technical blueprint.
- `sculta lint --json model.sculta`: pairwise contact/interference check (`INTERSECTING`, `CONTACT`, `NEAR_GAP`, `DISJOINT`).

### Sculta-Pipe Rules & Gotchas

- **Multi-part output**: always pass `--scene`, or only the last-modified part is exported. Never boolean-`add` separate parts just to preview or export them together.
- **Units & coordinates**: Z-up, primitives centered at origin, default unit is meters. Put `units("mm")` on line 1 (or pass `--unit mm`) for mechanical / 3D-printable parts. `z0=` overrides the Z component of `at=`.
- **Semantic selectors only**: use `vertical`, `top_rim`, `bottom_rim`, `outer_rim`, `sharp`, `all` (edges) and `top`, `bottom`, `sides`, `all` (faces) — never guess integer edge/face indices.
- **Feature order**: apply `bevel(vertical, w)` *before* `shell(t)`; model functional/mating features before cosmetic bevels; use higher `segs` (e.g. `segs=64`) on 3D-printed bores.
- **Clean booleans**: make through-cutters taller than the target to avoid coplanar grazing; overlap joined solids by ~0.02 units instead of kissing faces; batch repeated holes with `cut(b, at=[...])` or a comprehension instead of chaining `cut` calls.
- **Helpers & cleanup**: prefix throwaway helpers with `_` (excluded from scene) or call `del("name")` before export.
- **Strict verification**: never deliver a mesh with `WT!=ok` or `NM>0`. If valid geometry hits boolean failures or hard limits, escalate to Blender.

## 3. Track B — Headless Blender

Run scripts without a GUI:

```bash
blender --background --python build.py
```

- Start from a clean scene (`bpy.ops.wm.read_factory_settings(use_empty=True)`).
- Set explicit scene units (`scene.unit_settings.system` and `scale_length`).
- Apply transforms (`bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)`) and recalculate normals before export.
- Verify mesh stats (vertex/face count, non-manifold edges via `bmesh`) in Python before exporting (`.glb`, `.stl`, `.obj`, `.blend`).
- When a preview image is helpful, render a quick Workbench/EEVEE PNG from an isometric camera.

## 4. Delivery Checklist

1. Confirm all requested output files exist and are non-empty.
2. Visually inspect the rendered preview PNG (when image viewing is available) to catch inverted parts, clipping, or wrong proportions.
3. For 3D-printable exports (`.stl`/`.3mf`), state the units (`mm`) and note if complex booleans should be double-checked in a slicer.
