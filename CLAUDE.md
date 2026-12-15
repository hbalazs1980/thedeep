# CLAUDE.md – THE DEEP (Enterprise 128 submarine simulator)

Read this first. With this file and the git bundle you can build, test and extend the game.

## What it is
- An original submarine simulator for the **Enterprise 128** (Z80, Nick + Dave chips, EXOS 2.x).
  It is written in Z80 assembly for **sjasmplus**. The program is an EXOS type-5 `THEDEEP.COM` plus a data file `THEDEEP.DAT`.
  Save files are `THEDEEP1.SAV`..`THEDEEP5.SAV` (game, 5 slots) and `THEDEEP.CAR` (career).
- Setting: a Royal Navy U-class submarine, HMS UNDERTOW, operating from Malta in 1940–44.
  There is a 30-mission career with ranks and medals, plus allied submarines and Force K in fleet missions.
- The game is fully bilingual (Hungarian and English): a menu option chooses the language at runtime.
  Every user-visible string exists in both languages.
- The owner (Balázs) plays it on a **real EP128 with 1 MB RAM from an SD card** (SD/IDE EXOS). The real minimum is **128 KB** (unexpanded EP128): page 0/1, `seg_x`, `seg_y` and the video segments FC–FE. `start` (main.asm) checks `seg_y != 0` (`seg_got` does not reach 3 even on 1 MB, do not test it), else it shows `m_nomem` (128 KB FREE RAM NEEDED). Tested in ep128emu at 128 KB (`EP_RAM=128` env var of the runner) and 1 MB. Keep it that way: a new segment would raise the requirement.
- Talk to the owner in **Hungarian**. Code comments and this file are English.
- The game, art and names are original. Do not copy assets from existing games.

