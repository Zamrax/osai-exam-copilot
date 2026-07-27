#!/usr/bin/env bash
# Builds a markdown report into a PDF using Pandoc + the Eisvogel LaTeX
# template, rendered with Tectonic (self-contained, no full texlive needed).
#
# Usage:
#   ./build-report.sh report.md              -> report.pdf
#   ./build-report.sh report.md out/final.pdf
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${1:-report.md}"
OUT="${2:-${SRC%.md}.pdf}"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "pandoc not found. On Arch/CachyOS: sudo pacman -S pandoc-cli" >&2
  exit 1
fi
if ! command -v tectonic >/dev/null 2>&1; then
  echo "tectonic not found. On Arch/CachyOS: sudo pacman -S tectonic" >&2
  exit 1
fi
if [ ! -f "$SRC" ]; then
  echo "$SRC not found. Copy report-template.md to start one:" >&2
  echo "  cp \"$DIR/report-template.md\" report.md" >&2
  exit 1
fi

pandoc "$SRC" \
  --template "$DIR/eisvogel.latex" \
  --pdf-engine=tectonic \
  --highlight-style=tango \
  -o "$OUT"

echo "Wrote $OUT"
