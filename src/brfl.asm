;  briefing orders lines: DAT overlay over tx_block (brfc), called through
;  the stubs objective_line / ally_lines in src/logst.asm
; objective text on row 17
ob_entry:
        ld a,1
        ld (txt_fg),a
        ld b,9
        ld c,2
        call at_panel
        ld a,(mis_rec+MR_TYPE)
        ld de,o_fleet_hu
        call ov_lang
        cp MT_FLEET
        jr z,.tn
        or a
        jr nz,.n0
        ld de,o_tons_hu
        call ov_lang
.tn:    call pstr
        ld a,' '
        call pchar
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,1000
        call mul_hl_de
        ld b,5
        call pnum
        ld a,1
        ld (txt_fg),a
        ld de,o_brt
        jp pstr
.n0:    ld de,o_tank_hu
        call ov_lang
        cp MT_TANK
        jr z,.cnt
        ld de,o_dest_hu
        call ov_lang
        cp MT_DEST
        jr z,.cnt
        cp MT_SUB
        jr nz,.ns
        ld de,bo_sub
        call bo_str
        jr .cnt
.ns:    cp MT_MINE              ; special operation: the text after its orders
        jr nc,.sp
        ld hl,.ob
.l:     ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        cp (hl)
        inc hl
        jr nz,.l
        call ov_lang
        jp pstr
.sp:    ld hl,txt_buf
        ld bc,512
        ld a,0xFF
        cpir
        ex de,hl
        jp pstr
.ob:    dw o_recon_hu : db MT_RECON
        dw o_land_hu : db MT_LAND
        dw o_resc_hu : db MT_RESC
        dw o_run_hu : db MT_RUN
.cnt:   call pstr
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld b,1
        jp pnum

; DE = Hungarian text, the English one follows it -> DE for the language
bo_str: ld a,(lang)
        or a
        ret z
.s:     ld a,(de)
        inc de
        or a
        jr nz,.s
        ret
        INCLUDE "gen/brfltxt.inc"

; friendly forces and radio keys on the orders page
al_entry:
        ld a,(mis_rec+MR_FLAGS) ; an Italian submarine in the area (subd.asm)
        and F_ESUB|F_ESUB2
        jr z,.ne
        ld de,bo_esb
        call bo_str
        ld b,11
        ld c,2
        ld a,2
        call scr_text
.ne:    ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS|MF_FORCEK
        ret z
        ld de,o_ally_hu
        call ov_lang
        ld b,16
        ld c,1
        ld a,2
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS
        jr z,.nk
        rrca
        add a,'0'
        call pchar
        ld de,o_asubs_hu
        call ov_lang
        call pstr
        ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld a,'+'
        call pchar
.nk:    ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld de,o_fk
        call pstr
.r:     ld de,o_radio_hu
        call ov_lang
        ld b,18
        ld c,2
        ld a,1
        call scr_text
        ld de,o_radio2_hu
        call ov_lang
        ld b,19
        ld c,2
        ld a,1
        jp scr_text

; brief_officer: DAT overlay boc (src/brief.asm), stub in logst.asm
; lesson start (moved here from train.asm for code3 room): stub les_init
li_entry:
        ld a,(tut_les)
        add a,a
        ld e,a
        ld d,0
        ld hl,les_tab
        add hl,de
        ld a,(hl)
        ld (tut_step),a
        inc hl
        ld a,(hl)
        ld (tut_end),a
        ld a,(tut_les)          ; each lesson shows only its own new tours
        ld e,a
        ld d,0
        ld hl,les_seen
        add hl,de
        ld a,(hl)
        ld (tr_seen),a
        ld a,(tut_les)          ; lesson 1 starts stopped (telegraph steps)
        or a
        jr nz,.n0
        inc a
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
.n0:
        ld a,8                  ; first prompt ~2 s after the start message
        ld (tut_t),a
        ld a,1
        ld (peri_up),a          ; periscope up: lesson 2 asks to lower it
        ld hl,0xFFFF
        ld (conv_wait),hl       ; the target ship only when asked for
        ld a,(tut_les)
        cp 5                    ; weapons lesson: the gun target comes at
        jp z,tut_ship           ; once (torpedo depth moved to lesson 4)
        cp 6                    ; hiding from aircraft: on the electric
        jr nz,.n6               ; motor, slow ahead, the plane is coming
        xor a
        ld (engine),a
        ld a,2
        ld (telegraph),a
        jp tut_plane
