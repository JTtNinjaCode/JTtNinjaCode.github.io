#!/usr/bin/env bash
# Print pandoc -V options telling the template which CJK glyphs to load.
# Google Fonts' text= parameter returns a font containing only the listed
# characters, so a page downloads just the Han glyphs it actually uses.
# Pages with very many distinct characters (URL would get too long) fall
# back to the full, unicode-range-sliced Noto Serif TC.
# Usage: scripts/font-vars.sh FILE...   (the page source plus the blog index)
set -euo pipefail

MAX=1200
chars=$(LC_ALL=C.UTF-8 grep -ohP '[\x{2E80}-\x{9FFF}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]' "$@" | sort -u | tr -d '\n' || true)
count=$(printf '%s' "$chars" | LC_ALL=C.UTF-8 wc -m)

if [ "$count" -eq 0 ]; then
    exit 0
elif [ "$count" -gt "$MAX" ]; then
    echo "-V cjk_full=true"
else
    echo "-V cjk_text=$chars"
fi
