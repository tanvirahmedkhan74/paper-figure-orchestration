#!/usr/bin/env bash
# Install paper-figure-orchestrator into Claude Code, Codex, OpenCode, Cursor, or Antigravity.
# Usage:
#   bash scripts/install.sh --tool <claude|codex|opencode|cursor|antigravity|all> [--scope global|project] [--target-dir DIR]
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOL=""
SCOPE="global"
TARGET_DIR="$(pwd)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tool)
      TOOL="$2"
      shift 2
      ;;
    --scope)
      SCOPE="$2"
      shift 2
      ;;
    --target-dir)
      TARGET_DIR="$2"
      shift 2
      ;;
    -h|--help)
      sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -z "$TOOL" ]]; then
  echo "Error: --tool is required (claude|codex|opencode|cursor|antigravity|all)." >&2
  exit 2
fi

if [[ "$SCOPE" != "global" && "$SCOPE" != "project" ]]; then
  echo "Error: --scope must be 'global' or 'project'." >&2
  exit 2
fi

install_one() {
  local name="$1"
  local src=""
  local dst=""

  case "$name" in
    claude)
      src="$REPO_ROOT/skills/paper-figure-orchestrator"
      [[ "$SCOPE" == "global" ]] && dst="$HOME/.claude/skills/paper-figure-orchestrator" || dst="$TARGET_DIR/.claude/skills/paper-figure-orchestrator"
      ;;
    codex)
      src="$REPO_ROOT/codex/paper-figure-orchestrator"
      [[ "$SCOPE" == "global" ]] && dst="${CODEX_HOME:-$HOME/.codex}/skills/paper-figure-orchestrator" || dst="$TARGET_DIR/.codex/skills/paper-figure-orchestrator"
      ;;
    opencode)
      src="$REPO_ROOT/skills/paper-figure-orchestrator"
      [[ "$SCOPE" == "global" ]] && dst="$HOME/.config/opencode/skills/paper-figure-orchestrator" || dst="$TARGET_DIR/.opencode/skills/paper-figure-orchestrator"
      ;;
    cursor)
      src="$REPO_ROOT/skills/paper-figure-orchestrator"
      [[ "$SCOPE" == "global" ]] && dst="$HOME/.cursor/skills/paper-figure-orchestrator" || dst="$TARGET_DIR/.cursor/skills/paper-figure-orchestrator"
      ;;
    antigravity)
      src="$REPO_ROOT/antigravity/paper-figure-orchestrator"
      [[ "$SCOPE" == "global" ]] && dst="$HOME/.gemini/config/skills/paper-figure-orchestrator" || dst="$TARGET_DIR/.agents/skills/paper-figure-orchestrator"
      ;;
    *)
      echo "Error: unsupported tool '$name'." >&2
      exit 2
      ;;
  esac

  mkdir -p "$(dirname "$dst")"
  rm -rf "$dst"
  cp -a "$src" "$dst"
  chmod +x "$dst/scripts/export_drawio.sh"
  echo "Installed [$name | $SCOPE] -> $dst"
}

if [[ "$TOOL" == "all" ]]; then
  for t in claude codex opencode cursor antigravity; do
    install_one "$t"
  done
else
  install_one "$TOOL"
fi
