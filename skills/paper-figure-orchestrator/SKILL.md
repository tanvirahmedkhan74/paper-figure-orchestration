---
name: paper-figure-orchestrator
description: Redesign, create, audit, and integrate publication-grade editable draw.io figures and diagrams for academic papers from PDF/Overleaf .tex sources without altering paper prose. Use when asked to upgrade or plan a paper's figures/diagrams, match current-year top-venue visual standards, build final .drawio vector figures, or place and verify them in LaTeX. Do not use for editing paper prose, fixing writing style, or standalone data plotting outside a paper-figure workflow.
metadata:
  short-description: Design, audit & build editable draw.io paper figures
---

# Paper Figure Orchestrator

Produce cohesive, publication-grade, **editable `.drawio`** figures and diagrams for an academic manuscript while keeping paper prose strictly untouched.

## Non-Negotiable Constraints

- **Zero prose edits**: Do not alter, polish, expand, or reorder paper prose, equations, tables, citations, or headings. Edit scope in `.tex` is strictly figure environments (`figure`, `figure*`, `wrapfigure`), `\includegraphics`, `\caption`, `\label`, placement/sizing, and minimal figure cross-reference tokens (`\ref{fig:...}`, `Fig.`/`Figure`) needed for consistency. Snapshot original `.tex` files before editing and run `scripts/audit_tex_diff.py` after every `.tex` change.
- **Data/code integrity gate**: Check whether raw data, logs, or plotting code exist. If unavailable, do **not** generate statistical plots, curves, bars, scatter plots, or fabricated metrics—design only problem-statement, conceptual, taxonomy, architecture, pipeline, and qualitative worked-example diagrams grounded directly in the paper.
- **Final output is editable draw.io (editorial polish + hi-res assets)**: Treat AI-generated images (when an image generation tool is available) as visual blueprints **and** extractable asset sources. Never replace complex domain motifs, 3D geometries, or shaded editorial icons with crude flat primitives, and never embed soft sub-300-DPI crops (`40–180 px` from reference sheets). Check every crop against `print_inches × 300` (`≥ 300–600 px` for complex motifs, `≥ 256 px` for icons); regenerate undersized/blurry parts standalone in high resolution (batching cohesive icons into a **2×2 / grid sheet**). Remove white backgrounds via **border-flood-fill alpha matting** (preserving interior highlights), verify zero halos on pastel fills, and embed with `aspect=fixed` base64 data URIs. Default to **editorial styling** (`0.9–1.25 px` muted borders, whisper-soft pastel fills, slim `1.0–1.5 px` smooth-elbowed arrows with small `classicThin` `endSize=4–5` arrowheads, generous neck clearance)—avoid thick dark outlines and chunky default `block` arrowheads. Keep all text, boxes, frames, arrows, equations, and legends native editable `.drawio` XML exported via `scripts/export_drawio.sh`.
- **Bounded retries**: Cap visual critique loops at **3** rounds per figure and LaTeX layout passes at **2** rounds (unless a factual accuracy bug remains). Stop and report unresolved blockers rather than looping indefinitely.
- **Scope & workspace hygiene**: Stage intermediate artifacts (baseline copy, exemplar snapshots/notes, specs, references, cropped/hi-res assets, `.drawio` sources, previews, rendered pages) under `fig_work/`. Do not modify unrelated files or push external changes.

## Execution Workflow

Use subagents only when delegation is available and authorized; otherwise execute the same builder/auditor roles in separate sequential passes, inspecting raw artifacts fresh during audits. Accept optional `REFERENCE_IMAGES_DIR` and `REFERENCE_PAPERS_DIR` inputs when provided.