## Repository layout
| Path | What |
|---|---|
| `src/main.asm` | Entry, includes, memory map, ASSERTs. Page 0/1 code ends at `prog_end` (must be ≤ 0x8000). |
| `src/help.asm` | In-mission guidance (page 2): `phase_tick` posts “TASK: …” when `mis_phase` changes (search / attack / shadow / return / run); `H` = task + hint page (`help_task`, `help_hint` priority list), `K` = key page (`k_0`…`k_13` strings). |
| damage model | `sec_cond` (vars.asm, 6 bytes: bow, tower, battery, engine, stern, hull; 100 = intact). `add_damage` (ships.asm, random section) / `add_damage_z` (C = section) takes 3× the points from one section, overflow goes to the hull; `dmg_recalc` sets `damage` = sum of deficits / 3 (100 = sunk). Effects below 50%: bow reload half speed (sim `tubes_tick`), tower radio out (allies `radio_key`) and <25% periscope (sim P key), battery 2× drain, engine half speed, stern half turn rate, hull leak. Dock repair: +1% per section every `REP_SEC` = 240 game s (sim.asm). `D` = `dmg_show` (src/dmg.asm, code3, via `yc_dmg_show`) with the side view from `src/gen/dmgsub.inc` (gen.py `_dmg_shape`, spans in 2-px units, palette `DMG_C1..3` in bands 2–8). Save magic is `TDP9`. Crush (sim.asm `crush_check`): below 100 m the hull section takes damage (faster deeper); hull 0% or depth ≥ `CRUSH_D` (150) = `game_over`. |
| minefields | `MINES` in tools/land.py (cell rectangle, mine depth, first career mission; asserted off land and off start points) → `mine_tab` in land.inc. land.asm `mine_tick` (from sim_tick): entry message, cable scrape below the mine depth, hit chance `rnd16 < 7*knots` above it (30 damage). `mine_on` = active in this mission (career: `mis_no >= first`, other modes: all). view2 `map_mines` draws the red checker dots on the full chart. |
| torpedo depth | `tdepth` (F key, 0 shallow / 1 deep). Torpedo slot flags at +11: bit0 dud, bit1 erratic, bit2 deep, bit3/bit4 message shown. Deep runs skip destroyers/torpedo boats (`torp_one`) and take extra HP from merchants (`torp_hit`). Erratic chance 8/256 + `sea_state`*8 when shallow. Panel letter `s_tdep` after the TORP lamps. |
| weather | `sea_state` 0..3 and `fog` (vars). land.asm `wx_init` (new_game; calm in the tutorial and career mission 1), `wx_vis` (visibility: fog ≤ 2500 m, gale ×3/4), `wx_sonar` (hydrophone range), `wx_heave` (random `sub_vz` kicks at 2–24 m), `wx_msg`/`wx_text`. Palettes 50/51 (fog day/night) and 52 (gale) chosen in `view_tod`. Gale: surface speed ×3/4, no aircraft. |
| special missions | Mission types `MT_LAND` 6 / `MT_RESC` 7 (missions.py, mission.asm). `MR_GOAL` indexes `sp_tab` (mtick.asm: x, y in 128 m, minutes + 0x80 for night only, radius /16 m); `sp_point` returns the point. `objective_done .spec`: within the radius, depth < 2 m, stopped (and night) → `mis_rcn` counts minutes. view2 `map_spot` draws the white mark; help phases 5/6 (`p_land`/`p_resc`), hints `t_spc1/2`. Missions 13 (rescue) and 28 (Husky landing). Briefings have at most 8 text lines (asserted). |
| patrol log, hall of fame | `src/log.asm` (code3). Page-0/1 vars (EXOS reads into them, page 2 is EXOS's during a call): `car_cap` (name, 10), `car_id`, `car_log` (30 × tons, ships, tries) → THEDEEP.LOG; `hof` (5 × 16: name, id, tons, rank, missions) → THEDEEP.HOF. `log_new` (career_new: name entry `name_entry`, typed letters via `khit`/`ne_keys` or up/down over `ne_abc`), `log_mission` (mission_end, every try), `hof_update` (after career_award, sorted by tons), `log_view`/`hof_show` (main menu item 2, finale). Dates come from `src/gen/mdates.inc` (missions.py). Not part of the .SAV. |
| `src/*.asm` | `game` (main loop, segment switching, trampolines), `sim` (physics, clock, fuel/battery with real U-class rates: tables `bat_drain`/`bat_chg`/`fuel_drain` in 1/16 resp. 1/256 units per game second), `mtick` (mission_tick, objectives, tutorial), `ships` (AI, convoys), `weapons`, `allies` (friendly subs, Force K, radio), `view`/`view2` (periscope/bridge renderer, full chart), `panel` (cabin instruments, chart table), `land` (land, aground, night lights), `mission` (briefings, career, uniform screen, finale; code3), `menu` (code3), `music`, `sound`, `text`, `screen`, `video`, `math`, `vars` |
| `tools/gen.py` | Generates `src/gen/*.inc`: font, **all strings (HU/EN table `STRINGS`)**, palettes, ship sprites (`ship_img`), and LPT. It `exec`s `panel_gfx.py`, `missions.py`, `pics.py`, `finale.py` and `music.py` (tunes: `TUNES`, original compositions). |
| `tools/finale.py` | Career finale picture (Grand Harbour celebration), drawn at 640×304 and reduced to 160×152 with ≤ 8 colours per 8-line band → `finale.bin` in the DAT; preview `src/gen/finale_preview.png`. Shown by `career_done` (mission.asm) with `music_finale`. |
| `tools/land.py` | Land map (64×64 cells of 512 m) and lighthouses (`LIGHTS`) → `src/gen/land.inc` |
| `tools/missions.py` | The 30 career missions (type, date, target, time limit, allies) |
| `tools/mkdat.py` | Packs `THEDEEP.DAT` (pictures, music, page-2 code `code2.bin` and the overlay `code3.bin`; fixed `ENTRIES` list) |
| `tools/promo/` | Promo poster (A3) and cassette J-card, HU/EN, built by `docs.sh` into `build/docs/promo/` (needs img2pdf + Chrome). Fonts (Inter, Unifont subsets) are embedded from `tools/promo/fonts/` with @font-face, so nothing has to be installed. It reads ship SVGs and screenshots `docs/img/v5_*/v7_*/v8_*/v18_*_attack` (attack = test/dfire_hu/en.src shot df4), `uni/hu_30.png`, `uni/en_30.png`: if you rename those, update `prepare_shots()` in `tools/promo/build.py`. |
| `tools/shipsvg.py` | Ship side-view SVGs for the manual (`docs/img/ships/`) |
| `docs/manual.html`, `docs/manual_en.html` | User manuals (HU/EN). **Edit the HTML directly.** |
| `docs/cheat_hu.html`, `docs/cheat_en.html` | One-page cheatsheets (each must stay **1 page**) |
| `docs/annot.py` | Puts numbered markers on screenshots (cabin figure) |
| `docs/img/` | (`cover_*.png` are generated by `docs.sh` and git-ignored.) Screenshots: `v5_…`–`v9_…` by version, `ingame/` periscope crops of each ship (`ownsub.png` = outside view crop from test/extsub.src, shot own.ppm, crop 104,130-664,250), `uni/` uniforms |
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
  At the last check (2026-12-15 ~17:00): `code2_end` 0xBEC2 (~320 bytes free), `code3_end` 0xBE05 (~500 bytes). Page 0/1: the code ends just before the `ALIGN 256` boundary 0x4300 (address of the `INCLUDE "gen/tables.inc"` line in build/m.lst; one byte past it pushes all data down by 256 and the prog_end ASSERT fails); `prog_end` 0x7F45 (~190 bytes to 0x8000). New menu/screen code goes to code3 or to a DAT overlay over tx_block (tours, patrol log); page-like in-game screens can also live in code3 behind a `yc_` trampoline.
- After `./docs.sh`, check that each cheatsheet PDF is still 1 page, for example with `pypdf` or `pdfinfo`.

## Memory / architecture (important)
- EXOS loads the COM to 0x0100 (page 0/1 segments). On start the program allocates segments.
  Page 2 (0x8000) holds one of two overlay segments, both loaded from the DAT at start:
  - `seg_x` = **code2**, everything that runs during a mission: sim, mtick, view2, weapons, allies, land, help, ship shapes, pictures.
  - `seg_y` = **code3**, the menus and mission screens: menu.asm, mission.asm (title, main menu, briefing, mission_end, debrief, uniform, lost/fail pages, career finale, mission table `mis_tab`, `txt_buf`), log.asm, and the **ship sprites** `gen/ships.inc`: `render_ship` (view.asm) calls `map_y` before reading `spr_table` and `map_x` again at `.done` (before `ship_lights`).
  - Page 0/1 (always present): game loop, screen, music, sound, text, video, panel, view, ships, vars. The ISR calls `snd_frame`→`music_frame`, so music must stay in page 0/1.
  - `cur_p2` holds the segment now in page 2; `exos_leave` restores it. Switch only with `map_x` / `map_y` (they set `cur_p2` and port 0xB2, keep all registers but F).
  - **Trampoline rule:** code3 never calls code2 directly and vice versa. code3 → code2 calls go through `xc_<name>` (map_x, call, map_y) and jumps through `xj_<name>`; page-0/1 → code3 jumps go through `yj_<name>` (game.asm). Add a new trampoline when you add a cross call. A direct cross call crashes (the other segment is not mapped).
  - Variables shared by both (ctrl_mode, music_on, difficulty…) live in vars.asm, not in code2/code3.
  - `dat_p2` (mission.asm) loads DAT entries into page-2 buffers of `seg_y`.
- Full chart (view2.asm): `map_zs` zoom, `map_cx/map_cy` centre (m), `map_sel` (ship slot, FF = own), `map_fol` (1 = centre follows the selection; `map_origin` then copies `sel_pos`). `map_keys` (called from the game.asm map block): arrows scroll by span/4 (fol=0, centre re-derived from the clamped origin), O/I/U pick own / next enemy shown (<9 km) / next ally, off-chart pick sets fol=1, ENTER fol=1. `sel_frame` draws the white 13×13 frame (ml_mark rows). Zoom label row 13, info rows 14-17, legend rows 19-23 (`map_leg`, strings s_mzoom, s_ml1..5). sim.asm `handle_input` ignores the arrows (rudder/planes/SPACE ballast) while `map_on`. Tests: test/map_hu/en.src. Page 0/1 is nearly full (prog_end ~0x7FA6).
- Outside view (view2.asm `render_ext`): boat row `ext_by` = EXT_Y0 (52) + min(depth, EXT_SINK 48); surface row = ext_by - depth (FF above the picture). Palette recomputed when the depth changes (`ext_ys_old` holds the last depth; FE = invalid); water band depth = depth + y - ext_by. Wash dots behind the screws from `wash_tab` by telegraph (stop none, astern = slow); on the surface clamped to the waterline. Tests: test/ext_hu/en.src.
- Profiling: the runner has `prof N file` (PC histogram) and `profs N file` (PC + 6 stack words, every 97 us for N frames). test/prof.src / test/profs.src run the perf scenario (periscope, hydrophone, bridge, chart); `python3 tools/profile.py p0.txt 30` prints inclusive/exclusive % per routine. loop_cnt per 500 frames (2026-12-15, after the speed-ups): periscope ~DC-E3 (limited by the 2-vblank swap), hydrophone F0 (was B4), bridge AE-B9 (was 9A). Done: hydrophone clears only the bar band + erases the 8 bubbles of that buffer (`hy_clear`, `hy_rec` per buffer, draw_hydro in view2.asm); `bridge_front` skips the 640-byte fill when rows 120-127 are intact; `post_msg` does not redraw the same fixed message (str_block) while it is shown, it only extends the timer and sets txt_ptr/colour as a fresh post would. Tried and reverted: clearing only rows 10-11 instead of 0-11 (something tracked draws into rows 0-9 and showed in the status line).
- Video segments: `SEG_VA 0xFC` holds view buffer A, the status line, the message line and the LPT. `SEG_PN 0xFD` is the panel bitmap, also used by the full chart. `SEG_VB 0xFE` is view buffer B.
  Video memory is mapped into **page 3** through `cur_p3`/port 0xB3. Always set `cur_p3` when you remap page 3.
- `exos_enter` sets B2=FF. `exos_leave` restores B2 first.
- Exiting to BASIC: restore the EXOS LPT (Nick F900), then call EXOS 26 with `db 5,'BASIC'`.
- `pset` and `hline` must guard y < 200.
- The interrupt routine latches key presses (`klatch`, which expires after 25 frames). This is needed because slow screens such as the chart redraw would otherwise miss keys.
- Ship slots are **34 bytes** (`SH_SIZE`). The fields are: type +0, state +1, x +3/+4 (m), y +6/+7, heading +8/+9, `SH_SEEN` 19, `SH_DIST` 20, `SH_BRG` 22, `SH_TONS` 30 (for allies this is the name index 0..4), `SH_GUN` 31, `SH_HP` 32 and `SH_FLASH` 33.
  The types are: 1 freighter, 2 tanker, 3 destroyer, 4 torpedo boat, 5 allied sub, 6 cruiser, 7 allied destroyer, 8 hospital ship (`T_HOSP`, flag `TF_HOSP`).
- Hospital ship (land.asm): `hosp_init` (new_game) may put one in slot 15 (`HOSP_SLOT`), `hosp_tick` sails it straight at 12 kn. `ship_vis` gives it 7 km visibility at night (lit), use it instead of `cur_vis` for ship visibility.
  Any torpedo hit sinks it (ships.asm torpedo hit) and `ship_sinking` sets `mis_result 4` → `hosp_page` (court martial, retry). Charts: TAB white box + red cross (view2), cabin red cross (panel `map_cross`). spr_table order: types 1..8, then Dido (index 9).
  The flags are `TF_ESCORT` and `TF_ALLY` (`ty_flag`). `is_target` (land.asm) tells whether a ship is a mission target.
- MP3 export: `bash tools/hangok.sh [outdir]` (for Balázs too): builds ep128emu libs + sjasmplus in ~/src (THEDEEP_SRC), test/ephl.cpp -> build/hangok/ephl, ROMs, ./build.sh, tools/jukebox.py OUTDIR -> jb.src, test/mk.py, runner `wav`, ffmpeg (-nostdin!) with a HU name list. New tune/effect: add it to jukebox.py AND the name list in hangok.sh. Tested end-to-end on Ubuntu from scratch.
- Sky (land.asm `draw_sky`, called from draw_periscope before draw_land): clouds (gen/clouds.inc from tools/gen.py `_clouds`: 16 clouds, bit-reversed order so the first k spread round; `cld_cnt[sea*4 + mission bits]` = how many), sun (06:00-19:00, `sun_draw`), moon with phase + stars at night (`moon_draw`, `stars_draw`, cover < 12 / < 8). Shapes are rows of x0,x1 bottom up drawn by `sky_obj` (X4: x and height x4). Speed: per back buffer a key (`sky_key`: cloud/star screen offsets, clock min+hour, zoom, weather, cover; 0xFE when off) + extent (`sky_st`); unchanged key = redraw only rows inside the wiped band (band_tab), else wipe old extent and redraw. Sky rows are kept out of hl_ymin/hl_ymax. `sky_inval` (render_view .full), `sky_inval_all` (render_ext). Menu SKY GRAPHICS = `sky_on` (not saved). Test: test/sky_hu/en.src, test/menu_hu/en.src. Cost: periscope ~3%, bridge ~7% (test/perf.src).
- hline's middle fill is unrolled x4 (video.asm).
- Red crosses (view.asm): the hosp sprite (tools/gen.py) uses colour 2 only for the crosses. `render_ship` calls `hosp_mark` for T_HOSP, which sets band bits in `hp_new` for sprite rows 22-30 and 0-4; `hosp_pal` (before swap_view, skipped during flash_t) writes ALARM_COL or pv_c2 into pal_buf c2 of changed bands and sets pal_req. set_view_palette/flash_view_palette zero `hp_cur`. Side effect: another ship in the same bands gets reddish colour-2 pixels.
- Wording (HU): the sub's patrol is 'őrjárat' (never 'járőr' = the person), the log is 'HADINAPLÓ'.
- The ship sprites (`spr_table` in gen.py) are indexed by type. Type 6 switches to the Dido sprite from mission 20 on (view.asm `render_ship`).
- The world is 32×32 km. The sub starts in the area, and Malta's harbour is in the SW corner (`PORT_X/PORT_Y`).
- Night: `is_night` and `night_tick` (star shells) live in land.asm. Palettes 48 and 49 are the star-shell palettes.
- Sound (sound.asm): `snd_play` (A = FX_*, B = pan) restarts the effect's voice; `snd_amb` plays only if that voice is free (ambient sounds). Storm: `wx_sound` (from `wx_heave`, once a game second) plays FX_WAVE / FX_WIND; mine cable: FX_RASP + FX_SQUEAL where `m_cable` is posted.
  `tools/jukebox.py` writes a harness script that pokes `mus_ch` / `voices` and records each tune/effect with the runner's `wav` command (then ffmpeg → MP3, see README).
- Redefinable keys: `key_def` (31 default codes, order = the keys page; action n = '@'+('A'+n) in tutorial texts) and `key_bind` (at `key_def+KB_OFS`) in vars.asm, file THEDEEP.KEY (magic "K2"; an old K1 file = defaults). The keys page has `KL_ROWS` = 16 rows in the left column (keys.asm), `key_load/key_save/key_reset/key_prepare` in main.asm.
  `kbd_scan` (ISR) calls `kbd_remap` when `kmap_on`: it turns `kbd` into the logical matrix using `kmap_list` (only the changed pairs). `game_loop` sets `kmap_on` every loop; `scr_open` and `title_frame` clear it, so menus and pages read the real keys.
  Game code keeps testing the default codes (KEYTEST/KEYHIT). The menu page is src/keys.asm (code3, names in gen `keys.inc`); the in-game K page calls `yc_keys_list` when `key_custom` is NZ.
- code3 texts (tools/gen.py): labels `t_N`/`u_N` (tutorial task/hint), `e_N` (echo page), `y_*` (save slots) are not in str_block (page 0/1 is full) but in `tx_block` (keys.asm, code3), one language at a time from DAT entries `tx_hu`/`tx_en` (game.asm `tx_load`, called at start and by `lang_toggle`; slower language switch: EN test scripts need `wait 100` after the language SPACE). `tut_tab` indexes t_0,u_0,t_1,…,then e_0… (`ECH_BASE`); `tut_fmt` (keys.asm) copies entry A to `tut_buf` (page 0/1) and expands `@`+letter into the bound key's name. y_* labels are plain `equ tx_block+n`.
- **KIKÉPZÉS (training, game_mode GM_TUT)**: mode menu item 0 opens `train_menu` (src/train.asm, code3): 5 lessons + back to the main menu. `tut_les` = lesson, `les_tab` = first/end step per lesson (0-8, 8-15, 15-24, 24-28, 28-29; `TUT_N` 29 steps in `tut_ctab`, texts t_N/u_N in gen.py, '@_' = action 30 (L) via `_keyfix`). `les_init` (end of apply_mission) sets tut_step/tut_end/tr_seen from `les_seen` (each lesson only shows its own new tours: 0 panel 0xFC, 1 bridge/bino/chart/outside 0xC3, 2 hydrophone 0x7F, 3 periscope 0xBF, 4 none 0xFF), lesson 0 starts stopped (telegraph 1, speed 0: steps slow / full / stop / astern / full) and the attack lesson's start (10 m, electric, slow, periscope down). Per tick: mtick.asm `tut_go` (code2) runs `tour_check` and then `yc_tut_tick` → train.asm `tut_tick` (code3; calls tut_fmt directly). `TUT_SHIP` 26 releases the target ship, `TUT_EXT` 14 is the outside-view step; step 18 `tc_hold` = 6..16 m with ballast 116..140 (TANKS red mark) (sim.asm sets `tut_flag`; `map_close` sets it too). Lesson done: mis_result 1 → mission_end → `train_done` (picture D_TRAINPIC from tools/trainpic.py, text rows 19-23) → `tr_back`=1 → title screen → main_menu jumps to train_menu with the next lesson selected. Lesson briefings are br 33..37 (tools/missions.py EXTRA_TXT). The training still uses mission record 30 (a tonnage mission), so the briefing page prints `les_goal` (y_lg0..4 + y_lgo, train.asm) instead of objective_line/limit, and help_task shows only h_otut + weather for GM_TUT (tests brief_hu/en: b3 = objective page, h = H page). Menus (menu.asm `menu_draw`): title row 0, row 1 blank; ≤5 items at rows 2,4,..10, 6+ items at rows 2,3,.. (hint row 12). Test mode_hu/en = mode menu shot (docs v5_*_mode). `tut_les`/`tr_back` live after SAVE_END (not saved, not cleared by new_game_state). Tests: test/genles.py writes les0..4_hu, les2_en, les4_en and tour0/1/3_hu/en (lesson tours, two shots 8 frames apart for the blinking frame); old tutorial-based tests now press one more SPACE (lesson menu). tut_hu/tut_en.src are obsolete (their first 50 lines are the EN head).
- Seabed: land.asm `floor_tick` (called from sim every tick, recomputes only when the 512 m cell changes) mirrors tools/land.py `seabed()`: ring search for land up to `FLOOR_R` 8 cells → 20 m per cell (+hash noise), open sea 176..191 m, `bank_tab` from land.py BANKS (cap, or 0x80|d = minimum; under minefield A ≥ 85 m, land.py asserts room under every minefield). Result `floor_d`; sim `.dpos` clamps the depth to it (hard hit = damage + m_seabed). build/depth_preview.png shows it. Test: test/floor.src.
- Echo sounder (Type 758N): `echo_on` (vars, reset in mission init), mtick.asm `echo_tick` samples (floor_d+noise, depth) every 8 game s into `echo_buf` (ring, `ECHO_N` 128) and posts `m_keel` every 4th sample. ships.asm sonar range +`ECHO_HEAR` (2500 m) while on. L = `yc_echo_show` → echo.asm (code3): paper bands with `ECH_C0..3`, scale 50 m = 24 lines (`ech_y`), SPACE toggles, ESC back. Tests: test/echo_hu/en.src.
- Save slots: slots.asm (code3) `slot_pick` (A = 0 save / 1 load → '1'..'5' or 0) reads `SLOT_HDR` bytes of each file into `dat_buf` (must be page 0/1: EXOS maps its own segment into page 2 during file I/O!) and shows mode/mission/day/time; caller does `scr_close` and puts the digit into `SAVE_SLOT` (game.asm, the digit of save_name). F1/F2 in game.asm, LOAD in menu.asm. Test: test/sv2.src, slot_hu/en.src.
- Sky at X4 (zoom / binoculars): clouds keep their base row and are drawn 4× wide and tall (the sky band is only rows 20..55, a lifted cloud would leave it). Test: test/bino_hu.src.
- Speed (render): the periscope label row (rows 12..19) and the status line are cached per character (`lbl_on`, `lbl_ptr`, `lbl_col`; shadows `lbl_sh` per view buffer and `stat_sh`). pchar skips a character that is already on screen.
  Anything that may overwrite those rows must invalidate (`lbl_inval`, `stat_inval`/`stat_inv_b`); `render_view` does it on a full clear, when the last band reached row < 20, and every 32 frames.
  `draw_reticle` saves/restores `hl_ymin/hl_ymax`, so the reticle does not widen the band to clear; marks are at rows 10/11 (`rt_mark`), the top clear is 12 rows, the vertical line starts at row 20.
  The hydrophone keeps rows 12..19 (bubbles stop at 22) and draws bars/ticks with `vfill` (video.asm). `draw_land` caches per-feature bearing/size (`dl_cache`, refreshed every 8 frames or on zoom change).
  `render_ship` uses `tbl_rcp` (8192/h) and an unrolled scale table. Far ships (>4 km) refresh SH_DIST/SH_BRG every other second.
  Measured loops per 500 frames (test/perf.src, peek `loop_cnt`): periscope 236, bridge 166, hydrophone 179 (before: 117, 85, 77).
- Profiling: the runner's `bt` command prints PC, page-2 segment and 12 stack words. test/prof*.src take 3000 samples; `python3 tools/prof3.py <out> [func…]` shows inclusive time and callers.

- **Guided tours (training only)**: src/tour.asm (page 0/1: `tour_check` from mtick `tut_go` while tut_step < tut_end, `tour_go`, `tour_one`; vars `tr_seen` one bit per tour, `tr_last`/`tr_wait`: the candidate view must stay ~40 game-loop ticks ≈ 2 s). Tours: 0+1 panel (two parts; 0 chains into 1, bit1 is set with it), 2 bridge, 3 binoculars, 4 full chart, 5 outside view, 6 periscope, 7 hydrophone. The engine src/tourc.asm is assembled at ORG `tx_block` and saved as DAT entry `tourc` (D_TOURC); texts per tour and language come from tools/tours.py (exec'd by gen.py) as DAT entries tourN_en/tourN_hu (D_TOUR0_EN+1+2·id−lang), loaded into seg_y over tx_block; afterwards `tx_load` restores the code3 texts, `scr_close` restores the screen (≈1 s on the emulator; test scripts wait 250 after a tour). Format (tours.py): header fseg, tseg (0 = both view buffers), text box x_byte/y/w/h, title colour, line colour, first number; footer string; units [frame rect x_byte,w,y,h, title, lines…, 0], 0xFF. Text over the view uses a uniform dark palette (`tc_dark`). Frames are XOR, blink every 16 frames. Max line 38 chars (23 on the chart); no '→' glyph (use ►). `mission.asm` tutorial init clears `tr_seen`; **test scripts in tutorial mode poke `tr_seen 255` ~70 frames after the mission-start SPACE** (before the first tour). Tests: tour0/1/3_hu/en.src.
- Patrol-area edge: `clamp_map` (sim.asm) sets `edge_f`; the sub then turns about (sub_head+1 xor 0x80) and posts `m_edge`. Area 32×32 km, stop at 300 / 32400 m. Test: edge_hu/en.src.
- Hydrophone bubbles share the `bubbles` table with the outside view; draw_hydro now restarts a bubble whose y is outside 22..120 (before, y up to ~180 was drawn into the LPT and turned panel line 24–31 colour 0 green).
- Binoculars land (land.asm draw_land): width stays in X1 units, the half-width per row is zoomed with `.zm`, so bino shows the X1 picture magnified 4× in both directions.

- **Patrol log overlay**: src/log.asm (log view, hall of fame, name entry, log/HOF files) is assembled at ORG tx_block and saved as DAT entry `logc`; code3 calls it through the stubs in src/logst.asm (`log_load`, `log_mission`, `log_new`, `hof_update`, `log_view`, `hof_show` → lo_*), which load it, call it (registers kept) and `tx_load` the code3 texts back. Freed ~1.5 KB of code3.
- **DAT directory**: dat_load reads 5 + 5×entries bytes into `dat_buf`; DAT_BUFSZ is 640 (≤ 127 entries), tools/mkdat.py asserts it. (At 107 entries the old 512 overflowed into key_bind and garbled the key names.)
- `yc_` trampolines (game.asm) share `yc_hl` (HL = target, HL not kept).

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
- The script commands are `wait N` (frames), `bt` (PC + stack sample), `wav f.wav` / `clearaudio` (record the sound output), `type text|` (the `|` means ENTER), `down XX`/`up XX` (key code in hex), `shot f.ppm`, `peek A N`, `poke A v…`, `pages`, `regs` and `dump`.
  The `.src` files also allow `pokes sym+off v…`, `w16 sym value` and `peeks sym N` (N is hex); mk.py translates them.
- Boot sequence: `wait 700`, then `type              load "file:thedeep.com"|` (with the leading spaces), then `wait 400`.
  Key down and up need about `wait 14` between them.
- Key codes: 46 SPACE, 39 DOWN, 3B UP, 3E ENTER, 1F ESC, 17 TAB, 00 N, 4C P, 02 B, 08 H, 0C F. Letters: see `ne_keys` in log.asm.
  On the title screen SPACE leads to the mode menu, and career is 3× DOWN. A new career opens the name page: the scripts press ENTER (`down 3E`) there.
  The main menu has 10 items (LANGUAGE is item 5, REDEFINE KEYS item 7, SKY GRAPHICS item 8; menus with 6+ items start at text row 2): EN scripts press DOWN 5× and UP 5× around the language toggle.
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
- Info pages D/L/H/K: help.asm `page_keys` (code2, called from the game loop) sets `scr_xk` (screen.asm: kpress offset + bit, `KX_D/L/H/K` in main.asm, FF = none) so `scr_wait` also closes the page on the key that opened it; reset to FF afterwards. These pages (and F1/F2, pause) freeze the game; the views (bridge, bino, periscope, hydrophone, outside, TAB chart) stay live. Test: test/pgkey_hu.src.
- Prompts: train.asm `tut_tick` alternates task/hint every 128 frames (tut_t mask 7 / bit 8) so the message line is never empty for long. Steps check state only (wander off and come back = continue; test/wander_hu.src).
- Panel: TANKS tube has a red neutral-trim mark at ballast 128 (ps_ball); the HELM box centre shows CH_UP/CH_DOWN while the dive planes are held (ps_lamps). Depth physics (sim.asm): target vz = (ballast-128)*2 + planes*|spd|/8, planes only while held. Tests: hold_hu/en (docs v23_*_tank), planes_hu.
- Sky at X4 (land.asm sky_obj): the height above the horizon is scaled 4x like the width; objects whose base would be within 11 rows of the band top (row 20) are left out, so only low (far) clouds and a low sun stay in the binocular/X4 view. gen.py _clouds places far clouds lower (yb up to 53, far**0.7). Test: test/cldz.src.
- Space (2026-12-15 15:30): page 0/1 code ends ~0x42F4 (ALIGN 256 at 0x4300: going past it costs 256 bytes and overflows prog_end!), code2_end ~0xBF2D, code3_end ~0xBFD0 (tx strings count: TX_LEN = per-string max of HU/EN, shorten the longer language to save).
- Briefing/H in training: see KIKÉPZÉS above (les_goal one line, y_lg0..4). Menus: menu_draw rows (title 0, blank 1, items from row 2).
- Manual PDFs: docs.sh runs tools/toc.py (two Chrome passes: chapter ids + clickable TOC with page numbers from the PDF's named destinations, then page numbers stamped at the foot with reportlab, chapter bookmarks). Needs pypdf + reportlab. Temp file docs/.toc_*.html (git-ignored).
- Ally sub sprite (gen.py ship_img 'allysub') is drawn after our own boat in the outside view (long low hull, small tower, one periscope, gun forward); docs/img/ingame/allysub.png = test/igs.src shot ig_allysub crop (84,152)-(684,270).
