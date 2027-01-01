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
python3 tools/gunsvg.py >/dev/null
python3 tools/extrasvg.py >/dev/null
python3 tools/versions.py
# promo poster + cassette J-card (HU/EN) into $OUT/promo; also renders docs/img/cover_*.png,
# the manuals' title pages. Needs Pillow and img2pdf (pip install img2pdf).
BROWSER="$BROWSER" python3 tools/promo/render.py "$OUT/promo"
# the second poster (HU/EN): A3 PDF + PNG like the first one, and a 4:5 picture for Facebook
BROWSER="$BROWSER" python3 tools/promo/fbposter.py "$OUT/promo"
# manuals: clickable contents with page numbers, page numbers at the foot,
# chapter bookmarks (tools/toc.py prints twice; needs pypdf + reportlab)
# Without pypdf/reportlab the manuals are still printed, only without the TOC page numbers.
if python3 -c "import pypdf, reportlab" 2>/dev/null; then
  python3 tools/toc.py "$BROWSER" docs/manual.html "$OUT/THEDEEP_hasznalati_utmutato.pdf"
  python3 tools/toc.py "$BROWSER" docs/manual_en.html "$OUT/THEDEEP_user_manual.pdf"
else
  echo "NOTE: python modules pypdf and/or reportlab are missing -> manuals without TOC page numbers."
  echo "      Manjaro: sudo pacman -S python-pypdf python-reportlab   (or: pip install pypdf reportlab)"
  for x in manual.html:THEDEEP_hasznalati_utmutato.pdf manual_en.html:THEDEEP_user_manual.pdf; do
    src=${x%%:*}; pdf=${x##*:}
    "$BROWSER" --headless --disable-gpu --no-sandbox --no-pdf-header-footer \
      --print-to-pdf="$OUT/$pdf" "file://$PWD/docs/$src" 2>/dev/null
    echo "$OUT/$pdf"
  done
fi
# cheatsheets and the one-page "first patrol" guides (each must stay 1 page)
for x in cheat_hu.html:THEDEEP_puskalap.pdf \
         cheat_en.html:THEDEEP_cheatsheet.pdf \
         first_hu.html:THEDEEP_elso_orjarat.pdf \
         first_en.html:THEDEEP_first_patrol.pdf; do
  src=${x%%:*}; pdf=${x##*:}
  "$BROWSER" --headless --disable-gpu --no-sandbox --no-pdf-header-footer \
    --print-to-pdf="$OUT/$pdf" "file://$PWD/docs/$src" 2>/dev/null
  echo "$OUT/$pdf"
done
