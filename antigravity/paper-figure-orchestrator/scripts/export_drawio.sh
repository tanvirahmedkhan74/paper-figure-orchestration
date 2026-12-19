#!/usr/bin/env bash
# Headless draw.io CLI exporter for publication-grade vector PDF/SVG and preview PNGs.
# Usage:
#   export_drawio.sh <input.drawio> <output_dir> [base_name] [--page-index N] [--border PX] [--scale S] [--embed-diagram]
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <input.drawio> <output_dir> [base_name] [--page-index N] [--border PX] [--scale S] [--embed-diagram]" >&2
  exit 2
fi

INPUT="$1"
OUT_DIR="$2"
shift 2

BASE_NAME="$(basename "$INPUT" .drawio)"
PAGE_INDEX=""
BORDER="8"
PNG_SCALE="3"
EMBED_FLAG=""

if [[ $# -gt 0 && "$1" != --* ]]; then
  BASE_NAME="$1"
  shift
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --page-index)
      PAGE_INDEX="$2"
      shift 2
      ;;
    --border)
      BORDER="$2"
      shift 2
      ;;
    --scale)
      PNG_SCALE="$2"
      shift 2
      ;;
    --embed-diagram)
      EMBED_FLAG="--embed-diagram"
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

if [[ ! -f "$INPUT" ]]; then
  echo "Error: input file not found: $INPUT" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

# Locate draw.io binary across Linux (including snap), macOS, and PATH.
DRAWIO_BIN=""
for candidate in \
  "$(command -v drawio 2>/dev/null || true)" \
  "$(command -v draw.io 2>/dev/null || true)" \
  "/snap/bin/drawio" \
  "/Applications/draw.io.app/Contents/MacOS/draw.io"; do
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    DRAWIO_BIN="$candidate"
    break
  fi
done

if [[ -z "$DRAWIO_BIN" ]]; then
  echo "Error: draw.io CLI binary not found in PATH, /snap/bin/drawio, or /Applications/draw.io.app." >&2
  exit 1
fi

# Snap-confined draw.io cannot access /tmp or hidden dot-directories under $HOME.
if [[ "$DRAWIO_BIN" == /snap/* ]]; then
  ABS_INPUT="$(realpath "$INPUT" 2>/dev/null || echo "$INPUT")"
  ABS_OUT="$(realpath -m "$OUT_DIR" 2>/dev/null || echo "$OUT_DIR")"
  if [[ "$ABS_INPUT" == /tmp/* || "$ABS_OUT" == /tmp/* || "$ABS_INPUT" == "$HOME"/.* || "$ABS_OUT" == "$HOME"/.* ]]; then
    echo "Warning: Snap draw.io blocks /tmp and hidden dotfiles under \$HOME. Use a non-hidden directory inside \$HOME (e.g., fig_work/)." >&2
  fi
fi

RUN_PREFIX=()
if [[ "$(uname -s)" == "Linux" && -z "${DISPLAY:-}" ]]; then
  if command -v xvfb-run >/dev/null 2>&1; then
    RUN_PREFIX=("xvfb-run" "-a")
  else
    echo "Warning: DISPLAY is unset and xvfb-run is unavailable; draw.io Electron may fail headless." >&2
  fi
fi

PAGE_ARGS=()
if [[ -n "$PAGE_INDEX" ]]; then
  PAGE_ARGS=("--page-index" "$PAGE_INDEX")
fi

PDF_OUT="${OUT_DIR}/${BASE_NAME}.pdf"
SVG_OUT="${OUT_DIR}/${BASE_NAME}.svg"
PNG_OUT="${OUT_DIR}/${BASE_NAME}_preview.png"

run_export() {
  local fmt="$1"
  local out="$2"
  shift 2
  local extra=("$@")
  "${RUN_PREFIX[@]}" "$DRAWIO_BIN" \
    --export \
    --format "$fmt" \
    --crop \
    --border "$BORDER" \
    "${PAGE_ARGS[@]}" \
    "${extra[@]}" \
    --output "$out" \
    "$INPUT"
}

echo "Exporting PDF -> $PDF_OUT"
run_export pdf "$PDF_OUT" ${EMBED_FLAG:+"$EMBED_FLAG"}

echo "Exporting SVG -> $SVG_OUT"
run_export svg "$SVG_OUT" ${EMBED_FLAG:+"$EMBED_FLAG"}

echo "Exporting PNG preview (${PNG_SCALE}x) -> $PNG_OUT"
run_export png "$PNG_OUT" --scale "$PNG_SCALE"

if command -v pdfinfo >/dev/null 2>&1 && [[ -f "$PDF_OUT" ]]; then
  echo "--- PDF Info ---"
  pdfinfo "$PDF_OUT" | grep -E '^(Page size|Pages|File size|PDF version):' || true
fi

echo "Done: $PDF_OUT | $SVG_OUT | $PNG_OUT"
