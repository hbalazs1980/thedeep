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
        ld de,o_fleet
        cp MT_FLEET
        jr z,.tn
        or a
        jr nz,.n0
        ld de,o_tons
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
.n0:    ld de,o_tank
        cp MT_TANK
        jr z,.cnt
        ld de,o_dest
        cp MT_DEST
        jr z,.cnt
        cp MT_SUB
        jr nz,.ns
        ld de,bo_sub
        call bo_str
        jr .cnt
.ns:    ld de,o_recon
        cp MT_RECON
        jp z,pstr
        ld de,o_land
        cp MT_LAND
        jp z,pstr
        ld de,o_resc
        cp MT_RESC
        jp z,pstr
        ld de,o_run
        jp pstr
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
        ld de,o_ally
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
        ld de,o_asubs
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
.r:     ld de,o_radio
        ld b,18
        ld c,2
        ld a,1
        call scr_text
        ld de,o_radio2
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
        call xc_allies_init
        ld a,0xFF
        ld (stat_i),a
        ld a,1                  ; stopped: the target crosses ahead of us
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
        ret
.n7:    cp 8                    ; repair lesson: depth-charged (subd.asm DMG)
        jr nz,.n8
        ld a,128
        ld (mis_rec+MR_FLAGS),a
        jp xc_allies_init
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


wx_entry:          ; weather at new_game (moved from land.asm, code2 room)
        xor a
        ld (sea_state),a
        ld (fog),a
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