.n6:    cp 7                    ; fleet lesson: a friendly U-class boat and
        jr nz,.n7               ; Force K (MR_FLAGS SUBS(1) | FK | RET)
        ld a,11
        ld (mis_rec+MR_FLAGS),a
        call al_go
        ; close by, so they can join in (Balazs 2026-12-17: "mire ideérnek, én
        ; elsüllyesztem egyedül"): the U-class 1.8 km north-west on her station,
        ; Force K waiting at sea 3.2 km south-south-west instead of in harbour
        ld ix,ships+ALLY_SLOT*SH_SIZE
        ld bc,-1500
        ld de,-1000
        call .lp
        ld (ix+SH_OFFX),l
        ld (ix+SH_OFFX+1),h
        ld (ix+SH_OFFY),e
        ld (ix+SH_OFFY+1),d
        ld ix,ships+(ALLY_SLOT+1)*SH_SIZE
        ld bc,-2000
        ld de,2500
        call .lp
        ld ix,ships+(ALLY_SLOT+2)*SH_SIZE
        ld bc,-1000
        ld de,2700
        call .lp
        ld a,0xFF
        ld (stat_i),a
        ld a,1                  ; stopped: the target crosses ahead of us
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
        ret
; IX = unit, BC / DE = metres from us: put it there (HL / DE = x / y)
.lp:    ld hl,(sub_y)
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        push hl
        ld hl,(sub_x)
        add hl,bc
        ld (ix+3),l
        ld (ix+4),h
        pop de
        ret
.n7:    cp 8                    ; repair lesson: depth-charged (subd.asm DMG)
        jr nz,.n8
        ld a,128
        ld (mis_rec+MR_FLAGS),a
        jp al_go
.n8:    cp 9                    ; Italian submarine 2.5 km ahead on the surface:
        jr nz,.n9               ; no torpedoes left, keeps up for a while
        ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
        ld (ix+SH_TYPE),T_ESUB
        ld (ix+SH_HP),1
        ld (ix+SH_TONS),9
        ld (ix+SH_OFFX),255
        ld (ix+SH_OFFY),255
        ld hl,(sub_x)
        ld de,1200
        add hl,de
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld hl,(sub_y)
        ld de,-2200
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        ld de,-8000
        add hl,de
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        ret
.n9:    cp 3
        ret nz
        ; attack: at 10 m on the electric motor, slow ahead, periscope down
        xor a
        ld (peri_up),a
        ld (engine),a
        ld (sub_vz),a
        ld (sub_vz+1),a
        ld a,2
        ld (telegraph),a
        ld a,10
        ld (sub_depth+1),a
        ld a,128
        ld (ballast),a
        ret


wx_entry:          ; new_game: weather, then maybe a hospital ship
        call wx_w
        jp hi_entry
wx_w:
        xor a
        ld (rl_n),a             ; new mission: empty radio log
        ld (sea_state),a
        ld (fog),a
        ld a,90                 ; the first change (wxch.asm)
        ld (wx_t),a
        ld a,(game_mode)
        cp GM_TUT
        ret z
        cp GM_CAREER
        jr nz,.r
        ld a,(mis_no)           ; the first live patrol is always calm
        or a
        ret z
.r:     ld a,(mis_rec+MR_CFG)   ; free patrol setup: weather 1..5 (bits 3-5)
        and 0x38
        jr z,.rr
        rrca
        rrca                    ; 2 * choice
        ld hl,wx_cfgt2-2
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        ld (sea_state),a
        inc hl
        ld a,(hl)
        ld (fog),a
        ret
.rr:    call rnd
        ld b,0
        cp 100
        jr c,.s
        inc b
        cp 180
        jr c,.s
        inc b
        cp 230
        jr c,.s
        inc b
.s:     ld a,b
        ld (sea_state),a
        ld c,a
        call rnd
        ld b,3                  ; fog value: 1 fog, 2 overcast, 3 rain
        cp 50
        jr c,.f
        dec b
        cp 90
        jr c,.f
        ld a,c
        cp 2
        ret nc                  ; no fog in a blow
        call rnd
        cp 26
        ret nc
        ld b,1
.f:     ld a,b
        ld (fog),a
        ret

; clear, fog, overcast, rain, gale (sea state, fog)
wx_cfgt2:    db 0,0, 0,1, 1,2, 1,3, 3,3

; briefing page (moved from mission.asm for code3 room): stub briefing
br_entry:
        call music_brief
        ; text: career 0..NMIS-1, free BR_FREE, random BR_RAND, lessons BR_LES+
        ld a,(tut_les)
        add a,BR_LES
        ld b,a
        ld a,(game_mode)
        cp GM_TUT
        jr z,.id
        ld b,BR_FREE
        cp GM_FREE
        jr z,.id
        inc b
        cp GM_RAND
        jr nz,.car
        ld a,(mis_rec+MR_TYPE)
        cp MT_MINE
        jr c,.id
        ld a,(mis_rec+MR_GOAL)
        add a,BR_SPEC
        jr .b
.car:   ld a,(mis_no)
.b:     ld b,a
.id:    ld a,(lang)
        or a
        ld a,D_BR_HU_00
        jr z,.l
        ld a,D_BR_EN_00
.l:     add a,b
        ld hl,txt_buf
        call dat_p2
        call bo_entry
        ld a,(game_mode)
        cp GM_FREE
        ret z                   ; free patrol: no orders page
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_brief_hu
        call ov_lang
        ld b,1
        ld a,2
        call scr_ctext
        ; mission number (career)
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.nn
        ld de,s_misn_hu         ; "00. MISSION": the number goes into the text,
        call ov_lang            ; so the line is centred as one
        ld a,(mis_no)
        inc a
        ld h,d
        ld l,e
        ld (hl),'0'-1
.ten:   inc (hl)
        sub 10
        jr nc,.ten
        add a,'0'+10
        inc hl
        ld (hl),a
        ld a,(de)
        cp '0'
        jr nz,.two
        inc de
.two:   ld b,3
        ld a,1
        call scr_ctext
.nn:    ld de,txt_buf
        ld b,4
        ld a,3
        call scr_ctext          ; title
        inc de
        ld b,5
        ld a,2
        call scr_ctext          ; date / place
        ; objective
        ld de,s_obj_hu
        call ov_lang
        ld b,8
        ld c,1
        ld a,2
        call scr_text
        ld a,(game_mode)
        or a                    ; GM_TUT: the goal of the lesson
        jp z,.wait
.ob:    call ob_entry
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.nr
        ld de,o_ret_hu
        call ov_lang
        ld b,10
        ld c,2
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_TYPE)  ; reconnaissance: no attack before the report
        cp MT_RECON             ; (Balázs 2026-12-22)
        jr nz,.nr
        ld de,o_rcnb_hu
        call ov_lang
        ld b,11
        ld c,2
        ld a,3
        call scr_text