1. **Baseline & Tool Check**: Confirm availability of `drawio`, LaTeX compiler, `pdftoppm`, `pdfinfo`, `python3`, current year (`date +%Y`), and image-gen backend options ([references/image-gen-backends.md](references/image-gen-backends.md)). Copy original `.tex` files and existing figures into `fig_work/baseline/`.
2. **Paper Inspection**: Read the compiled PDF, `.tex`, `.bib`, and rasterized existing figures. Record in `fig_work/paper_map.md`: structure, core contributions, exact notation/terminology, existing figure specs and `\ref` sites, `\columnwidth`/`\textwidth`, and the **Data/Code Availability Verdict** (`AVAILABLE` or `UNAVAILABLE`).
3. **Current-Year Exemplar Design Study**: When web access is available (and using any supplied `REFERENCE_PAPERS_DIR` / `REFERENCE_IMAGES_DIR`), inspect recent **current-year** (plus prior-year fallback) top-tier venue papers (prioritizing best/outstanding paper award winners). **Capture actual visual figure snapshots** into `fig_work/exemplars/` with source/venue/year/license recorded in `sources.md` — never rely on text notes alone. Only reuse icons directly if permissively licensed (CC0/CC-BY/MIT/public domain) and permitted by venue policy; never copy copyrighted artwork verbatim. Read [references/design-and-typography.md](references/design-and-typography.md) and lock one `fig_work/style_guide.md` + `fig_work/palette.json` (colorblind- and grayscale-safe, 1:1 scaled to print width).
4. **Figure Plan & Description Audit**: Draft `fig_work/figure_plan.md` assigning each figure a justified action:
   - `KEEP`: already publication-grade, **or** empirical/data-driven when raw data/code are unavailable (never guess/rebuild missing data).
   - `UPGRADE`: sound core message/structure, needs `.drawio` polish (palette, typography, alignment, crispness).
   - `REPLACE`: weak, outdated, inaccurate, or cluttered existing conceptual/method diagram to reconstruct in `.drawio`.
   - `NEW`: problem-statement, overview, taxonomy, method, or qualitative worked-example diagram where readability benefits.
   - `REMOVE_REDUNDANT`: duplicates another figure or hurts visual flow — either merge into a remaining figure and redirect `\ref{}` (zero prose edits) or pause for author approval before deleting a prose-referenced figure.
   Include placement anchor, width/aspect ratio, element inventory, exact paper labels, arrow meanings, caption, and palette token mapping. Audit every spec against `main.tex`/`main.pdf` using Gate A of [references/audit-checklists.md](references/audit-checklists.md). Do not generate images until all specs pass.
5. **Reference Exploration (Optional Visual Blueprint)**: Use your built-in image tool or any backend from [references/image-gen-backends.md](references/image-gen-backends.md) (AI Studio with quota check, OpenRouter, Venice AI, local HF `diffusers`, Colab/Kaggle MCP, SSH to RunPod/remote GPU, or zero-API manual handoff prompts for ChatGPT/Gemini free web UI where you print exact prompts + target paths and wait cleanly) to generate academic reference images obeying `style_guide.md`.
6. **Editable draw.io Production, Asset Extraction & Visual Critique**: Follow [references/drawio-production.md](references/drawio-production.md):
   - Crop useful icons, visual segments, or design motifs from approved reference images into `fig_work/assets/<fig>/` with clean alpha transparency.
   - Inspect sharpness at display scale and 3x zoom; if any cropped element looks blurry or pixelated, regenerate that cropped part standalone in high resolution (or vectorize cleanly) before embedding via base64 data URI.
   - Author uncompressed `.drawio` XML in `fig_work/drawio/` (prefer small Python builders importing `palette.json` for complex layouts), keeping all text, boxes, arrows, equations, and legends native vector objects. Export with:
     ```bash
     bash scripts/export_drawio.sh fig_work/drawio/<fig>.drawio fig_work/exports <fig> --border 8 --scale 3
     ```
   Audit each rendered PNG preview (and print-scale view) via Gate B of [references/audit-checklists.md](references/audit-checklists.md), then inspect all figures side by side for palette and typographic consistency.
7. **LaTeX Integration & Final Verification**:
   - Update only figure blocks and minimal `\ref` tokens in `.tex`.
   - Verify zero prose edits:
     ```bash
     python3 scripts/audit_tex_diff.py fig_work/baseline/main.tex <main.tex> --show-fig-diff
     ```
   - Compile the manuscript, render every page containing a figure (and neighboring pages) via `pdftoppm -png -r 160`, and visually inspect using Gate C of [references/audit-checklists.md](references/audit-checklists.md).

## Method References

Method principles adapt patterns from `figures4papers` (`scientific-figure-making`), PaperBanana (Retriever/Planner/Stylist/Visualizer/Critic), AutoFigure-Edit, `scientific-schematics`, and `drawio-skill`. Treat those repositories as conceptual references—do not assume they are installed locally.

- Design, palette, typography & current-year exemplar study rubric: [references/design-and-typography.md](references/design-and-typography.md)
- Editable `.drawio` XML & CLI export: [references/drawio-production.md](references/drawio-production.md)
- Image-gen backends (HF/Colab/Kaggle MCP, RunPod/SSH GPU, AI Studio, OpenRouter, Venice, manual handoff): [references/image-gen-backends.md](references/image-gen-backends.md)
- Gate A/B/C audit rubrics: [references/audit-checklists.md](references/audit-checklists.md)
