; =====================================================================
;  variables (inside the loaded image, zero-initialised)
; =====================================================================
        ds 256
stack_top:
        ds 128
isr_stack_top:

isr_sp:     dw 0
start_err:  db 0
cur_shape:  db 0
vc_sp:      dw 0
cur_p3:     db 0
frame_cnt:  db 0
swap_req:   db 0
back_buf:   db 0
pal_req:    db 0
border_col: db 0
pal_buf:    ds NB_VIEW*4
pv_c1:      db 0
pv_c2:      db 0
pv_c3:      db 0
rnd_state:  dw 0x5A3C

kbd:        ds 10,0xFF
kbd_prev:   ds 10,0xFF
kpress:     ds 10
klatch:     ds 10
klatch_age: db 0

hl_col:     db 0
hl_y:       db 0
hl_ymin:    db 0
hl_ymax:    db 0
fb_col:     db 0
fb_a:       dw 0

txt_ptr:    dw 0
txt_fg:     db 1
txt_bg:     db 0
txt_bgp:    db 0
num_buf:    ds 8           ; (deg_str: 7 characters and the 0)
big_x:      db 0
big_y:      db 0
big_bits:   db 0

at_sx:      db 0
at_sy:      db 0
mv_h:       db 0
mv_d:       dw 0

voices:     ds V_SIZE*3
engine_vol: db 0
engine_frq: dw 0

; ---- game state (saved) -----------------------------------------------
save_magic: db "TDPE"
; ---- mode / career (kept across new_game) ----
game_mode:  db 1            ; GM_*
mis_no:     db 0            ; career mission 0..29
mis_rec:    ds 16           ; current mission record
car_rank:   db 0
car_medals: db 0
car_tons:   dw 0            ; hundreds of GRT
car_ships:  dw 0
; career log (file THEDEEP.LOG; in the game save too since 2026-12-18, so a
; loaded career save brings its captain and log back; in the head of the
; save file, so the slot page shows the captain)
car_cap:    ds 10           ; commander's name
car_id:     dw 0            ; career id (random)
car_log:    ds NMIS*4        ; per mission: tons (x100 GRT), ships, tries
GS_START:
game_over:  db 0
tick_acc:   db 0
last_frame: db 0
time_scale: db 0            ; 0..5 -> x1,x4,x8,x16,x32,x64
paused:     db 0

; clock
clk_sec:    db 0
clk_min:    db 0
clk_hour:   db 0
clk_day:    db 0
pal_idx:    db 0xFF         ; current half hour palette shown
view_mode:  db 0xFF         ; 0 periscope, 1 hydrophone (last rendered)
uw_level:   db 0xFF
flash_t:    db 0
flash_col:  db 0
dirty:      ds 2            ; rows used per buffer
need_pal:   db 1

; submarine (same x/y layout as ships: +2..+4 x, +5..+7 y)
sub_obj:    ds 8
sub_x       equ sub_obj+3   ; metres (16 bit)
sub_y       equ sub_obj+6
sub_head:   dw 0            ; 16-bit heading
sub_spd:    dw 0            ; kn 8.8 signed
sub_depth:  dw 0            ; keel depth, m 8.8 (SURF_D on the surface)
SURF_D      equ 4             ; keel depth when surfaced
sub_vz:     dw 0            ; m/s 8.8 signed
ballast:    db 0            ; 0..255, 128 neutral
planes:     db 0            ; signed -2..2 (+ = dive)
rudder:     db 0            ; signed -2..2 (+ = starboard)
rud_hold:   db -1           ; frames an arrow is held (fine helm, sim.asm), -1 none
telegraph:  db 0            ; 0..4
engine:     db 0            ; 0 electric, 1 diesel
compressor: db 0
battery:    dw 0
fuel:       dw 0
oxygen:     dw 0
air:        db 0
damage:     db 0            ; overall 0..100 = sum(100-sec_cond)/3
sec_cond:   ds 6            ; condition % per section: bow, tower, battery, engine, stern, hull
tubes:      ds 4            ; 255 ready, 1..n loading, 0 empty
reserve:    db 0
tdepth:     db 0            ; torpedo depth: 0 shallow (2 m), 1 deep (5 m)
sea_state:  db 0            ; 0 calm .. 3 gale
fog:        db 0            ; 1 = fog (visibility ~2 km), 2 = overcast, 3 = rain
peri_up:    db 0
peri_rel:   dw 0            ; periscope bearing relative to bow (16-bit)
zoom:       db 0            ; 0 = x1, 1 = x4
map_scale:  db 0            ; 0,1,2
view_brg:   dw 0            ; absolute view bearing
docked:     db 0
warn_flags: db 0
edge_f:     db 0
score_t:    dw 0            ; hundreds of BRT
score_n:    db 0
air_k:      db 0            ; planes shot down this patrol (air.asm, endp/log)
creak_t:    db 0
leak_t:     db 0
fired_t:    db 0            ; >0 after gunfire: the escorts within 5 km know our place