.nr:    ld a,(game_mode)
        cp GM_TUT
        jr z,.wait
        ld de,o_limit_hu
        call ov_lang
        ld b,12
        ld c,2
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_LIMIT)
        call .num
        ld de,o_esc_hu
        call ov_lang
        ld b,13
        ld c,2
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_NE)
        call .num
        ld de,o_start_hu
        call ov_lang
        ld b,14
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_HOUR)
        ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld de,s_hm00
        call pstr
        ld a,(mis_rec+MR_HOUR)
        cp 5
        jr c,.ngt
        cp 20
        jr c,.nnt
.ngt:   ld de,s_night_hu
        call ov_lang
        call pstr
.nnt:   call al_entry
        call bb.id              ; a bonus task will follow (2026-12-21)
        call nz,bb.brow
.wait:  ld de,o_bsp_hu            ; SPACE starts, ESC goes back to the main menu
        call ov_lang
        ld b,23
        ld a,2
        call scr_ctext
        or 1                    ; NZ: the stub adds the lesson goal and waits
        ret
.num:   ld l,a
        ld h,0
        ld a,3
        ld (txt_fg),a
        ld a,' '
        push hl
        call pchar
        pop hl
        ld b,2
        jp pnum

s_hm00: db ":",0x30,0x30,0

        INCLUDE "brief.asm"

