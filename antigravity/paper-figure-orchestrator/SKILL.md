---
name: paper-figure-orchestrator
description: >-
  Orchestrates end-to-end redesign, creation, auditing, and LaTeX integration of
  academic paper figures and method diagrams using editable draw.io vectors,
  AI reference exploration, current-year top-venue visual study, and strict
  zero-prose-edit enforcement. Use when asked to inspect a paper's PDF/Overleaf
  .tex files and improve, design, generate, audit, or place publication-grade
  figures/diagrams. Do not use for editing paper prose or generating ad-hoc
  statistical plots from arbitrary CSVs outside a paper-figure workflow.
---

# Paper Figure Orchestrator (Antigravity)

End-to-end multi-agent workflow for producing cohesive, publication-grade, **editable `draw.io`** academic figures and diagrams while keeping paper prose strictly untouched.

Designed for **Gemini 4 Neon (`xhigh` effort)** with `Model: "inherit"` subagents so every specialist inherits full reasoning depth. Synthesizes patterns from Google DeepMind `science-skills`, `figures4papers` (`scientific-figure-making`), **PaperBanana** (Retriever -> Planner -> Stylist -> Visualizer -> Critic), **AutoFigure / AutoFigure-Edit** (ICLR 2026), `scientific-schematics`, `DiagramAgent`, and `drawio-skill` / `jgraph/drawio-mcp`.

## Hard Invariants

1. **Zero Prose Alteration**: Never rewrite, expand, shorten, or polish prose, equations, tables, citations, or headings. Edit scope in `.tex` is strictly figure environments (`figure`, `figure*`, `wrapfigure`), `\includegraphics`, `\caption`, `\label`, placement/sizing, and strictly minimal figure cross-reference tokens (`\ref{fig:...}`, `Fig.`/`Figure`). Always snapshot baseline `.tex` files first and validate with [audit_tex_diff.py](./scripts/audit_tex_diff.py).
2. **Data & Code Integrity Gate**: If raw data/code are unavailable, do **not** generate statistical plots, curves, bars, scatter plots, or fabricated metrics. Design only problem-statement, conceptual, taxonomy, architecture, pipeline, and qualitative worked-example diagrams grounded directly in the paper.
3. **Final Figures Must Be Editable draw.io (Editorial Polish + Hi-Res Assets)**: AI-generated images serve as visual blueprints **and** extractable asset sources. Never draw complex domain objects, 3D structures, or shaded editorial icons with crude flat primitives, and never embed soft sub-300-DPI crops (`40–180 px` from reference sheets). Crop clean motifs meeting print-DPI budget, or **regenerate undersized/blurry parts standalone in high resolution** (batching cohesive icons into a grid/2×2 sheet), remove backgrounds via **border-flood-fill alpha matting** (preserving interior whites), and embed with `aspect=fixed` base64 data URIs. Use **delicate editorial styling** (`0.9–1.25 px` muted borders, whisper-soft pastel fills, slim `1.0–1.5 px` smooth-elbowed arrows with small `classicThin` `endSize=4–5` arrowheads, generous neck clearance) — keeping **100% of text, labels, equations, boxes, frames, arrows, and legends** native editable `.drawio` vectors exported via [export_drawio.sh](./scripts/export_drawio.sh).
4. **Conserved Palette & Typography**: Lock one paper-wide `style_guide.md` + `palette.json` and conserve semantic color-to-concept mapping, font family, line weights, and corner radii across every figure.
5. **Independent Audits & Bounded Loops**: Never let a builder grade its own work. Use separate auditor/critic subagents (`Model: "inherit"`). Cap visual-critic polish at 3 rounds per figure and LaTeX layout passes at 2 rounds (unless a factual defect remains).

## Subagent Roster (`Model: "inherit"`)

Use `define_subagent` / `invoke_subagent` with `Model: "inherit"` and parallel fan-out + reactive wakeup (never poll in a loop). Use `image-generator` (or a fallback backend in [image-gen-backends.md](./references/image-gen-backends.md)) for reference exploration and hi-res asset regeneration.

| Role | Access | Responsibility |
| :--- | :--- | :--- |
| `paper-cartographer` | Read | Map PDF, `.tex`, `.bib`, existing figures, notation, column width, and data/code availability. |
| `exemplar-scout` | Read + Web | Gather **current-year** top-venue/best-paper exemplars (+ optional `REFERENCE_PAPERS_DIR`), saving visual **figure snapshots** in `fig_work/exemplars/` with license/policy metadata. |
| `style-synthesizer` | Write | Inspect exemplar snapshots (+ optional `REFERENCE_IMAGES_DIR`) and lock `fig_work/style_guide.md` + `fig_work/palette.json`. |
| `figure-architect` | Write | Assign figure actions (`KEEP`/`UPGRADE`/`REPLACE`/`NEW`/`REMOVE_REDUNDANT`), placement, sizing, and specs. |
| `description-auditor` | Read | Verify specs against paper text/notation and enforce Data/Code Integrity & safe-removal rules. |
| `reference-visualizer` | `image-generator` / backend | Generate reference images and regenerate blurry cropped icons/segments standalone in high resolution (or emit manual ChatGPT/Gemini prompts & wait if no API/tool is available). |
| `drawio-engineer` | Write + CLI | Crop/clean reference assets, author editable `.drawio` XML (importing `palette.json`), and export via `export_drawio.sh`. |
| `visual-critic` | Read (Vision) | Audit reference images, cropped asset sharpness, and draw.io PNG previews against spec & visual rubric. |
| `latex-integrator` | Write + CLI | Integrate PDFs into `.tex`, run `audit_tex_diff.py`, compile, and render pages. |
| `final-gate-auditor` | Read | Sign off on prose diff, compile log, cross-figure cohesion, and deliverables. |

