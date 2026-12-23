#!/usr/bin/env bash
# THE DEEP: az összes zene és hangeffekt MP3-ba, a valódi játékkódból.
# A játékot egy fej nélküli (ablak nélküli) ep128emu futtatja, a szkript
# lejátszatja vele a dallamokat és az effekteket, felveszi WAV-ba, majd
# ffmpeg-gel MP3-at készít.
#
# Használat a forrás gyökeréből:   bash tools/hangok.sh [kimeneti mappa]
#   alapból ./hangok és ./hangok.zip
# Első futáskor letölti és lefordítja az ep128emu-t (~/src/ep128emu, pár perc)
# és a sjasmplus assemblert (~/src/sjasmplus), és letölti a ROM-okat
# (ep128.hu).  Később csak a játékot fordítja és a hangokat veszi fel (~1 perc).
# Csomagok: Manjarón/Archon a pacman telepíti (sudo), Debianon/Ubuntun apt-get.
# THEDEEP_NOPKG=1: a csomagtelepítés kihagyása.  THEDEEP_SRC: a ~/src helyett.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(realpath -m "${1:-$ROOT/hangok}")
SRC="${THEDEEP_SRC:-$HOME/src}"
EMU="$SRC/ep128emu"
SJ="$SRC/sjasmplus"
WORK="$ROOT/build/hangok"
ROMZIP="https://ep128.hu/Emu/ep128emu_roms-2.0.11.zip"

echo "== 1/7 Csomagok =="
if [ "${THEDEEP_NOPKG:-0}" != 1 ]; then
  if command -v pacman >/dev/null; then
    sudo pacman -S --needed base-devel git scons fltk1.3 portaudio libsndfile lua53 \
         curl unzip zip ffmpeg python python-pillow
  elif command -v apt-get >/dev/null; then
    sudo apt-get install -y build-essential git scons libfltk1.3-dev portaudio19-dev \
         libsndfile1-dev liblua5.3-dev curl unzip zip ffmpeg python3 python3-pil
  else
    echo "Ismeretlen disztribúció: telepítsd kézzel a fenti csomagokat, majd THEDEEP_NOPKG=1."
  fi
fi

# Arch: az "fltk" már 1.4-es, az emulátor az 1.3-ashoz készült (fltk-config1.3)
SHIM="$WORK/shim"; mkdir -p "$SHIM"
if command -v fltk-config1.3 >/dev/null; then ln -sf "$(command -v fltk-config1.3)" "$SHIM/fltk-config"; fi
export PATH="$SHIM:$PATH"
LUA=lua53; pkg-config --exists lua53 2>/dev/null || LUA=lua5.3

echo "== 2/7 ep128emu könyvtárak: $EMU =="
if [ ! -f "$EMU/libep128emu.a" ] || [ ! -f "$EMU/libep128.a" ] || [ ! -f "$EMU/libresid.a" ] || [ ! -f "$EMU/libepcompress.a" ]; then
  mkdir -p "$SRC"
  [ -d "$EMU/.git" ] || git clone https://github.com/istvan-v/ep128emu.git "$EMU"
  # a mai SCons ParseConfig() None-t ad vissza, a 2020-as SConstruct ezt hibának veszi
  sed -i 's/^\(\s*\)if not env.ParseConfig(packageConfigs\[pkgName\]\[0\] + s):/\1if env.ParseConfig(packageConfigs[pkgName][0] + s) == 0:/' "$EMU/SConstruct"
  (cd "$EMU" && scons -j"$(nproc)" libep128emu.a libep128.a libresid.a libepcompress.a)
fi

echo "== 3/7 sjasmplus: $SJ =="
if [ ! -x "$SJ/sjasmplus" ]; then
  mkdir -p "$SRC"
  [ -d "$SJ/.git" ] || git clone --depth 1 --branch v1.24.1 --recurse-submodules --shallow-submodules https://github.com/z00m128/sjasmplus.git "$SJ"
  make -C "$SJ" -j"$(nproc)" >/dev/null
fi

