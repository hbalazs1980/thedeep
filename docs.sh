#!/bin/sh
# Builds the manuals and cheatsheets (HU + EN) as PDF from docs/*.html.
# Needs python3 and Chromium or Google Chrome.  Usage: ./docs.sh [output dir]
set -e
cd "$(dirname "$0")"
OUT=$(realpath -m "${1:-build/docs}")
mkdir -p "$OUT"
BROWSER=${BROWSER:-}
if [ -z "$BROWSER" ]; then
  for b in chromium chromium-browser google-chrome google-chrome-stable; do
    command -v $b >/dev/null 2>&1 && BROWSER=$b && break
  done
fi
[ -n "$BROWSER" ] || { echo "Chromium or Google Chrome is needed (or set BROWSER=...)"; exit 1; }
python3 tools/shipsvg.py >/dev/null
# promo poster + cassette J-card (HU/EN) into $OUT/promo; also renders docs/img/cover_*.png,
# the manuals' title pages. Needs Pillow and img2pdf (pip install img2pdf).
BROWSER="$BROWSER" python3 tools/promo/render.py "$OUT/promo"
# manuals: clickable contents with page numbers, page numbers at the foot,
# chapter bookmarks (tools/toc.py prints twice; needs pypdf + reportlab)
python3 tools/toc.py "$BROWSER" docs/manual.html "$OUT/THEDEEP_hasznalati_utmutato.pdf" 2>/dev/null
python3 tools/toc.py "$BROWSER" docs/manual_en.html "$OUT/THEDEEP_user_manual.pdf" 2>/dev/null
for x in cheat_hu.html:THEDEEP_puskalap.pdf \
         cheat_en.html:THEDEEP_cheatsheet.pdf; do
  src=${x%%:*}; pdf=${x##*:}
  "$BROWSER" --headless --disable-gpu --no-sandbox --no-pdf-header-footer \
    --print-to-pdf="$OUT/$pdf" "file://$PWD/docs/$src" 2>/dev/null
  echo "$OUT/$pdf"
done
