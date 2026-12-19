# Agentic IDE & CLI Setup Guide

Give this file—or copy the prompt below—directly to your AI coding agent inside **Antigravity**, **Claude Code**, **OpenAI Codex**, **OpenCode**, or **Cursor** to install, configure, and verify `paper-figure-orchestrator` automatically.

---

## Universal Copy-Paste Setup Prompt

Paste this prompt into any agentic IDE/CLI (works whether you already cloned the repo or not):

```text
Set up the `paper-figure-orchestrator` skill from
https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git
for this environment (auto-detect which harness I am using: Antigravity,
Claude Code, Codex, OpenCode, or Cursor).

Steps:
1. Ask me ONE short question only if unclear: install globally (all paper
   projects) or inside the current project repository. Default to global if
   I am not inside a paper repo.
2. If this repo is not already cloned locally, clone it to a clean temporary
   directory (remove it afterward if I only want the installed skill).
3. Run the installer script matching my harness and chosen scope:
     bash scripts/install.sh --tool <claude|codex|opencode|cursor|antigravity> --scope <global|project> [--target-dir <paper_repo>]
   Ensure `<installed_dir>/scripts/export_drawio.sh` is executable (`chmod +x`).
4. Check local prerequisites (report exact missing items and OS-appropriate
   install commands—do NOT install system packages without asking me):
   - draw.io CLI (`drawio`, `draw.io`, `/snap/bin/drawio`, or macOS app bundle)
     - On Linux Snap installs (`/snap/bin/drawio`), note that Snap blocks `/tmp`
       and hidden dotfiles under `$HOME`, so stage work under a non-hidden path
       like `fig_work/`.
   - `python3` (stdlib is enough for `audit_tex_diff.py`; check if Pillow is
     installed for cropping and border-flood-fill alpha matting of reference assets).
   - LaTeX toolchain (`pdflatex` / `xelatex` / `lualatex`), `pdftoppm`, and `pdfinfo`.
   - Whether image generation is available in this harness for reference
     exploration and standalone hi-res icon/motif regeneration.
5. Verify the install without touching any paper files:
   - Run `bash -n <installed_dir>/scripts/export_drawio.sh`
   - Run `python3 -m py_compile <installed_dir>/scripts/audit_tex_diff.py` (clean up `__pycache__` afterward)
   - Confirm `SKILL.md` exists at the expected discovery path.
6. Reply with:
   - Exact installed path
   - Tool check table (available / missing / optional install command)
   - One-line example prompt showing how to invoke the skill on a paper
   - Reminder if I need to start a new chat/window for discovery to refresh.
```

---

## Per-IDE / CLI Specific Notes & Ready Prompts

### Google Antigravity
- **Variant installed**: `antigravity/paper-figure-orchestrator`
- **Paths**: `~/.gemini/config/skills/paper-figure-orchestrator` (global) | `<repo>/.agents/skills/paper-figure-orchestrator` (project)
- **IDE specifics**:
  - Uses `define_subagent` / `invoke_subagent` with `Model: "inherit"` and Antigravity's built-in `image-generator` subagent for reference exploration and standalone high-res asset regeneration.
  - Pair with `/goal` (or `/boost`) for multi-figure overhauls spanning several review-refine rounds.
  - Ready-to-paste XML prompt lives in `references/orchestration-prompt.md`.
- **Short prompt**:
  > Clone `https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git`, run `bash scripts/install.sh --tool antigravity --scope global`, check `drawio`/`pdflatex`/`pdftoppm`/`pdfinfo`/`python3`/Pillow availability (do not install system packages without asking), verify `export_drawio.sh` and `audit_tex_diff.py`, and tell me the installed path and how to launch it.

### Claude Code
- **Variant installed**: `skills/paper-figure-orchestrator`
- **Paths**: `~/.claude/skills/paper-figure-orchestrator` (global) | `<repo>/.claude/skills/paper-figure-orchestrator` (project)
- **IDE specifics**:
  - Discovers `SKILL.md` automatically; invoke explicitly via `/paper-figure-orchestrator` or by describing a paper-figure task.
  - If an image generation MCP tool is not configured, Claude Code can still run the entire planning, current-year style study, Gate A audit, editable `.drawio` production, visual critique, and LaTeX prose-diff workflow using user-supplied reference images or crisp inline SVG icons.
