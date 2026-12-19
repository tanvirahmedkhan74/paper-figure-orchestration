# Audit Checklists & Verification Gates

Run each gate independently (in Antigravity, delegate to dedicated read-only auditor/critic subagents with `Model: "inherit"` so the builder does not grade its own homework).

## Gate A: Figure Description & Data-Integrity Audit

Verify **before** generating any reference image or `.drawio` file:
- [ ] **Paper grounding**: Every box, step, symbol, arrow, module name, and caption phrase maps directly to a verified section, equation, table, or claim in `main.tex` / `main.pdf`. Cite exact section/equation line numbers in the spec.
- [ ] **Exact terminology & notation**: Symbols, subscripts, acronyms, and method names match the paper verbatim (no synonym drift like "Validator" vs. "Verifier" unless defined as equivalent in the paper).
- [ ] **Causal / directional accuracy**: Every arrow accurately reflects data flow, control flow, dependency, or feedback loop stated in the paper (e.g., training-time vs. inference-time visually distinguished).
- [ ] **Data/Code Integrity Gate**:
  - If raw data/scripts are **unavailable**: ZERO statistical plots, curves, bar charts, scatter plots, confusion matrices, fabricated numbers, or pseudo-error-bars appear in the plan. Only problem-statement, conceptual, taxonomy, architecture, pipeline, and qualitative worked-example diagrams (with examples copied faithfully from the paper, or clearly abstract schematic placeholders without invented metrics) are allowed.
  - If raw data/scripts **are available**: Numbers must be generated directly from reproducible scripts, never hand-typed approximations or invented values.
- [ ] **Action justification (`KEEP` / `UPGRADE` / `REPLACE` / `NEW` / `REMOVE_REDUNDANT`)**:
  - Empirical/data-driven existing figures with unavailable raw data/code are marked `KEEP` (never reconstructed from guessed numbers).
  - `REPLACE` / `UPGRADE` target existing conceptual/method figures with documented clarity, accuracy, or aesthetic issues.
  - `NEW` figures fill concrete comprehension gaps without bloating the page budget.
  - `REMOVE_REDUNDANT` figures either merge into a remaining figure with `\ref{}` redirected (preserving prose verbatim) or explicitly flag for author approval before deleting any prose-referenced figure.
- [ ] **Placement & narrative role**: Placement anchor (`\begin{figure}[t]` / `figure*`), target width, and aspect ratio match the surrounding section without duplicating another figure's message or bloating the page budget.
- [ ] **Color continuity**: Every semantic entity maps to a locked role in `style_guide.md`.

**Verdict format**: `PASS` | `REVISE` with numbered blocking issues and exact paper citations.

## Gate B: Visual Critic & Technical Audit (Reference Images & Final draw.io Renders)

Inspect the actual rendered PNG preview (`_preview.png` at 3x scale AND/OR downscaled to true print width) using multimodal vision:
- [ ] **Fidelity vs. approved spec**: Every required component, arrow, badge, legend, and sub-label is present; zero hallucinated extra boxes or dropped steps.
- [ ] **Text legibility at print scale**: All labels remain sharp and comfortably readable when viewed at the paper's actual `\columnwidth` or `\textwidth`.
- [ ] **Zero overlap / clipping**: No text touches or overflows box borders; no arrows pass through text or unrelated boxes; no cropped descenders/ascenders at canvas edges.
- [ ] **Editorial styling (no clunky default draw.io look)**: Delicate `0.9–1.25 px` muted borders and whisper-soft pastel fills (not heavy `1.8–2.6 px` dark outlines or loud saturated blocks everywhere); slim `1.0–1.5 px` smooth-elbowed arrows with small sleek arrowheads (`classicThin`/`openThin`, `endSize=4–5`) and generous neck clearance.
- [ ] **Arrow clarity**: Orthogonal/clean routing, clear corridors (zero jammed/crossing spaghetti), visually distinct solid vs. dashed meanings explained in a compact legend when >1 line style exists.
- [ ] **Alignment & rhythm**: Boxes on common rows/columns share heights, widths, baselines, and equal gutters.
- [ ] **Palette & accessibility**: Colors strictly match `style_guide.md`, conserved with earlier figures; semantics remain distinguishable under grayscale/colorblind viewing (shape, stroke, icon, or label cue).
- [ ] **Cropped / hi-res asset quality & alpha hygiene**: Complex scientific motifs, 3D graphics, and editorial icons use crisp high-res assets (meeting ~300-DPI print pixel budget—not soft 40–180 px reference crops or crude flat primitives). Border-flood-fill alpha transparency leaves **zero white halos and zero punched-through interior highlights** against pastel box fills; aspect ratios are locked (`aspect=fixed`) with clean padding inside borders and zero leftover raster text.
- [ ] **Editable vector discipline (final draw.io only)**: All text, boxes, connectors, and structural shapes are native editable `.drawio` XML objects (no baked raster text screenshots). XML parses cleanly.

**Verdict format**: `PASS` | `REVISE` with concrete pixel/element-level fixes (e.g., "widen `n_verifier` by 30 px; shift `stage2` down 15 px; reroute edge `e4` above `n_router`").
**Stopping condition**: Maximum **3** review-refine iterations per figure unless a factual/correctness bug remains.

## Gate C: Post-Integration LaTeX & Prose-Preservation Audit

Run after placing the final vector PDFs into the `.tex` manuscript and compiling:
1. **Mechanical prose diff check**:
   ```bash
   python3 scripts/audit_tex_diff.py <baseline_main.tex> <modified_main.tex> --show-fig-diff
   ```
   Must return exit code `0` (`PASS`), or any flagged line must be manually confirmed as strictly a figure cross-reference token (e.g., `\ref{overview}` lacking a `fig:` prefix) with **zero** prose rewriting.
2. **Compilation cleanliness**:
   - Check `.log` for: zero undefined references (`??`), zero missing graphics, zero new LaTeX errors, no severe overfull `\hbox` / `\vbox` introduced by figure widths or float sizing.
3. **Full-page visual inspection**:
   - Render every page containing a figure (plus adjacent pages for float-drift checks) via `pdftoppm -png -r 160 main.pdf build/page`.
   - Inspect visually for: balanced top/bottom whitespace, harmonious figure-to-text ratio, crisp captions matching venue style, consistent numbering/ordering (Fig. 1 appears before Fig. 2, etc.), no orphaned headings or giant empty half-pages, and adherence to page limits.
4. **Deliverable completeness**:
   - All editable `.drawio` sources + (optional builder scripts) saved cleanly in a dedicated `figures_src/` (or equivalent) folder.
   - Final cropped vector `.pdf` masters (and `.svg`) wired cleanly into `main.tex`.
   - Original baseline `.tex` backup preserved (or untouched outside the dedicated backup folder).
   - Compiled final PDF verified end-to-end.