## Execution Phases

Stage all intermediate work under `fig_work/` (leaving paper prose untouched). Accept optional `REFERENCE_IMAGES_DIR` and `REFERENCE_PAPERS_DIR` inputs when provided.

1. **Phase 0 — Baseline Freeze & Tool Check**: Verify `drawio`, LaTeX compiler, `pdftoppm`, `pdfinfo`, `python3`, current year (`date +%Y`), and available image-gen backend ([image-gen-backends.md](./references/image-gen-backends.md)). Copy original `.tex` files and figures to `fig_work/baseline/`.
2. **Phase 1 — Paper Inspection**: Run `paper-cartographer` to write `fig_work/paper_map.md` (structure, exact notation, existing figures & `\ref` sites, `\columnwidth`/`\textwidth`, Data/Code verdict).
3. **Phase 2 — Current-Year Exemplar Design Study**: Fan out `exemplar-scout` agents; save actual visual **figure snapshots** in `fig_work/exemplars/` with `sources.md` (reuse icons **only** under permissive CC0/CC-BY/MIT/public-domain licenses allowed by venue policy; never copy copyrighted artwork verbatim). Read [design-and-typography.md](./references/design-and-typography.md) and synthesize `fig_work/style_guide.md` + `fig_work/palette.json`.
4. **Phase 3 — Figure Plan & Audited Descriptions**: Run `figure-architect` -> `fig_work/figure_plan.md`. Assign each figure one justified action:
   - `KEEP`: already publication-grade, **or** empirical/data-driven when raw data/code are unavailable (never guess/rebuild missing data).
   - `UPGRADE`: sound core message/structure, needs draw.io polish (palette, typography, alignment, crispness).
   - `REPLACE`: existing conceptual/method diagram is cluttered, outdated, inaccurate, or low-quality — reconstruct cleanly in draw.io.
   - `NEW`: a problem-statement, overview, taxonomy, method, or worked-example diagram materially improves readability.
   - `REMOVE_REDUNDANT`: duplicates another figure or adds clutter — if referenced in prose, either merge into a remaining figure and redirect `\ref{}` (zero prose edits) or pause for author approval before deleting.
   Gate with `description-auditor` using Gate A of [audit-checklists.md](./references/audit-checklists.md). Do **not** generate images until 100% of specs pass.
5. **Phase 4 — Reference Image Exploration**: Fan out `reference-visualizer` per figure (built-in `image-generator` or any backend in [image-gen-backends.md](./references/image-gen-backends.md)); audit composition, palette conservation, and clarity with `visual-critic`.
6. **Phase 5 — Editable draw.io Production & Asset Extraction**: Read [drawio-production.md](./references/drawio-production.md). Fan out `drawio-engineer` per figure:
   - Crop icons, visual segments, or design motifs from approved reference images and remove backgrounds cleanly (alpha transparency).
   - Check sharpness of every cropped asset; if blurry or pixelated, call `reference-visualizer` to regenerate that specific asset standalone in high resolution (or vectorize cleanly) before embedding via base64 data URI.
   - Keep all text, boxes, frames, arrows, equations, and legends as native editable `.drawio` vector objects. Export with:
     ```bash
     bash scripts/export_drawio.sh fig_work/drawio/<fig>.drawio fig_work/exports <fig> --border 8 --scale 3
     ```
   Run parallel `visual-critic` loops (Gate B of [audit-checklists.md](./references/audit-checklists.md), max 3 rounds), followed by a side-by-side cross-figure consistency check.
7. **Phase 6 — LaTeX Integration & Visual QA**: Run `latex-integrator`: update figure blocks only, run:
   ```bash
   python3 scripts/audit_tex_diff.py fig_work/baseline/main.tex <main.tex> --show-fig-diff
   ```
   Compile paper, render figure pages + neighbors with `pdftoppm -png -r 160`, inspect visually (Gate C of [audit-checklists.md](./references/audit-checklists.md)), perform up to 2 layout passes, and finish with `final-gate-auditor`.

## References & Prompt Template

- Ready-to-paste Gemini 4 Neon (`xhigh`) orchestration prompt: [orchestration-prompt.md](./references/orchestration-prompt.md)
- Design, palette, typography & current-year exemplar study rubric: [design-and-typography.md](./references/design-and-typography.md)
- Editable `.drawio` XML & export guide: [drawio-production.md](./references/drawio-production.md)
- Image-gen backends (HF/Colab/Kaggle MCP, RunPod/SSH GPU, AI Studio, OpenRouter, Venice, manual handoff): [image-gen-backends.md](./references/image-gen-backends.md)
- Gate A/B/C audit checklists: [audit-checklists.md](./references/audit-checklists.md)