echo "== 4/7 Fej nélküli emulátor (test/ephl.cpp) =="
mkdir -p "$WORK"
EPHL="$WORK/ephl"
if [ ! -x "$EPHL" ] || [ "$ROOT/test/ephl.cpp" -nt "$EPHL" ]; then
  (cd "$EMU" && g++ -O2 -fno-inline-functions -ffast-math -DHAVE_STDINT_H -DHAVE_LINUX_FD_H -DHAVE_LUA_H \
     -DENABLE_SDEXT -DENABLE_RESID -I. -Isrc -Iz80 $(fltk-config --cxxflags) \
     $(pkg-config --cflags sndfile portaudio-2.0 $LUA) \
     -o "$EPHL" "$ROOT/test/ephl.cpp" src/ep128vm.cpp \
     -L. -lep128 -lep128emu -lresid -lepcompress $(fltk-config --ldflags) \
     $(pkg-config --libs sndfile portaudio-2.0 $LUA) -lpthread)
fi

echo "== 5/7 ROM-ok (ep128.hu) =="
if [ ! -f "$WORK/roms/exos21.rom" ]; then
  mkdir -p "$WORK/roms"
  curl -fL -o "$WORK/roms.zip" "$ROMZIP"
  unzip -o -q -j "$WORK/roms.zip" -d "$WORK/roms"
  rm -f "$WORK/roms.zip"
fi

echo "== 6/7 A játék fordítása és a felvétel =="
SJASMPLUS="$SJ/sjasmplus" "$ROOT/build.sh"
RUN="$WORK/run"; rm -rf "$RUN"; mkdir -p "$RUN"
cp "$ROOT/build/thedeep.com" "$ROOT/build/THEDEEP.DAT" "$RUN/"
python3 "$ROOT/tools/jukebox.py" "$RUN" >/dev/null
python3 "$ROOT/test/mk.py" "$RUN/jb.src" "$RUN/jb.txt"
(cd "$RUN" && "$EPHL" "$WORK/roms" . jb.txt >ephl.log 2>&1)

echo "== 7/7 MP3: $OUT =="
mkdir -p "$OUT"
while read -r wav mp3; do
  [ -f "$RUN/$wav.wav" ] || { echo "Hiányzik: $wav.wav (lásd $RUN/ephl.log)"; exit 1; }
  ffmpeg -nostdin -y -loglevel error -i "$RUN/$wav.wav" -codec:a libmp3lame -qscale:a 2 "$OUT/$mp3.mp3"
done <<'LIST'
m_title zene_01_cimkep
m_brief zene_02_eligazitas
m_game0 zene_03_orjarat
m_game1 zene_03b_csendes_melyseg
m_game2 zene_03c_orjarat_indulo
m_game3 zene_03d_vadaszat
m_game4 zene_03e_hajnal
m_game5 zene_03f_malta
m_victory zene_04_gyozelem
m_sad zene_05_kudarc
m_funeral zene_06_gyaszindulo
m_finale zene_07_karrier_finale
f_ping fx_01_asdic_ping
f_torp fx_02_torpedo_kilovese
f_boom fx_03_robbanas_talalat
f_far fx_04_tavoli_robbanas
f_dchg fx_05_melysegi_bomba
f_klaxon fx_06_merulesi_kurt
f_bell fx_07_riado_csengo
f_beep fx_08_menu_csippanas
f_creak fx_09_hajotest_nyikorgas
f_splash fx_10_becsapodas_vizbe
f_gun fx_11_fedelzeti_loveg
f_mg fx_12_geppuska
f_plane fx_13_repulogep
f_wave fx_14_vihar_hullam
f_wind fx_15_vihar_szelsuvitas
f_rasp fx_16_aknakabel_surlodas
f_squeal fx_17_aknakabel_csikorgas
f_cable fx_18_aknakabel_egyutt
f_sonar fx_20_szonar_csippanas
f_gunmiss fx_21_loveg_loves_vizoszlop
f_gunhit fx_22_loveg_loves_talalat
f_planefar fx_23_repulogep_tavol
f_planenear fx_24_repulogep_kozel
f_planein fx_25_repulogep_kozeledik
LIST
(cd "$(dirname "$OUT")" && rm -f "$(basename "$OUT").zip" && zip -q -r "$(basename "$OUT").zip" "$(basename "$OUT")")
echo
echo "Kész: $(ls "$OUT"/*.mp3 | wc -l) MP3 itt: $OUT  (és $OUT.zip)"
