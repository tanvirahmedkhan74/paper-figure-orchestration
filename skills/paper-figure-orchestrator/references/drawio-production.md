# Editable draw.io Production & Export Guide

All final conceptual, problem-statement, taxonomy, pipeline, and architecture diagrams must be authored as clean, editable `.drawio` XML files (uncompressed `<mxfile>` XML is strongly preferred so diffs, audits, and automated geometry fixes are readable and deterministic).

## 1. Using AI-Generated Reference Images, Cropped Motifs & Hi-Res Assets

- Treat AI-generated images strictly as **visual blueprints and extractable asset sources**, never as the final figure text layer (AI raster text blurs on zoom, misaligns, drifts from LaTeX notation, and cannot be edited by authors).
- **Domain graphic vs. crude primitive rule**: Never approximate complex scientific illustrations, 3D geometries, physical objects, or shaded editorial icons with crude flat draw.io circles/triangles/polygons. Reserve native draw.io vectors for **containers, tiles, badges, arrows, labels, titles, math/equations, and legends**, and use crisp high-res isolated graphics for rich visual motifs.
- **Hybrid vector + hi-res asset workflow**:
  1. **Check crop pixel budget (300-DPI rule)**: Individual motifs inside a full reference sheet (e.g., `1024×576`) are often only `40–180 px` wide—too soft for journal print. Compare every crop's pixel width/height against its final print size (`required_px ≈ print_inches × 300`; practical minimums: `≥ 300–600 px` for complex illustrations/segments, `≥ 256 px` for small icons).
  2. **Crop directly OR regenerate standalone in high resolution**:
     - If a cropped motif meets the pixel budget and is razor-sharp with clean edges, crop tightly with modest padding into `fig_work/assets/<fig>/` (zero leaked borders or raster text).
     - **If a crop is undersized (`< target px`), blurry, pixelated, noisy, or soft**, **do NOT blindly upscale or embed it**. Fan out parallel standalone high-resolution image generations (`image-generator` / `$imagegen`) — isolated, centered, clean flat white background, matching `style_guide.md` palette/lighting, and **zero text**.
     - **Cohesive icon-sheet trick**: For sets of small UI/editorial status icons (e.g., lock, warning, freeze, check, filter, clock), generate them together on a clean **2×2 (or grid) icon sheet** on white background so stroke weight, shading, and style match identically, then slice each quadrant cleanly.
  3. **Border-flood-fill alpha matting (preserve interior whites!)**: Remove solid white backgrounds using **border-connected flood-fill matting** (starting from the outer image perimeter with anti-aliased edge feathering), NOT global color thresholding—global thresholding punches transparent holes through white highlights, faces, or light facets inside the motif. Inspect the extracted PNG over **both white and pastel-tinted backgrounds** to confirm zero white halos or artifact fringes.
  4. **Embed with fixed aspect ratio**: Insert approved transparent PNGs (or clean inline SVGs for simple geometric glyphs) as self-contained **base64 data URIs**:
     `shape=image;imageAspect=1;aspect=fixed;image=data:image/png;base64,...`
     Keep embedded graphics strictly inside node padding without crossing container borders.

## 2. Clean Uncompressed `.drawio` XML Skeleton

