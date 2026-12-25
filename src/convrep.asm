; =====================================================================
;  repeated convoy radio report (called from ships.asm convoy_tick; page 0/1
;  after the tables: the code before them is full)
; =====================================================================
; a new convoy report 30 game minutes after the last one, until a convoy
; ship is within 9 km (chart, hydrophone; Balázs 2026-12-19: he sailed past
; the convoy of mission 2 with only the first report); not in KIKÉPZÉS
conv_rep:
        ld hl,(rc_t)            ; L = minute, H = hour, bit 7: reported
        bit 7,h
        ret z
        ld a,(game_mode)
        or a
        ret z
        ld a,(clk_min)
        sub l
        jr nc,.p
        add a,60
.p:     cp 30
        ret nz
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        cp 35                   ; < 8960 m: found
        ret c
.n:     add ix,de
        djnz .l
        jp msg_convoy

; TAB chart: our torpedoes as white, the enemy's as red 5 x 5 discs (Balázs 2026-12-19; not real,
; so only with SETTINGS CHART CONTACTS on), then the plane (weapons.asm).
; Called from view2.asm (code2 is full).
map_tp:
        ld a,(aid_map)
        or a
        jp z,map_air
        ld ix,torps
        ld b,MAX_TORP
.l:     push bc
        ld a,(ix+0)
        or a
        jr z,.n
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        ld a,(ix+11)            ; bit 7: an enemy torpedo -> red (3),
        rlca                    ; ours white (2) (Balázs 2026-12-20)
        ld a,2
        adc a,0
        push ix
        call mt_hl
        pop ix
.n:     pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .l
        jp map_air
