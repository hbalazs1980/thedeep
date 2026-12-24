#!/bin/sh
set -e
cd "$(dirname "$0")"
mkdir -p build src/gen
python3 tools/land.py
python3 tools/gen.py >/dev/null
python3 tools/flag.py
python3 tools/mkdat.py --inc >/dev/null
(cd src && ${SJASMPLUS:-sjasmplus} --nologo --msg=war --lst=../build/m.lst --sym=../build/m.sym "$@" main.asm)
python3 tools/mkdat.py
