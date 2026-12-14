# CLAUDE.md – THE DEEP (Enterprise 128 submarine simulator)

Read this first. With this file and the git bundle you can build, test and extend the game.

## What it is
- An original submarine simulator for the **Enterprise 128** (Z80, Nick + Dave chips, EXOS 2.x).
  It is written in Z80 assembly for **sjasmplus**. The program is an EXOS type-5 `THEDEEP.COM` plus a data file `THEDEEP.DAT`.
  Save files are `THEDEEP.SAV` (game) and `THEDEEP.CAR` (career).
- Setting: a Royal Navy U-class submarine, HMS UNWAVERING, operating from Malta in 1940–44.
  There is a 30-mission career with ranks and medals, plus allied submarines and Force K in fleet missions.
- The game is fully bilingual (Hungarian and English): a menu option chooses the language at runtime.
  Every user-visible string exists in both languages.
- The owner (Balázs) plays it on a **real EP128 with 1 MB RAM from an SD card** (SD/IDE EXOS). 1 MB is the minimum requirement.
- Talk to the owner in **Hungarian**. Code comments and this file are English.
- The game, art and names are original. Do not copy assets from existing games.

## Repository layout
| Path | What |
|---|---|
| `src/main.asm` | Entry, includes, memory map, ASSERTs. Page 0/1 code ends at `prog_end` (must be ≤ 0x8000). |
| `src/help.asm` | In-mission guidance (page 2): `phase_tick` posts “TASK: …” when `mis_phase` changes (search / attack / shadow / return / run); `H` = task + hint page (`help_task`, `help_hint` priority list), `K` = key page (`k_0`…`k_13` strings). |
| `src/*.asm` | `game` (main loop, segment switching, trampolines), `sim` (physics, clock, fuel/battery with real U-class rates: tables `bat_drain`/`bat_chg`/`fuel_drain` in 1/16 resp. 1/256 units per game second), `mtick` (mission_tick, objectives, tutorial), `ships` (AI, convoys), `weapons`, `allies` (friendly subs, Force K, radio), `view`/`view2` (periscope/bridge renderer, full chart), `panel` (cabin instruments, chart table), `land` (land, aground, night lights), `mission` (briefings, career, uniform screen, finale; code3), `menu` (code3), `music`, `sound`, `text`, `screen`, `video`, `math`, `vars` |
| `tools/gen.py` | Generates `src/gen/*.inc`: font, **all strings (HU/EN table `STRINGS`)**, palettes, ship sprites (`ship_img`), and LPT. It `exec`s `panel_gfx.py`, `missions.py`, `pics.py`, `finale.py` and `music.py` (tunes: `TUNES`, original compositions). |
| `tools/finale.py` | Career finale picture (Grand Harbour celebration), drawn at 640×304 and reduced to 160×152 with ≤ 8 colours per 8-line band → `finale.bin` in the DAT; preview `src/gen/finale_preview.png`. Shown by `career_done` (mission.asm) with `music_finale`. |
| `tools/land.py` | Land map (64×64 cells of 512 m) and lighthouses (`LIGHTS`) → `src/gen/land.inc` |
| `tools/missions.py` | The 30 career missions (type, date, target, time limit, allies) |
| `tools/mkdat.py` | Packs `THEDEEP.DAT` (pictures, music, page-2 code `code2.bin` and the overlay `code3.bin`; fixed `ENTRIES` list) |
| `tools/promo/` | Promo poster (A3) and cassette J-card, HU/EN, built by `docs.sh` into `build/docs/promo/` (needs img2pdf + Chrome). It reads ship SVGs and screenshots `docs/img/v5_*/v7_*/v8_*`, `uni/hu_30.png`, `uni/en_30.png`: if you rename those, update `prepare_shots()` in `tools/promo/build.py`. |
| `tools/shipsvg.py` | Ship side-view SVGs for the manual (`docs/img/ships/`) |
| `docs/manual.html`, `docs/manual_en.html` | User manuals (HU/EN). **Edit the HTML directly.** |
| `docs/cheat_hu.html`, `docs/cheat_en.html` | One-page cheatsheets (each must stay **1 page**) |
| `docs/annot.py` | Puts numbered markers on screenshots (cabin figure) |
| `docs/img/` | Screenshots: `v5_…`–`v9_…` by version, `ingame/` periscope crops of each ship, `uni/` uniforms |
| `test/*.src` | Emulator scripts (see below). `test/ephl.cpp` is the headless emulator runner. |
| `build.sh`, `docs.sh` | Build the game, build the PDFs |
| `README.md` | Hungarian user README (SD card, Manjaro build, docs.sh). Keep it up to date. |

