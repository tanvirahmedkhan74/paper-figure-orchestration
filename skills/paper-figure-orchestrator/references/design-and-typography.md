# Academic Figure Design, Typography & Current-Year Exemplar Study Guide

Reference criteria synthesized from `figures4papers` (`scientific-figure-making`), Google Research **PaperBanana** (Stylist/Critic), **AutoFigure / AutoFigure-Edit** (ICLR 2026), and `scientific-schematics` journal standards.

## 1. Current-Year Exemplar Study Rubric

When scouting recent publications (**current year**, resolved via `date +%Y`, optionally extending 1 year back — plus any user-supplied `REFERENCE_PAPERS_DIR` PDFs and `REFERENCE_IMAGES_DIR` screenshots) from top-tier venues (e.g., NeurIPS, ICML, ICLR, CVPR, ACL/EMNLP, Nature, Nature Machine Intelligence, Science, IEEE TPAMI — prioritizing Best / Outstanding Paper award winners and venue-matched papers):

- **Capture actual visual snapshots (not text notes only)**: Save representative figure crops/screenshots into `fig_work/exemplars/` (with source paper title, venue, year, URL/DOI, and license noted in `fig_work/exemplars/sources.md`) so the style synthesizer, architect, and visual critic can inspect real layout rhythm, whitespace, color balance, and arrow proportions visually.
- **License & venue-policy rule for icon/motif reuse**: Studying design principles (palette, spacing, hierarchy, arrow style) is always fair. **Never copy copyrighted figures, logos, or journal artwork verbatim.** Only reuse an icon or visual graphic directly if its source license explicitly permits reuse (e.g., **CC0, CC-BY with attribution, MIT, or public domain**) and it complies with the target journal/conference policy — otherwise **redraw/regenerate an original clean equivalent** matching your locked palette.

Record concrete visual observations—never vague praise:
- **Layout grammar**: Left-to-right pipeline, top-down hierarchy, hub-and-spoke, matrix/grid comparison, swimlanes, or zoom-in inset callout.
- **Visual hierarchy**: Primary focal path (thickest arrow / highest saturation), secondary context (muted tints / thinner lines), background groupings (dashed light containers with low-opacity fill).
- **Palette profile**: Exact roles (neutral ink, structural slate, primary accent, secondary accent, semantic highlight/warning, background tint). Count how many saturated hues appear simultaneously (typically 2–4 semantic hues max, plus neutrals).
- **Typography**: Font family (clean sans-serif such as Inter/Helvetica/Arial/Source Sans or serif matched to paper), weight contrast (bold headers, regular node text, italic math), label density, minimum physical size when scaled into column width.
- **Figure sizing & placement**: Full-width (`\textwidth` / `figure*`) vs. single-column (`\columnwidth` / `figure`), top-of-page `[t]` anchoring, page rhythm (avoid clustering two dense diagrams back-to-back or isolating a lone float at the end).
- **Cross-figure continuity**: How the same entity/module keeps identical color, shape, and icon across Figures 1, 2, 3+.

Output a single **`style_guide.md`** (or JSON palette manifest) **before** designing or generating any reference image.

## 2. Conserved Paper Palette Contract

Every figure in the paper **must** inherit from one locked palette manifest:
- **Ink / Primary Text**: High-contrast dark charcoal (e.g., `#1E293B`), not harsh `#000000` for body borders unless venue requires pure black.
- **Neutral Structure / Secondary Text**: Slate grays (`#475569`, `#64748B`, `#CBD5E1`, `#F1F5F9`, `#F8FAFC`).
- **Semantic Hue Slots (3–4 max, colorblind-safe, Okabe-Ito / muted academic inspired)**:
  - `primary` — Core proposed method / key innovation (e.g., Deep Teal `#0F766E` / tint `#CCFBF1` or Academic Blue `#1D4ED8` / tint `#DBEAFE`).
  - `secondary` — Inputs, data, context, or baseline stream (e.g., Slate Blue `#334155` or Steel `#2563EB` / tint `#EFF6FF`).
  - `accent` — Verification, decision gate, highlight, or output signal (e.g., Warm Amber `#B45309` / tint `#FEF3C7` or Burnt Orange `#C2410C` / tint `#FFEDD5`).
  - `alert` (optional, sparse) — Error, failure mode, hallucination, or contrast (e.g., Muted Crimson `#B91C1C` / tint `#FEE2E2`).