; apply mis_rec to a fresh game state (moved from mission.asm for code3 room)
am_entry:
        call subc_load
        call bb.id              ; bonus task of this career mission (bonus.asm)
        ld (bn_st),a
        ld ix,mis_rec
        ld a,(ix+MR_HOUR)
        ld (clk_hour),a
        xor a
        ld (clk_min),a
        ld (prev_min),a
        ld l,a
        ld h,(ix+MR_SX)         ; *256 (64 km area; was *128)
        ld (sub_x),hl
        ld h,(ix+MR_SY)
        ld (sub_y),hl
        ld a,(ix+MR_HEAD)
        ld (sub_head+1),a
        ld a,(ix+MR_TORP)
        sub 4
        ld (reserve),a
        ; convoy delay in game seconds
        ld l,(ix+MR_CWAIT)
        ld h,0
        ld de,60
        call mul_hl_de
        ld a,(game_mode)        ; career: alongside in Malta, k hours of
        cp GM_CAREER            ; passage to the patrol point (MR_CFG = k,
        jr nz,.nd               ; missions.py): the convoy k hours later
        ld a,(ix+MR_CFG)
        or a
        jr z,.nd
        push hl
        ld l,a
        ld h,0
        ld de,3600
        call mul_hl_de
        pop de
        add hl,de
        ld de,16*256
        ld (sub_x),de
        ld de,238*256
        ld (sub_y),de
.nd:    ld (conv_wait),hl
        ld a,120
        ld (gun_ammo),a
        ld hl,MG_RNDS
        ld (mg_rnd),hl
        ld a,36                 ; the Lewis ring sight a little above the horizon
        ld (mg_ay),a
        xor a
        ld (echo_on),a
        ld (ext_view),a         ; outside view / radar off
        ld (rad_tx),a
        ld hl,rad_plot
        ld b,MAX_SHIPS
.rpc:   ld (hl),a
        inc hl
        djnz .rpc
        ld (echo_n),a
        ld (echo_pos),a
        ld (fl_rp),a
        ld hl,0xFFFF
        ld (fl_cell),hl         ; floor_d recomputed at once
        call xc_clock_tod
        call al_go
        ld a,(game_mode)
        cp GM_TUT
        ret nz
        jp li_entry

; the friendly units and the Italian submarines (alin.asm)
al_go:  ld a,D_ALIN
        ld hl,mis_tab
        call dat_p2
        jp mis_tab

; (brfc overlay since 2026-12-16 22:30, run after wx_entry at new_game)
; new game: sometimes a hospital ship crosses the area
hi_entry:
        ld a,(game_mode)
        cp GM_TUT
        ret z
        ld c,128                ; free patrol / random mission: 50%
        cp GM_CAREER
        jr nz,.ch
        ld a,(mis_no)
        cp 3
        ret c                   ; not in the first career patrols
        ld c,100                ; career: ~40%
.ch:    ld a,(mis_rec+MR_CFG)   ; free patrol setup: bit 7 never, bit 6 always
        rla
        ret c
        rla
        jr c,.go
        call rnd
        cp c
        ret nc
.go:    ld ix,ships+HOSP_SLOT*SH_SIZE
        ld a,(ix+SH_TYPE)
        or a
        ret nz
        ld a,T_HOSP
        ld (ix+SH_TYPE),a
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_HP),2
        ld (ix+SH_TONS),0       ; no tonnage credit for it
        ld (ix+SH_SPD),0
        ld (ix+SH_SPD+1),12
        xor a
        ld (ix+2),a
        ld (ix+5),a
        ; across the middle: y = 24000..40320
        call rnd
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,24000
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        call rnd
        rrca
        ld hl,1200
        ld a,64                 ; west -> east (Tripoli -> Messina)
        jr nc,.d
        ld hl,62800
        ld a,192
.d:     ld (ix+SH_HEAD),a
        ld (ix+3),l
        ld (ix+4),h
        call rnd
        and 31
        ld (ix+SH_PING),a
        ret