; convoy
conv_head:  db 0
conv_spd:   dw 0
conv_zig:   dw 0
conv_num:   db 0
conv_wait:  dw 0
conv_alert: db 0
conv_seen:  db 0

; panel
panel_phase: db 0
msg_timer:  dw 0

MAX_SHIPS   equ 16
CONV_SLOTS  equ 10              ; convoy ships use slots 0..9, friendly units 10..15
ALLY_SLOT   equ 10
SH_SIZE     equ 34
ships:      ds MAX_SHIPS*SH_SIZE

MAX_TORP    equ 4
TP_SIZE     equ 12
torps:      ds MAX_TORP*TP_SIZE

MAX_DC      equ 8
DC_SIZE     equ 8
dcs:        ds MAX_DC*DC_SIZE

; render lists
vis_n:      db 0
vis_list:   ds MAX_SHIPS
echo_dm:    ds 16           ; the way run (1/8 m) before every 16th sample of echo_buf
                            ; (mtick.asm, echo.asm; an unused 16 bytes until BUILD 333: the
                            ; save keeps its size)
conv_obj:   ds 8
tod_idx:    db 12
cs_dir:     db 0
cs_base:    db 0
cs_nm:      db 0
cs_ne:      db 0
ro_h:       db 0
ro_al:      dw 0
ro_ac:      dw 0
dt_d:       dw 0
st_t:       dw 0
dc_hd:      dw 0
dc_msg_t:   db 0
tube_ptr:   dw 0
cur_vis:    dw 11000
shake:      db 0
; mission progress
mis_state:  db 0            ; 0 running, 1 objective done (return)
mis_result: db 0            ; 1 success, 2 out of time, 3 lost
mis_elapsed: dw 0           ; game minutes
mis_rcn:    db 0
prev_min:   db 0
kills:      ds 10           ; by ship type (own kills)
team_t:     dw 0            ; tonnage sunk by friendly units (hundreds)
rep_on:     db 0            ; convoy position reported to Malta
rep_x:      dw 0
rep_y:      dw 0
atk_sig:    db 0            ; attack signal given
radio_q:    db 0            ; queued radio message (received at periscope depth)
radio_ix:   dw ships
echo_od:    dw 0            ; the way run while the echo sounder records (1/8 m); in place of an unused word
stat_i:     db 0
cs_ft:      db 0            ; forced tankers left while spawning
tut_step:   db 0
tut_t:      db 0
tut_flag:   db 0
tut_val:    db 0
tut_end:    db 0            ; the lesson ends when tut_step reaches it
tut_buf:    ds 48
; bonus tasks (2026-12-21) reuse saved tutorial bytes (career never uses them):
; bn_st 0 = no bonus, low nibble = bonus 1..10 (brfl.asm), bit 6 announced, bit 7 done;
; bn_t0 = mis_elapsed and bn_k = the counter of the task when it was announced
bn_st       equ tut_val
bn_t0       equ tut_step        ; word: tut_step, tut_t
bn_k        equ tut_end
; lessons 11..18 (lescom.asm): saved bytes that a lesson does not use otherwise
tut_ov      equ mis_rcn         ; 0, or the DAT entry of the lesson - D_TUTC
tut_tx      equ rn_seed         ; where its texts are
gd_mt:      dw 0            ; Lewis gun on the bridge: frames left (gun.asm / gund.asm)
; seabed and echo sounder (land.asm floor_tick, mtick.asm echo_tick, keys.asm echo_show)
floor_d:    db 250          ; seabed under the boat (m)
fl_cell:    dw 0xFFFF       ; cell of the last floor_d (cx, cy)
fl_r:       db 0
fl_rp:      db 0            ; ring of the last result (FLOOR_R+1 = open sea)
fl_dx:      db 0
fl_dy:      db 0
echo_on:    db 0            ; sounder pinging: escorts hear it
echo_t:     db 0            ; clk_sec of the last sample
echo_cnt:   db 0            ; samples since the last keel message
echo_pos:   db 0            ; next slot in echo_buf
echo_n:     db 0            ; samples recorded (up to ECHO_N)
ECHO_N      equ 128
echo_buf:   ds 2*ECHO_N     ; seabed, own depth (m)
ext_view:   db 0
bino:       db 0            ; MUST follow ext_view (gun.asm gs_keys: inc hl)
gun_ammo:   db 0
mg_rnd:     dw 0            ; Lewis rounds left: ten 47-round pans (subq.asm mq)
MG_RNDS     equ 470
mg_ay:      db 30           ; Lewis sight: row of the ring's centre (gun.asm)
mg_fl:      db 0            ; Lewis muzzle flash / tracer frames
alarm_t:    db 0
salvo_n:    db 0            ; torpedoes per salvo - 1 (key 4, subd.asm)
oil_used:   db 0            ; oil / debris decoys used (key 5), refilled in the dock
oil_t:      db 0            ; seconds until the oil reaches the surface
ne_cancel:  db 0            ; name entry left with ESC (log.asm, menu.asm)
rp_on:      db 0            ; repair party at work (key 6)
rp_acc:     db 0            ; seconds toward the next 1 %
rp_p:       db 0            ; 1: paused (enemy close)
rc_b:       db 0            ; last convoy radio report: bearing (byte angle)
rc_t:       dw 0            ; and its time (minute, hour | 0x80; 0 = none)
GS_END:
; radio log (convrep.asm), saved since 2026-12-23 ("a h lapon lévő üzenetek
; a ... visszatöltésekor is jöjjenek vissza"); last in the save, so an older
; save without it still loads (load_game: end of file there = empty log)
RL_MAX  equ 16
RL_TXT  equ 33                  ; "hh:mm " + 33 = 39 columns on the H page
RL_SZ   equ 2+RL_TXT+1          ; minute, hour, text, 0
rl_n:       db 0                ; entries
rl_buf:     ds RL_MAX*RL_SZ
; route and events of the patrol (trail.asm, replay.asm; BUILD 295) and the
; code of a random mission; also missing from older saves
RT_MAX  equ 92                  ; points (even; 112 until BUILD 296)
; our last torpedoes (torpedo analysis: subc.asm th_near3, subd.asm th_fire3)
TH_MAX  equ 8
TH_SZ   equ 5                   ; TH_PASS nearest point (2 m, 0xFF: over 510 m),
                                ; type | TO_* << 4, run (20 m), course against
                                ; hers, bearing from her bow
TO_RUN  equ 0                   ; still running
TO_HIT  equ 1
TO_DUD  equ 2
TO_MISS equ 3
TO_SHORE equ 5
TO_UNDER equ 6                  ; set deep, under an escort
TO_SUNK equ 7
TO_ERR  equ 8                   ; erratic runner
RT_EV   equ 24                  ; events
rt_n:       db 0                ; points  (rt_n .. rt_b: zeroed by rt_init)
rt_en:      db 0                ; events
rt_f:       db 0                ; bit 0 main task noted, bit 1 the convoy left
rt_b:       db 0                ; counters at the last look at the bonus task
rt_iv:      db 1                ; minutes between points
rt_c:       db 1                ; minutes to the next one
rn_code:    ds 5                ; "XXXX",0; 0 = none
            db 0xFF             ; MUST be at rt_ev-4 (rt_add: no event before)
rn_seed:    dw 0
wx_t:       db 0                ; minutes to the next look at the weather (wxch.asm; 0 = 256)
rt_ev:      ds 4*RT_EV          ; point index, TE_*, x, y (256 m)
rt_p:       ds 2*RT_MAX         ; x, y (256 m)
th_rec:     ds TH_MAX*TH_SZ     ; (in place of 20 points: the save's layout stays)
th_h:       db 0                ; hits of the mission (0 at its first torpedo)
th_n:       db 0                ; torpedoes fired; saves before BUILD 297 end
                                ; before it (0 = none, rt_init)
; mission extension (mex.asm, BUILD 298); saves of BUILD 297 end before it
tg_h:       ds 4                ; coast targets: hits, bit 6 the train was hit,
                                ; bit 7 destroyed
tg_al:      db 0                ; minutes the coast battery stays alarmed
tg_ms:      db 0                ; bits 0-3: target reported, 7: battery reported
td_r:       ds 7                ; director at the last shot: 1, then angle, range,
                                ; speed set, angle (byte), range, speed in truth
tg_cnt:     db 0                ; coast targets destroyed (a train counts too)
; BUILD 311: moon.asm, evt.asm
moon0:      db 0                ; age of the moon at the start + 1, 0 = not known
ul_m:       db 0                ; mark of a reported convoy: time (minute, hour | 0x80;
ul_h:       db 0                ; 0 = no mark), place (256 m)
ul_x:       db 0
ul_y:       db 0
SAVE_END:
; real.asm (BUILD 323), zeroed by new_game_state, not saved
rl_v:
trim_t:     db 0                ; seconds the bow is light after a shot
trim_m:     db 0                ; said so
oil_on:     db 0                ; the boat leaks oil
dc_q:       db 0                ; seconds the water is still in turmoil after a charge
dr_n:       db 0                ; minutes of good sights, 3 = the position is known
dr_c:       db 0                ; where the current sets, byte angle
dr_x:       dw 0                ; reckoned minus true position (m)
dr_y:       dw 0
rn_txt:     db 0                ; the texts of ev_tx (conspawn.asm) are written for this mission
RL_V        equ $-rl_v
td_f:       db 0                ; director field: 0 off, 1 type .. 4 speed, 5 ready
bt_on:      db 0                ; on the bottom: 1 silent, 2 noisy, stuck
tg_sh:      db 0                ; our shell at a coast target: 1 miss, 2 hit
tg_fl:      db 0                ; frames of its burst / of the battery's flash
tg_mf:      db 0
MX_Z        equ $-th_n          ; zeroed by rt_init
td_ty:      db 0
td_an:      db 0
td_rg:      db 0
td_sp:      db 0
td_ln:      db 0                ; th_n at the last look
tg_n:       db 0xFF             ; nearest coast target within 7 km, 0xFF none
tg_d:       dw 0                ; its distance
cr_rl:      db 180              ; crew: reload time (s); cr_rp MUST follow
cr_rp:      db 120              ; repair at sea, s a per cent
cr_hy:      dw 7000             ; hydrophone range (m)
cr_lv:      db 0
cr_ol:      db 0
; x, y (256 m): three viaducts of the Sicilian coast railway, Lampedusa
TG_N        equ 4
cg_tab:     db 59,13,0, 38,27,0, 18,35,0, 229,217,0 ; (0: view2.asm, no lighthouse)
; mex.asm tables (here for room): ship types of the director; the fuel depot
td_vt:  db 8,8,9,9,10           ; usual speeds
td_sz:  db 16,18,13,9,7         ; TY_SIZE of the types
tg_sd:
        db -26,-11,0x86,  -7,8,0x88,  -26,-11,0x02,  -7,8,0x02,  17,19,0xC9
        db 48,80,0x08,  53,57,0x2A,  57,62,0x1A,  65,69,0x2A,  69,74,0x1A,  0x7F  ; (its battery)
tg_u:   dw 0
tg_x0:  db 0
tg_x1:  db 0
tg_st:  db 0
dc_al:  db 0                    ; ships.asm: where along our hull the charge went off
fk_eng: db 0                    ; (here and not in code2: alin.asm clears them, code3 is
fk_out: db 0                    ; mapped then)
hv_last:    db 0            ; land.asm wx_heave: the last kick (not saved)
; not saved, kept by new_game_state
ech_z:      db 0            ; zoom step of the L page (echo.asm)
mm_pr:      db 0            ; PROGRESS menu: 1 + the line whose page is open (setm.asm; code3 is
                            ; loaded anew after a page)
tut_air:    db 0            ; 1: the weapons lesson wants the plane
tut_les:    db 0            ; KIKÉPZÉS lesson 0..5
tr_back:    db 0            ; 1: the title screen goes back to the KIKÉPZÉS menu
ext_ys:     db 0            ; outside view surface row (view2.asm, train.asm); NOT in the
                            ; save area: the save size must stay as BUILD 242 (TDPE)

; ship renderer work
rs_xc:      dw 0
rs_h:       db 0
rs_l:       dw 0
rs_left:    dw 0
rs_wl:      db 0
rs_off:     db 0
rs_mir:     db 0
sh_tb:      dw 0            ; our shell: the target's bearing (shell.asm)
sh_d:       dw 0            ; its range (m)
sh_spl:     db 0            ; splash frames left
rs_dy:      db 0
rs_spr:     dw 0
rs_type:    db 0
            ds 2            ; an interrupt during the push loop writes here (view.asm)
lbl_sh:     ds 80,0xFF
cld_bb:     db 3            ; pen of a white cloud's body and of a water column: 2 (grey) while
                            ; something burns (fire.asm fire_pal)
            ds 2            ; an interrupt while view.asm pushes scl_tab writes here
scl_tab:    ds 130              ; must not cross a page boundary at +128 (fast.asm)
scl_key:    dw 0xFFFF       ; what scl_tab holds: 2 * length, shift (view.asm)
rad_pf      equ scl_tab     ; radar land profile (view2 rad_prof), RAD_NP bytes
rad_obj     equ scl_tab+RAD_NP
rad_air     equ scl_tab+RAD_NP+8 ; copy of air_st, air_seen, air_brg, air_alt, air_dist
RAD_NP      equ 64
RAD_STEP    equ 250

; hall of fame (not in the game save; file THEDEEP.HOF)
hof         equ echo_buf        ; only outside a mission (echo_buf: during one)
log_name:   db 11,"THEDEEP.LOG"
hof_name:   db 11,"THEDEEP.HOF"
ctrl_mode:  db 1
music_on:   db 1
mus_game:   db 1            ; SETTINGS: music during the mission (F3 toggles it)
sky_on:     db 1            ; menu SKY GRAPHICS: clouds, sun, moon, stars
cin_on:     db 1            ; SETTINGS: animated history scenes (cine.asm)
; what makes it harder: sw_* = the player's SETTINGS; tx_load copies them to the
; ones the game looks at, and a lesson of 11..18 puts its own there (lescom.asm)
sw_aim:     db 1            ; aiming aid (aim.asm) - not in reality
sw_map:     db 1            ; chart contacts + who detected us
sw_oil:     db 0            ; oil trail of a damaged boat, 0 / 8 (BUILD 323: off, on
sw_dr:      db 0            ; on the hard level), dead reckoning, 0 / 16
sw_bow:     db 0            ; the bow rises after a shot, 0 / 32 (off on the easy level only)
sw_tf:      db 4            ; torpedo faults, 4 = on, 0 = off (in THEDEEP.KEY too)
SW_N        equ $-sw_aim
aid_aim:    db 1
aid_map:    db 1
oil_sw:     db 0
dr_sw:      db 0
bow_sw:     db 0
tf_on:      db 4
mx_on:      db 0            ; the mission extension is in tx_block (tx_load), not the texts
                            ; of the lessons 1..10
cin_last:   db 0xFF         ; mis_no whose scene was shown last (0xFF = none, new career)
rad_plot:   ds MAX_SHIPS    ; radar fix per ship slot: game minute + 1 (0 = none)
difficulty: db 1                ; 0 easy, 1 normal, 2 hard
str_block:  ds STR_LEN
dat_buf:    ds DAT_BUFSZ
CD_REC      equ dat_buf     ; coast.asm: 0xA5, then up to 80 mounds x 6 bytes (a DAT read overwrites it)

; redefinable keys (menu: KEYS).  key_bind must follow key_def at KB_OFS.
N_ACT       equ 34
KB_OFS      equ N_ACT+2
key_def:    db K_Q, K_A, K_LEFT, K_RIGHT, K_UP, K_DOWN, K_W, K_S, K_E, K_C
            db K_SPACE, K_F, K_G, K_J, K_P, K_Z, K_X, K_R, K_N, K_B
            db K_V, K_TAB, K_M, K_T, K_H, K_K, K_D, K_1, K_2, K_3
            db K_L, K_Y, K_U, K_SEMI
key_magic:  dw 0
key_bind:   ds N_ACT
            ASSERT key_bind == key_def+KB_OFS
key_fname:  db 11,"THEDEEP.KEY"
kmap_on:    db 0
kphys:      ds 10
kmap_n:     db 0
kmap_list:  ds 2*N_ACT

; periscope label row cache, one per view buffer (view.asm draw_reticle)
lbl_on:     db 0
rad_tx:     db 0            ; radar transmitting (SPACE in the radar view)
lbl_tr:     db 0            ; 1 = label row cleared this frame (see-through labels)
lbl_col:    db 0
lbl_ptr:    dw lbl_sh
RAIN_N      equ 12
RAIN_SZ     equ 1+3*RAIN_N
rain_buf:   ds 2*RAIN_SZ    ; land.asm rain_erase/rain_draw, per view buffer
; weather tables used by land.asm (here to save page-2 space)
wx_tab:     dw w_0, w_1, w_2, w_3
wx_ftab:    dw w_fog, w_ovc, w_rain
cld_cnt:    db 0,4,8,12, 4,8,12,16, 10,13,16,16, 16,16,16,16
hp_ph:      db 0            ; H page: mission phase, hunted, special point (help.asm -> helpo.asm)
hp_hu:      db 0
hp_sp:      db 0
gr_hint:    db 0            ; game minutes the H page still gives the aground hint
gs_on:      db 0            ; gun sight view on (gun.asm gs_keys)
gs_res:     db 0            ; last round: 0 range right, 1 short, 2 over
gs_sb:      db HORIZON+2    ; foot row of the splash column (shell.asm)
gs_rng:     dw 2000         ; range set on the gun sight (m)
gd_fl:      db 0            ; muzzle flash frames left (gund.asm, gun.asm gs_draw)
tp_fired:   db 0            ; s since a torpedo left the tube, 60 .. 0 (lesson 4)
gs_lk:      db 0            ; after leaving the sight: SPACE fires no torpedo
