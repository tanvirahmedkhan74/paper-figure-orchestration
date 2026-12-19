#!/usr/bin/env python3
"""Audit LaTeX diffs to enforce the strict no-prose-edit policy.

Compares a baseline .tex file against a modified .tex file and classifies every
changed hunk as:
  - ALLOWED: changes confined to figure/subfigure environments, \\includegraphics,
    \\caption, \\label, figure placement floats, or minor figure cross-references
    (e.g., \\ref{fig:...}, \\autoref{fig:...}, \\cref{fig:...}, Fig./Figure tokens).
  - VIOLATION: any prose, equation, section, table, or citation text altered
    outside those allowed figure scopes.

Exit codes:
  0  No unauthorized prose violations detected.
  1  One or more potential prose violations detected.
  2  CLI usage or file error.
"""

from __future__ import annotations

import argparse
import difflib
import re
import sys
from pathlib import Path

FIG_ENV_RE = re.compile(
    r"\\begin\{(figure\*?|wrapfigure|SCfigure\*?)\}.*?\\end\{\1\}",
    re.DOTALL,
)
FIG_REF_RE = re.compile(
    r"(?:Figures?|Figs?\.)~?(?:\\(?:auto|c|C|name)?ref\{[^}]*\})?"
    r"|\\(?:auto|c|C|fig|Fig)?ref\{fig:[^}]*\}"
)
COMMENT_RE = re.compile(r"(?<!\\)%.*")
WS_RE = re.compile(r"\s+")


def strip_comments(text: str) -> str:
    return "\n".join(COMMENT_RE.sub("", line) for line in text.splitlines())


def mask_allowed(text: str) -> str:
    """Replace figure blocks and figure-reference tokens with canonical placeholders."""
    no_comments = strip_comments(text)
    masked = FIG_ENV_RE.sub("\n<<FIG_ENV>>\n", no_comments)
    masked = FIG_REF_RE.sub("<<FIG_REF>>", masked)
    # Normalize whitespace runs inside masked prose so wrapping inside figure moves doesn't false-positive.
    return "\n".join(WS_RE.sub(" ", line).strip() for line in masked.splitlines() if line.strip())


def extract_fig_blocks(text: str) -> list[str]:
    return [m.group(0) for m in FIG_ENV_RE.finditer(strip_comments(text))]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path, help="Original unmodified .tex snapshot")
    parser.add_argument("modified", type=Path, help="Modified .tex file to audit")
    parser.add_argument(
        "--show-fig-diff",
        action="store_true",
        help="Also print summary counts of modified figure blocks.",
    )
    args = parser.parse_args()

    if not args.baseline.is_file():
        print(f"Error: baseline file not found: {args.baseline}", file=sys.stderr)
        return 2
    if not args.modified.is_file():
        print(f"Error: modified file not found: {args.modified}", file=sys.stderr)
        return 2

    base_text = args.baseline.read_text(encoding="utf-8", errors="replace")
    mod_text = args.modified.read_text(encoding="utf-8", errors="replace")

    base_masked = mask_allowed(base_text).splitlines()
    mod_masked = mask_allowed(mod_text).splitlines()

    # Ignore pure <<FIG_ENV>> relocations when checking prose equality.
    base_prose = [ln for ln in base_masked if ln != "<<FIG_ENV>>"]
    mod_prose = [ln for ln in mod_masked if ln != "<<FIG_ENV>>"]

    prose_diff = list(
        difflib.unified_diff(
            base_prose,
            mod_prose,
            fromfile=f"{args.baseline} (prose-only)",
            tofile=f"{args.modified} (prose-only)",
            lineterm="",
            n=2,
        )
    )

    if args.show_fig_diff:
        base_figs = extract_fig_blocks(base_text)
        mod_figs = extract_fig_blocks(mod_text)
        print(f"Figure environments: baseline={len(base_figs)}, modified={len(mod_figs)}")

    if not prose_diff:
        print("PASS: Zero non-figure prose alterations detected.")
        return 0

    print("VIOLATION: Detected changes outside figure environments / fig refs:", file=sys.stderr)
    for line in prose_diff:
        print(line, file=sys.stderr)
    print(
        "\nNote: If a flagged line only adjusts a label/reference without a `fig:` prefix "
        "(e.g., `\\ref{overview}`), verify manually that zero prose wording changed.",
        file=sys.stderr,
    )
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