`build/` and `src/gen/` are generated and git-ignored.

## Build
```sh
SJASMPLUS=/path/to/sjasmplus ./build.sh   # -> build/thedeep.com, build/THEDEEP.DAT, build/m.sym, build/m.lst
./docs.sh                                 # -> build/docs/*.pdf + build/docs/promo/ (needs Chromium/Chrome, Pillow, img2pdf)
```
- The script runs these steps: land.py → gen.py → `mkdat.py --inc` → sjasmplus → mkdat.py. Python 3 needs Pillow.
- sjasmplus: build it from github.com/z00m128/sjasmplus (cmake), or use the AUR package `sjasmplus-z00m128`.
- Watch the three ASSERTs: `prog_end <= 0x8000` (main program, loaded by EXOS), `code2_end <= 0xC000` (in-game page-2 code) and `code3_end <= 0xC000` (page-2 overlay: menus and mission screens).
  At the last check: `prog_end` 0x78AA (~1.9 KB free), `code2_end` 0xACDB (~4.9 KB free), `code3_end` 0x914A (~11.8 KB free). New menu/screen code goes to code3, new in-game code to code2.
- After `./docs.sh`, check that each cheatsheet PDF is still 1 page, for example with `pypdf` or `pdfinfo`.

## Memory / architecture (important)
- EXOS loads the COM to 0x0100 (page 0/1 segments). On start the program allocates segments.
  Page 2 (0x8000) holds one of two overlay segments, both loaded from the DAT at start:
  - `seg_x` = **code2**, everything that runs during a mission: sim, mtick, view2, weapons, allies, land, help, ship shapes, pictures.
  - `seg_y` = **code3**, the menus and mission screens: menu.asm, mission.asm (title, main menu, briefing, mission_end, debrief, uniform, lost/fail pages, career finale, mission table `mis_tab`, `txt_buf`).
  - Page 0/1 (always present): game loop, screen, music, sound, text, video, panel, view, ships, vars. The ISR calls `snd_frame`→`music_frame`, so music must stay in page 0/1.
  - `cur_p2` holds the segment now in page 2; `exos_leave` restores it. Switch only with `map_x` / `map_y` (they set `cur_p2` and port 0xB2, keep all registers but F).
  - **Trampoline rule:** code3 never calls code2 directly and vice versa. code3 → code2 calls go through `xc_<name>` (map_x, call, map_y) and jumps through `xj_<name>`; page-0/1 → code3 jumps go through `yj_<name>` (game.asm). Add a new trampoline when you add a cross call. A direct cross call crashes (the other segment is not mapped).
  - Variables shared by both (ctrl_mode, music_on, difficulty…) live in vars.asm, not in code2/code3.
  - `dat_p2` (mission.asm) loads DAT entries into page-2 buffers of `seg_y`.
- Video segments: `SEG_VA 0xFC` holds view buffer A, the status line, the message line and the LPT. `SEG_PN 0xFD` is the panel bitmap, also used by the full chart. `SEG_VB 0xFE` is view buffer B.
  Video memory is mapped into **page 3** through `cur_p3`/port 0xB3. Always set `cur_p3` when you remap page 3.
- `exos_enter` sets B2=FF. `exos_leave` restores B2 first.
- Exiting to BASIC: restore the EXOS LPT (Nick F900), then call EXOS 26 with `db 5,'BASIC'`.
- `pset` and `hline` must guard y < 200.
- The interrupt routine latches key presses (`klatch`, which expires after 25 frames). This is needed because slow screens such as the chart redraw would otherwise miss keys.
- Ship slots are **34 bytes** (`SH_SIZE`). The fields are: type +0, state +1, x +3/+4 (m), y +6/+7, heading +8/+9, `SH_SEEN` 19, `SH_DIST` 20, `SH_BRG` 22, `SH_TONS` 30 (for allies this is the name index 0..4), `SH_GUN` 31, `SH_HP` 32 and `SH_FLASH` 33.
  The types are: 1 freighter, 2 tanker, 3 destroyer, 4 torpedo boat, 5 allied sub, 6 cruiser, 7 allied destroyer.
  The flags are `TF_ESCORT` and `TF_ALLY` (`ty_flag`). `is_target` (land.asm) tells whether a ship is a mission target.
- The ship sprites (`spr_table` in gen.py) are indexed by type. Type 6 switches to the Dido sprite from mission 20 on (view.asm `render_ship`).
- The world is 32×32 km. The sub starts in the area, and Malta's harbour is in the SW corner (`PORT_X/PORT_Y`).
- Night: `is_night` and `night_tick` (star shells) live in land.asm. Palettes 48 and 49 are the star-shell palettes.