- **Rule of Conservation**: If "Verifier" is `#0F766E` in Figure 1, it **must** remain `#0F766E` (same fill family, stroke, and icon cue) in Figures 2, 3, and any appendix schematic.
- **Colorblind & Grayscale Check**: Pair every semantic hue with a distinct shape, dashed/solid stroke, icon, or text badge so meaning survives deuteranopia/protanopia and B&W printing.

## 3. Target Print Geometry & Typography

Design canvas dimensions proportional to the final LaTeX render width so font sizes map 1:1 (avoid shrinking huge canvases by 4x, which turns 12 pt text into unreadable 3 pt specks):

| Layout Slot | Approx. Print Width | Recommended draw.io Canvas Width | Minimum Readable Font on Canvas |
| :--- | :--- | :--- | :--- |
| Single column (2-col venue) | 3.25–3.45 in (234–248 pt) | 480–560 px (~1:1.5–1.6 scale) | 11–13 px (renders ≥ 7 pt) |
| Full width (`figure*` 2-col) | 6.75–7.0 in (486–504 pt) | 960–1100 px | 11–14 px (renders ≥ 7–8 pt) |
| Single-column venue (e.g., NeurIPS/ICLR) | 5.5 in (396 pt) | 780–860 px | 11–13 px (renders ≥ 7.5 pt) |
| Compact side-by-side / wrapfigure | 2.4–3.0 in | 380–460 px | 12–14 px (renders ≥ 7.5 pt) |

*Verify exact `\columnwidth` and `\textwidth` from the paper's compiled `.log` or class file before locking canvas widths.*

### Stroke, Radius, Spacing & Density Rules (Editorial Anti-Clunky Defaults)
- **Font pairing**: One clean sans-serif family across all figures (`Helvetica`, `Arial`, `Inter`, or `Liberation Sans` — verify font availability in headless draw.io so PDF metrics do not shift).
- **Hierarchy**:
  - Group/stage headers: Bold, 13–15 px, uppercase or Title Case consistently.
  - Node titles: Semi-bold/Bold, 11–13 px.
  - Node subtitles / math / annotations: Regular/Italic, 9.5–11 px.
- **Delicate editorial borders & fills**: Avoid heavy `1.8–2.6 px` dark frames and loud saturated fills on every box (the #1 cause of clunky "default draw.io" aesthetics). Default to **whisper-soft pastel fills** (low saturation, high luminance) paired with **delicate `0.9–1.25 px` muted borders** from the same hue family. Reserve slightly stronger borders (`1.5 px`) or richer saturation strictly for primary focal emphasis.
- **Sleek arrows & connector grammar**:
  - Primary data-flow arrows: `1.25–1.5 px` smooth-elbowed orthogonal paths (`rounded=1`) with **small, sleek arrowheads** (`classicThin` / `openThin`, `endSize=4–5`) — avoid chunky default `block` arrowheads on short necks.
  - Secondary / control / feedback arrows: `1.0–1.25 px` dashed or muted slate.
  - Container borders: `0.9–1.2 px` subtle solid or dashed tint border.
  - Maintain **generous neck clearance** between connected boxes so arrowheads sit cleanly in open air without crowding box edges or crossing labels.
- **Corner radii**: Consistent subtle rounded rectangles (`rounded=1;arcSize=8`–`12`) for processes/modules; crisp rectangles or cylinders/document shapes only when semantically meaningful.
- **Whitespace**: Keep ≥ 18–22% open breathing room; generous internal padding (`spacing=6–10`); uniform grid alignment (multiples of `10 px` or `20 px`).
- **Anti-clutter**: No decorative drop shadows (`shadow="0"`), no crossing arrow corridors where waypoints eliminate crossings, and zero clipped text.
- **No fabricated data**: If raw data or executable code are unavailable, **never** plot synthetic curves, fake bars, made-up percentages, invented p-values, or decorative pseudo-charts. Show structure, logic, qualitative flow, inputs/outputs, and real equations/examples grounded directly in the paper.