- **Short prompt**:
  > Install `paper-figure-orchestrator` for Claude Code from `https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git` using `bash scripts/install.sh --tool claude --scope global`. Verify `SKILL.md`, script syntax, and local tools (`drawio`, LaTeX, `pdftoppm`, `pdfinfo`, `python3`, Pillow) without modifying system packages or any paper files.

### OpenAI Codex
- **Variant installed**: `codex/paper-figure-orchestrator` (includes `agents/openai.yaml`)
- **Paths**: `${CODEX_HOME:-~/.codex}/skills/paper-figure-orchestrator` (global) | `<repo>/.codex/skills/paper-figure-orchestrator` (project)
- **IDE specifics**:
  - Invoke explicitly with `$paper-figure-orchestrator` (implicit discovery is enabled by default via `agents/openai.yaml`).
  - Uses `$imagegen` when available for reference blueprints and standalone high-res isolated motifs/icon sheets.
  - Optional extra validation: if `skill-creator`'s `quick_validate.py` is available, run it on the installed folder.
- **Short prompt**:
  > Install `paper-figure-orchestrator` for Codex from `https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git` via `bash scripts/install.sh --tool codex --scope global`. Validate with `quick_validate.py` if present, check `drawio`/LaTeX/`pdftoppm`/`pdfinfo`/`python3`/Pillow availability, and confirm the installed path.

### OpenCode
- **Variant installed**: `skills/paper-figure-orchestrator`
- **Paths**: `~/.config/opencode/skills/paper-figure-orchestrator` (global) | `<repo>/.opencode/skills/paper-figure-orchestrator` (project)
- **IDE specifics**:
  - OpenCode also checks compatibility paths (`.claude/skills/` and `.agents/skills/`), so avoid duplicating the same skill across multiple compatibility folders unless you intend to override it.
  - Start a new session after installing if the skill doesn't appear immediately.
- **Short prompt**:
  > Install `paper-figure-orchestrator` for OpenCode from `https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git` using `bash scripts/install.sh --tool opencode --scope global`. Check local `drawio`, LaTeX, `pdftoppm`, `pdfinfo`, `python3`, and Pillow availability, verify scripts, and report the discovery path.

### Cursor
- **Variant installed**: `skills/paper-figure-orchestrator`
- **Paths**: `~/.cursor/skills/paper-figure-orchestrator` (global) | `<repo>/.cursor/skills/paper-figure-orchestrator` (project)
- **IDE specifics**:
  - Requires exact uppercase `SKILL.md` inside the skill folder (already handled by `install.sh`).
  - **Open a new chat/agent thread** after installation so Cursor refreshes its skill index.
  - For team-shared paper repositories, use `--scope project --target-dir <paper_repo>` so collaborators inherit the skill automatically.
- **Short prompt**:
  > Install `paper-figure-orchestrator` for Cursor from `https://github.com/tanvirahmedkhan74/paper-figure-orchestration.git` using `bash scripts/install.sh --tool cursor --scope global`. Verify `SKILL.md` and helper scripts, check local `drawio`/LaTeX/`pdftoppm`/`pdfinfo`/`python3`/Pillow availability without installing system packages, and remind me to start a new chat to refresh skills.

---

## Agent Verification Checklist

Before finishing setup, the setting-up agent should verify:

- [ ] `SKILL.md` is readable at the target harness path (no nested duplicate folder).
- [ ] `scripts/export_drawio.sh` has executable permission (`chmod +x`) and passes `bash -n`.
- [ ] `scripts/audit_tex_diff.py` passes `python3 -m py_compile` (with `__pycache__` cleaned up).
- [ ] Any missing prerequisite (`drawio`, LaTeX, `pdftoppm`, `pdfinfo`, Pillow) is reported clearly with non-destructive install hints.
- [ ] Snap-confined `drawio` (`/snap/bin/drawio`) quirk is flagged if detected on Linux.
- [ ] No unrelated files in the user's paper repository were modified.