## Strings and text
- All strings are in `tools/gen.py` `STRINGS` as `(label, 'HUNGARIAN', 'ENGLISH')`. Use upper case.
  Hungarian accents (ÁÉÍÓÖŐÚÜŰ) exist in the font. A text row is 40 characters wide; the message line is one row.
- Print with `pstr` (DE = string). The message line uses `post_msg` (DE = text, A = colour 1 yellow, 2 red, 3 cyan) or `game_msg`.

## Testing with the emulator (headless)
The tests use ep128emu (github.com/istvan-v/ep128emu) as a library plus `test/ephl.cpp`:
1. Build ep128emu with scons. That needs fltk 1.3, libsndfile, portaudio, lua5.3 and the dev packages.
2. Build the runner like this (the include flags are in `test/ephl_flags.txt`):
   ```sh
   cd ep128emu && g++ $(cat ../sub/test/ephl_flags.txt) -o ephl ../sub/test/ephl.cpp -L. -lep128 -lep128emu -lresid -lepcompress $(fltk-config --ldflags) $(pkg-config --libs sndfile portaudio-2.0 lua5.3) -lpthread
   ```
3. Get the ROMs from ep128.hu (`Emu/ep128emu_roms-2.0.11.zip`). The runner needs `exos24uk.rom`, `basic21.rom` and `epfileio.rom` in one ROM directory.
4. Run a test:
   ```sh
   python3 test/mk.py test/X.src /tmp/X.txt        # resolves symbols from build/m.sym -> recompile after EVERY build
   mkdir -p /tmp/run && cp build/thedeep.com build/THEDEEP.DAT /tmp/run/
   cd /tmp/run && ephl <romdir> /tmp/run /tmp/X.txt # screenshots (.ppm, 768x600) land in the CURRENT directory
   ```
- The script commands are `wait N` (frames), `type text|` (the `|` means ENTER), `down XX`/`up XX` (key code in hex), `shot f.ppm`, `peek A N`, `poke A v…`, `pages`, `regs` and `dump`.
  The `.src` files also allow `pokes sym+off v…`, `w16 sym value` and `peeks sym N` (N is hex); mk.py translates them.
- Boot sequence: `wait 700`, then `type              load "file:thedeep.com"|` (with the leading spaces), then `wait 400`.
  Key down and up need about `wait 14` between them.
- Key codes: 46 SPACE, 39 DOWN, 3B UP, 17 TAB, 00 N, 4C P, 02 B.
  On the title screen SPACE leads to the mode menu, and career is 3× DOWN.
- To set up a scene, poke `ships+…`, `sub_x/sub_y` (w16), `conv_spd 0`, `conv_wait 30000`, `clk_hour` and so on after the briefing.
  Good examples are `test/fin_hu.src` (career end: poke `mis_no 30`, `mis_result 1`), `test/igs.src` (one ship per periscope shot), `test/col_hu.src` (charts with convoy and allies) and `test/night.src`.
- Pitfalls:
  - Escorts shell you on the surface. Put the sub at periscope depth (`sub_depth+1 11`, `ballast 128`, `peri_up 1`).
  - Give allies a valid `SH_TONS` name index (0..4), or the radio prints garbage.
  - The full chart redraws every 50 frames, so avoid taking a shot exactly on a 50-frame multiple after opening it.
- Regression check after changes: `test/land.src` (land, aground, chart) and `test/igs.src`. Look at the screenshots: convert them with Pillow and view them.

## Manual workflow
- Add screenshots from emulator runs. Crop the periscope at (84,156,684,274) and the full chart at (64,136,704,542).
  Save them as `docs/img/vN_hu_*.png` and `vN_en_*.png`.
- Figure captions read `N. ábra – …` and `Figure N – …`. After inserting figures, renumber all captions in order (a small regex script).
- Every ship has a side-view drawing (`figure.ship`) and, directly under it, its in-game image (`figure.ig`). The captions name the class and the ships, for example "Arethusa-osztályú könnyűcirkáló (AURORA, PENELOPE) a játékban".
- Make every change in **both** manuals and both cheatsheets, and update README.md where relevant.

## Delivery conventions (owner's wishes)
- Deliver to the owner: `THEDEEP.COM`, `THEDEEP.DAT`, the 4 PDFs, `README.md`, the source zip and a **fresh git bundle** (`git bundle create thedeep.bundle --all`). Always attach the bundle.
- Commit with clear messages. Realism is valued (historical ships, weapons, dates), but playability wins where noted in the manual.