; a filled 5 x 5 disc (his wish: not a square like a merchant's mark) at
; x = BC (HL), y = DE, colour A
mt_pt:  ld h,b
        ld l,c
mt_hl:  push af
        call map_xy
        jr c,.p
        ld (mk_x),de
        ld a,b
        ld (mk_y),a
        sub 2
        jr nc,.y
        xor a
.y:     ld c,5
        call ml_mark
        pop af
        push af
        ld bc,0x0201
        call mk_box
        pop af                  ; (fill_box loses A)
        ld bc,0x0102
        jp mk_box
.p:     pop af
        ret

; end of scr_close (A = 0): a page or the TAB chart wiped the message row,
; so the next post of the same message must print it again in full; the
; repeated convoy report showed only " 028°" (Balázs 2026-12-19).
; pm_col 0 never matches a colour (1..3): post_msg takes its .new path.
scr_cl2:
        ld (pm_col),a
        jp status_bar


; cabin chart, after the sub's mark (panel.asm draw_map): the heading, 3
; black dots 3 px apart, over the VIEW direction, 4 red dots (bridge,
; periscope, binoculars, gun sights: view_brg), with TÉRKÉPJELÖLÉSEK on
; (Balázs 2026-12-22 "merre nézek a hídon").  Looking ahead only the red
; tip 12 px out shows.
map_needles:
        ld hl,(sub_x)
        ld de,(sub_y)
        ld a,C_BLACK
        ld c,3
        call map_plot
        ld a,(aid_map)
        or a
        jr z,.h
        ld a,(view_brg+1)
        ld bc,4*256+C_RED
        call map_ray
.h:     ld a,(sub_head+1)
        ld bc,3*256+C_BLACK
; A = angle, C = colour, B = dots (3 px apart, from the sub's mark)
map_ray:
        ld (mr_a1+1),a
        ld (mr_a2+1),a
        ld a,c
        ld (mr_c+1),a
        jp mr_loop              ; panel.asm

; moved here from code3 mission.asm 2026-12-22 (code3 room); still called
; through yc_hl from mtick, so code3 (dm_go) is mapped
; bonus task (2026-12-21): from mtick once a game minute; the first minute
; after the objective of a bonus mission it is announced (helpo.asm bn_ann)
; Reconnaissance (Balázs 2026-12-22): until the report is sent (objective
; not done yet) an attack that alarms the convoy (torpedo hit, ship sunk,
; conv_alert) fails the mission; the first shadowing minute posts the rule
bn_tick:        call gt_tick
                call rt_tick            ; trail.asm: route, two radio messages
                ld a,(mis_state)
                or a
                jr z,.rc
                ld a,(mis_rec+MR_TYPE)  ; reconnaissance done: one minute after
                cp MT_RECON             ; "FELADAT KÉSZ" (which hides m_recon of
                jr nz,.bn               ; mtick) say that attacking is allowed
                ld hl,mis_rcn
                ld a,(hl)
                cp 15
                ret nz
                inc (hl)
                ld de,m_recon
                ld a,3
                jp post_msg
.bn:            ld a,(bn_st)
                dec a
                cp 10
                ret nc          ; no bonus, or announced already
                push hl
                ld hl,bh.ann
                jp dm_go
.rc:            ld a,(mis_rec+MR_TYPE)
                cp MT_RECON
                ret nz
                ld a,(conv_alert)
                or a
                ld de,m_rcnatk
                jr nz,.rf
                ld a,(mis_rcn)
                dec a
                ret nz
                ld de,m_rcn1
                ld a,3
                jp post_msg
.rf:            ld a,2
                ld (mis_result),a
                jp post_msg

; IX = ship: NZ if it is a target of the mission (what you must sink or find)
is_target:
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.no
        ld a,TF_ALLY
        call ty_flag
        jr nz,.no
        call tgt_type           ; convrep.asm: the mission's, then the bonus task's
        cp MT_TANK
        jr z,.tk
        cp MT_DEST
        jr z,.dd
        cp MT_SUB
        jr z,.sb
        cp MT_RUN
        jr z,.no
        cp TG_ANY
        jr z,.yes
        cp MT_LAND
        jr nc,.no               ; run, landing, rescue: no targets
        ; tonnage, reconnaissance, fleet: the merchants of the convoy
        ld a,(ix+SH_TYPE)       ; (not an Italian submarine)
        cp T_ESUB               ; or a schooner
        jr nc,.no
        ld a,TF_ESCORT
        call ty_flag
        jr nz,.no
.yes:   or 1
        ret
.sb:    ld a,(ix+SH_TYPE)
        cp T_ESUB
        jr z,.yes
        jr .no
.tk:    ld a,(ix+SH_TYPE)
        cp T_TANKER
        jr z,.yes
.no:    xor a
        ret
.dd:    ld a,TF_ESCORT
        jp ty_flag

; A = the mission type whose ships are the targets now (is_target above;
; keeps BC, HL).  Objective done: those of the announced bonus task until
; it is fulfilled (Balázs 2026-12-23), else TG_NONE.
TG_ANY      equ 14              ; any enemy ship
TG_NONE     equ 15
tgt_type:
        ld a,(mis_state)
        or a
        ld a,(mis_rec+MR_TYPE)
        ret z
        ld a,(bn_st)
        sub 0x41                ; announced: 0x41..0x4A
        cp 10
        ld a,TG_NONE
        ret nc
        push hl
        push bc
        ld a,(bn_st)
        and 15
        ld c,a
        ld b,0
        ld hl,tg_tab-1
        add hl,bc
        ld b,(hl)
        ld a,b
        and 15
        ld c,a
        cp MT_DEST
        jr nz,.a
        ld a,(kills+T_DESTROYER) ; escorts of the whole mission
        ld hl,kills+T_TORPBOAT
        add a,(hl)
        jr .n
.a:     cp TG_ANY
        jr nz,.r
        ld a,(score_n)          ; ships since the announcement
        ld hl,bn_k
        sub (hl)
.n:     add a,a
        add a,a
        add a,a
        add a,a
        cp b                    ; fulfilled: no more targets
        jr c,.r
        ld c,TG_NONE
.r:     ld a,c
        pop bc
        pop hl
        ret
; bonus task 1..10 (bonus.asm ktab): type + 16 * (how many - 1)
tg_tab: db MT_DEST, MT_TONS, MT_SUB, MT_DEST, TG_NONE
        db TG_ANY+16, TG_NONE, MT_DEST+16, TG_NONE, MT_DEST

; DE = the HU text of an overlay text pair (gen.py OVS: label_hu, then its
; EN text): in English DE = the EN text.  Keeps AF, BC, HL (2026-12-22).
ov_lang:
        push af
        ld a,(lang)
        or a
        jr z,.r
        push bc
        push hl
        ex de,hl
        xor a
        ld b,a
        ld c,a
        cpir
        ex de,hl
        pop hl
        pop bc
.r:     pop af
        ret

stat_sh:    ds 40,0xFF          ; (moved from panel.asm for room before the tables)

; ---------------------------------------------------------------------
; Radio log (Balázs 2026-12-22: "a H panelen ... az összeset, legújabb
; legfelül, lapozás"): every message line that starts with "RÁDIÓ: "
; (stored without it) or "MÁLTA:" becomes an entry, newest first; the
; local "RÁDIÓ: NINCS MIRE FELELNI" does not.  pchar copies what is written
; on the message row (also the appended bearing, name ...) while rl_cap
; is set; post_msg starts an entry.  rl_n / rl_buf are at the end of the
; game save (vars.asm, Balázs 2026-12-23); wx_w clears the log.
; RL_MAX / RL_TXT / RL_SZ: vars.asm (before rl_buf: a forward size in ds
; shifted every later label between the passes)
rl_cap:     dw 0                ; text being captured (high byte 0 = none)
rl_off:     db 0                ; message columns skipped ("RÁDIÓ: ")
rl_pg:      db 0                ; H page: first entry shown
rl_frc:     db 0                ; rad_msg: log this message whole
scr_hook:   dw 0                ; scr_wait calls it (yc_hl) while set

; post_msg (.new): DE = message (kept), clobbers AF, BC, HL
rl_post:
        xor a
        ld (rl_cap+1),a
        ld hl,y_rn7
        sbc hl,de
        ret z
        ld a,(rl_frc)           ; aircraft alarm / air raid (rad_msg)
        or a
        ld c,0
        jr nz,.yes
        ld hl,s_radio
        ld b,7
        call .cmp
        ld c,7
        jr z,.yes
        ld hl,r_sortie
        ld b,6
        call .cmp
        ld c,0
        ret nz
.yes:   ld a,c
        ld (rl_off),a
        push de
        ld hl,rl_buf+(RL_MAX-1)*RL_SZ-1
        ld de,rl_buf+RL_MAX*RL_SZ-1
        ld bc,(RL_MAX-1)*RL_SZ
        lddr
        ld hl,(clk_min)         ; L = minute, H = hour
        ld (rl_buf),hl
        ld hl,rl_buf+2
        ld (rl_cap),hl
        ld b,RL_TXT+1
        xor a
.z:     ld (hl),a
        inc hl
        djnz .z
        ld hl,rl_n
        ld a,(hl)
        cp RL_MAX
        jr nc,.f
        inc (hl)
.f:     pop de
        ret
.cmp:   push de                 ; Z: B bytes of (DE) = (HL)
.c:     ld a,(de)
        cp (hl)
        jr nz,.x
        inc de
        inc hl
        djnz .c
.x:     pop de
        ret

; pchar: C = character at txt_ptr; keeps BC, DE, HL
rl_ch:  push hl
        push de
        ld hl,(txt_ptr)
        ld de,-(WIN+(NICK_MSG&0x3FFF)+ROWB)
        add hl,de
        ld a,h
        or a
        jr nz,.off
        ld a,l
        cp 80
        jr nc,.off
        srl a
        ld hl,rl_off
        sub (hl)
        jr c,.r
        cp RL_TXT
        jr nc,.r
        ld hl,(rl_cap)
        add a,l
        ld l,a
        jr nc,.s
        inc h
.s:     ld (hl),c
        jr .r
.off:   xor a                   ; written somewhere else: the message is complete
        ld (rl_cap+1),a
.r:     pop de
        pop hl
        ret

; rows 17-21 (19-21 under the bonus rows): "RÁDIÓ:" and the page number,
; then one entry a row ("hh:mm text"); also from rl_key (page 3 mapped here)
rl_show:
        MAPSEG SEG_PN
        ld a,(rl_n)
        or a
        ret z
        ld a,(bn_st)
        or a
        ld a,17
        jr z,.h
        ld a,19
.h:     ld (rl_hr),a
        ld b,a
        ld a,21                 ; rows hdr+1 .. 21 (22 stays free above the footer)
        sub b
        ld (rl_pp),a            ; entries a page
        ld de,s_radio
        ld c,1
        ld a,2
        call scr_text
        ld a,(rl_pp)
        ld e,a
        ld a,(rl_n)
        cp e
        jr z,.np
        jr c,.np
        ld a,(rl_hr)            ; "2/4 ▲▼" right on the header row
        ld b,a
        ld c,33
        call at_panel
        ld a,(rl_pg)
        call .div
        inc a
        call .dig
        ld a,'/'
        call pchar
        ld a,(rl_n)
        dec a
        call .div
        inc a
        call .dig
        ld a,' '
        call pchar
        ld a,CH_UP
        call pchar
        ld a,CH_DOWN
        call pchar
.np:    ld a,(rl_pg)
        ld (rl_i),a
        ld a,(rl_hr)
.row:   inc a
        cp 22
        ret nc
        ld (rl_r),a
        ld b,a
        ld c,0
        call at_panel
        ld a,1
        ld (txt_fg),a
        ld b,40                 ; blank the row (an earlier page)
.bl:    push bc
        ld a,' '
        call pchar
        pop bc
        djnz .bl
        ld a,(rl_i)
        ld hl,rl_n
        cp (hl)
        jr nc,.nx
        ld hl,rl_buf-RL_SZ      ; HL = entry A
        ld de,RL_SZ
        inc a
.ad:    add hl,de
        dec a
        jr nz,.ad
        push hl
        ld a,(rl_r)
        ld b,a
        ld c,0
        call at_panel
        ld a,2
        ld (txt_fg),a
        pop hl
        push hl
        inc hl
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum0
        ld a,':'
        call pchar
        pop hl
        push hl
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum0
        ld a,1
        ld (txt_fg),a
        ld a,' '
        call pchar
        pop de
        inc de
        inc de
        call pstr
        ld hl,rl_i
        inc (hl)
.nx:    ld a,(rl_r)
        jr .row
.div:   ld b,0                  ; A / entries a page
        ld hl,rl_pp
.dv:    sub (hl)
        jr c,.dq
        inc b
        jr .dv
.dq:    ld a,b
        ret
.dig:   add a,'0'
        jp pchar
; scr_wait hook while the H page is open: ▲▼ page the radio log
rl_key: ld a,(rl_n)
        or a
        ret z
        ld hl,rl_pg
        KEYHIT K_UP
        jr z,.d
        ld a,(rl_pp)
        ld e,a
        ld a,(hl)
        sub e
        ret c
        ld (hl),a
        jp rl_show
.d:     KEYHIT K_DOWN
        ret z
        ld a,(rl_pp)
        add a,(hl)
        ld de,rl_n
        ex de,hl
        cp (hl)
        ret nc
        ld (de),a
        jp rl_show
rl_hr:  db 0
rl_pp:  db 0
rl_i:   db 0
rl_r:   db 0

; sim.asm dock_check, the first second alongside: "docked" message, and the
; mission check runs on the next tick instead of the next game minute
; (Balázs 2026-12-22: "már egy ideje a dokkban állok, mire észreveszi")
dock_msg:
        ld a,0xFF
        ld (prev_min),a
        ld a,1
        jp post_msg

; copy a message (it may sit in a paged segment) to tut_buf and post it;
; the aircraft messages y_apl0..y_afk also go to the radio log (Balázs
; 2026-12-23: "nem látom a repülőre való figyelmeztetést a h panelen")
rad_msg:
        push af
        ld a,e
        sub y_apl0 & 0xFF
        ld a,d
        sbc a,y_apl0 >> 8
        jr c,.cp
        ld hl,y_afk
        or a
        sbc hl,de
        jr c,.cp
        ld a,1
        ld (rl_frc),a
.cp:    ld hl,tut_buf
        ex de,hl
.c:     ld a,(hl)
        ld (de),a
        inc hl
        inc de
        or a
        jr nz,.c
        pop af
        ld de,tut_buf
        call post_msg
        xor a
        ld (rl_frc),a
        ret

; ---- in-mission tunes (2026-12-23, Balázs: "Lehetne több zene is
; küldetések közben. Most egy van és az már marha unalmas"): NGT tunes in
; the DAT (tune0..), one at a time in tune_buf.  Every mission starts the
; next one (gt_next from mission.asm); with the DAT in RAM (more than 128 KB)
; the tune also changes after it has played twice (gt_tick, every game
; minute from bn_tick; a disk read would overwrite dat_buf = the coast data)
TUNE_SZ     equ 132
            ds 1                ; its low byte must differ from the other tunes (music.asm ASSERT)
tune_game   equ tune_buf
tune_buf:   ds TUNE_SZ

; HL -> decimal without leading spaces (D and H pages: two
; overlays since 2026-12-23, so it lives in page 0/1)
dpnum:  call utoa
        ld de,num_buf
        ld b,4
.s:     ld a,(de)
        cp ' '
        jr nz,.p
        inc de
        djnz .s
.p:     jp pstr

; render_ship: a ready picture of the ship (sprc.asm, more than 128 KB only)
; carry set = drawn; BC, HL are kept
sc_go:  ld a,0
sc_seg  equ $-1
        or a
        ret z
        push bc
        push hl
        call sc_p2
        call sc_main
        pop hl
        pop bc
        ret
; called from there: draw the usual way, then back to it
sc_draw:
        call rs_draw
        ld a,(sc_seg)
sc_p2:  ld (cur_p2),a
        out (0xB2),a
        ret

; Smooth movement (Balázs 2026-12-25): between two game seconds the bearings
; of ships and aircraft move on by the last change of a second * the part of
; the second gone by; only at X1.
; IX = ship -> HL = her bearing now (code2 mapped, the patrol view drawn)
sb_brg: ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld a,(title_mode)
        ld b,a
        ld a,(time_scale)
        or b
        ret nz
        ld a,SEG_PN
        ld hl,sb_get3           ; extp.asm
        jp zc_go
; HL = the new bearing of the plane (air.asm, once a game second)
pl_set: ld a,h
        ld (pa_brg),a
        ld de,(pl_b16)
        ld (pl_b16),hl
        call sb_dif
        ld (pl_db),hl
        ret
; -> HL = its bearing now
pl_brg: ld de,(pl_b16)
        ld hl,(pl_db)
        ld a,(time_scale)
        or a
        jr nz,sb_fr.a
; DE + HL * tick_acc / 24
sb_fr:  ld a,(tick_acc)
        ld b,a
        add a,a
        add a,a
        add a,b
        push de
        call smul               ; HL * A / 128
        pop de
        add hl,de
        ret
.a:     ex de,hl
        ret
; HL -= DE; more than 11 degrees: 0 (not the same thing seen again)
sb_dif: or a
        sbc hl,de
        ld a,h
        add a,8
        cp 16
        ret c
        ld hl,0
        ret
pl_b16: dw 0
pl_db:  dw 0