```xml
<mxfile host="app.diagrams.net" modified="2026-01-01T00:00:00.000Z" agent="paper-figure-orchestrator" version="24.0.0" type="device">
  <diagram id="fig-id" name="Page-1">
    <mxGraphModel dx="1000" dy="600" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="0" pageScale="1" pageWidth="1000" pageHeight="500" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <!-- Background stage container (delicate muted border, whisper-soft tint) -->
        <mxCell id="stage1" value="Stage 1: Input &amp; Grounding" style="rounded=1;whiteSpace=wrap;html=1;arcSize=6;fillColor=#F8FAFC;strokeColor=#CBD5E1;strokeWidth=1.0;dashed=1;dashPattern=4 3;verticalAlign=top;align=left;spacingLeft=12;spacingTop=8;fontFamily=Helvetica;fontSize=13;fontStyle=1;fontColor=#334155;" vertex="1" parent="1">
          <mxGeometry x="20" y="20" width="280" height="220" as="geometry" />
        </mxCell>
        <!-- Node inside stage (child coordinates are relative to parent!) -->
        <mxCell id="n1" value="&lt;b&gt;Module A&lt;/b&gt;&lt;br&gt;&lt;font style=&quot;font-size:10px;color:#475569;&quot;&gt;Brief paper-exact role&lt;/font&gt;" style="rounded=1;whiteSpace=wrap;html=1;arcSize=10;fillColor=#EFF6FF;strokeColor=#93C5FD;strokeWidth=1.1;fontFamily=Helvetica;fontSize=12;fontColor=#1E293B;spacing=8;" vertex="1" parent="stage1">
          <mxGeometry x="30" y="55" width="220" height="65" as="geometry" />
        </mxCell>
        <!-- Sleek editorial connector (small classicThin arrowhead, smooth elbow) -->
        <mxCell id="e1" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#64748B;strokeWidth=1.25;endArrow=classicThin;endFill=1;endSize=4.5;" edge="1" parent="1" source="n1" target="n2">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

### Critical XML Hygiene & Editorial Styling Rules
- **Escape XML strictly**: In `value` attributes, HTML tags must be XML-escaped (`&lt;b&gt;`, `&lt;br&gt;`, `&amp;`, `&quot;`). Validate every `.drawio` with `python3 -c "import xml.etree.ElementTree as ET; ET.parse('file.drawio')"` before exporting.
- **Unique IDs**: Every `mxCell` requires a unique `id`. Never reuse IDs across nodes or edges.
- **Parent-relative geometry**: If a node sets `parent="stage1"`, its `x, y` are relative to `stage1`'s top-left corner—do **not** accidentally use global coordinates inside grouped containers.
- **Avoid clunky default draw.io styling**:
  - Do **not** use default `strokeWidth=2` dark outlines, harsh saturated fills, or chunky `endArrow=block;endSize=8`.
  - Default to hairline/muted borders (`strokeWidth=0.9–1.25` in tinted/muted hue), whisper-soft pastel fills, and sleek arrows (`strokeWidth=1.2–1.5;endArrow=classicThin;endFill=1;endSize=4–5;rounded=1`).
- **Explicit edge anchoring & clear corridors**: Use `edgeStyle=orthogonalEdgeStyle;rounded=1;orthogonalLoop=1;jettySize=auto;` with explicit `exitX`/`exitY`/`entryX`/`entryY` (and `<Array as="points">` waypoints when needed). Give edge labels `labelBackgroundColor=#FFFFFF;` (or matching container tint) so labels never sit illegibly over a line, and leave generous neck clearance between boxes so arrowheads never cram against edges.
- **Math typography**: Headless draw.io PDF export may render MathJax inconsistently across environments (`math="1"` can fail offline or shift fonts). Prefer clean Unicode/HTML subscripts & superscripts (`&lt;i&gt;x&lt;/i&gt;&lt;sub&gt;i&lt;/sub&gt;`, `α`, `τ`, `→`, `∈`, `∑`) inside `html=1` cells, OR verify rendered output directly in the exported PDF and PNG preview.
- **Avoid font substitution surprises**: Use fonts actually installed on the system (`fc-list` check) such as `Helvetica`, `Liberation Sans`, `DejaVu Sans`, or `Inter`.
- **Keep `shadow="0"`** on `<mxGraphModel>` for crisp academic vector aesthetics.

## 3. Exporting & Inspecting

Use the bundled helper script (relative to this skill directory):

```bash
bash scripts/export_drawio.sh path/to/fig_overview.drawio path/to/build/figures fig_overview --border 8 --scale 3
```

> **Linux Snap note**: If `drawio` resolves to `/snap/bin/drawio`, keep both input `.drawio` files and output directories inside a **non-hidden** path under `$HOME` (e.g., `fig_work/drawio/` and `fig_work/exports/`). Snap blocks `/tmp` and dot-directories like `~/.cache/`.

Add `--embed-diagram` when you want the exported PDF/SVG to also carry editable draw.io XML metadata inside it (double-check file size impact and LaTeX PDF compatibility).

Always inspect the exported `_preview.png` **and** rasterize the final LaTeX-embedded page (`pdftoppm -png -r 180 -f <p> -l <p> main.pdf page`) to verify:
1. Tight crop with balanced border (no stray off-canvas cell stretching page bounds).
2. Crisp vector typography (zoomed text stays sharp, readable at final column width).
3. Exact color match with `style_guide.md`.
4. Zero clipping, overlap, truncated labels, broken arrows, or awkward whitespace.

## 4. Generating Programmatically vs. Hand-Writing XML

For complex multi-lane architectures or grids, writing a small, readable Python builder script (`build_figN.py`) that outputs the `.drawio` XML with computed coordinates (shared margins, padding constants, explicit palette dict imported from `palette.json`) prevents off-by-one misalignment and makes visual-critic revisions fast and surgical.
