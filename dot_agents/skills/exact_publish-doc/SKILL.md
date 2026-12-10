---
name: publish-doc
description: Export a polished, shareable PDF or standalone HTML document (zero LaTeX) using Academic or Minimal typography presets.
disable-model-invocation: true
---

Produce a clean, shareable **PDF** or **standalone HTML** document without LaTeX. Companion to [`writing-for-humans`](../writing-for-humans/SKILL.md): apply the same human-clarity bar (undergraduate-accessible, jargon unpacked on first use, diagrams/tables over dense prose) with publication-grade typography.

## 1. Choose Format & Preset

- **User-specified format always wins** (`pdf`, `html`, or `both`).
- **When format is unspecified**:
  - Serious study, paper notes, or long-form archival → **PDF** (`academic` preset).
  - Quick sharing, team review, or iterative/visual doc → **Standalone HTML** (`minimal` preset).
- **Presets** (read only the one you use):
  - `academic` → [`presets/academic.typ`](presets/academic.typ) (warm-paper CJK book/academic look: serif body, sans headings, three-line tables, running header/footer, footnotes).
  - `minimal` → [`presets/minimal.html`](presets/minimal.html) (clean Notion/Minimal web look: generous whitespace, subtle borders, pill metadata, crisp `@media print` A4 rules).

## 2. Build Pipeline (Zero LaTeX)

### Track A — PDF (`academic` default)

Pick the best available engine on this host (check with `command -v` / `which`):

1. **Weavon + Typst** *(preferred)*:
   `weavon input.md -t typst --template=<skill_dir>/presets/academic.typ -o out.typ && typst compile out.typ out.pdf`
   *(or `pandoc` in place of `weavon` if only `pandoc` + `typst` are installed).*
2. **Weavon embedded PDF** *(zero extra deps)*:
   `weavon input.md --pdf-engine=embedded -o out.pdf`
3. **HTML → Headless Chrome PDF** *(fallback when neither `weavon` nor `typst` is installed)*:
   Render with `presets/minimal.html` (or academic print CSS) and export via Chrome `--headless=new --print-to-pdf=out.pdf --no-pdf-header-footer`.

### Track B — Standalone HTML (`minimal` default)

1. Start from [`presets/minimal.html`](presets/minimal.html).
2. Inline all CSS and SVG diagrams so the output is a **single self-contained `.html` file** that opens cleanly offline.
3. Preserve `@media print` rules so the recipient can also print/save to A4 PDF cleanly.

## 3. Visual & Content Checklist

Before handing off the file:
1. **Diagrams**: use inline SVG (or rendered diagram images for PDF) for architectures, flows, and comparisons; keep labels concise and unclipped.
2. **CJK + Latin typography**: never leave raw Markdown tables or walls of text; ensure monospace code blocks wrap cleanly without overflowing A4 width.
3. **Verify output**: confirm the output file exists, is non-empty, and (when Chrome or a PDF viewer/tool is available) visually spot-check the first page for clipping or broken fonts.
