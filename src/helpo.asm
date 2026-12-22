; =====================================================================
;  H page body (moved out of code2 help.asm 2026-12-16 for code2 room):
;  part of the D-page overlay dmgc.  help_task (code2) computes hp_ph,
;  hp_hu, hp_sp first (mis_phase / hunted / sp_point live in code2).
; =====================================================================
hp_entry:               ; H page body (help.asm help_task does the rest)
        ld de,h_title
        ld b,1
        ld a,2
        call scr_ctext
        ld de,h_ofree_hu
        ld a,(game_mode)
        cp GM_FREE
        jr z,.oe
        or a                    ; GM_TUT: "KIKÉPZÉS, LECKE: n" (the number is
        jr z,.ln                ; written into the string, offset 17)
        ld a,(mis_rec+MR_TYPE)
        add a,a
        ld l,a
        ld h,0
        ld de,h_objs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
.oe:    call hp_lang            ; objective texts are overlay pairs (HU, EN)
        jr .o
.ln:    ld a,(tut_les)
        inc a
        ld hl,h_otut+17
        cp 10
        jr c,.l1
        ld (hl),'1'
        inc hl
        sub 10
.l1:    add a,'0'
        ld (hl),a
        inc hl
        ld (hl),0
        ld de,h_otut
.o:     ld b,3
        ld c,1
        ld a,1
        call scr_text
        ld a,(game_mode)
        cp GM_FREE
        jr z,.np
        or a                    ; GM_TUT: the step's task and hint
        jp z,.tu
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.nr
        ld de,h_ret
        ld b,4
        ld c,1
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_TYPE)  ; reconnaissance: no attack before the report
        cp MT_RECON             ; (Balázs 2026-12-22)
        jr nz,.nr
        ld a,(mis_state)
        or a
        ld de,o_rcnno_hu
        ld a,3
        jr z,.rn
        ld de,o_rcnok_hu
        ld a,2
.rn:    push af
        call hp_lang
        pop af
        ld b,5
        ld c,1
        call scr_text
.nr:    ld de,h_prog
        ld b,6
        ld c,1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call help_prog
        ld de,h_left
        ld b,7
        ld c,1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call help_time
        call bh.hrow            ; bonus task rows 19-20 (2026-12-21)
.np:    ld de,h_now
        ld b,9
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        ld a,(hp_ph)            ; precomputed by help_task (code2)
        call hp_phs
        call pstr
.tip:   ld de,h_tip
        ld b,11
        ld c,1
        ld a,2
        call scr_text
        call help_hint
        push hl
        ld b,12
        ld c,1
        ld a,1
        call scr_text
        pop de
        ld b,13
        ld c,1
        ld a,1
        call scr_text
.wx:                            ; last convoy radio report (ships.asm msg_convoy;
                                ; Balázs 2026-12-18: the message line forgets it)
        ld hl,(rc_t)
        bit 7,h
        ret z
        res 7,h
        push hl
        ld de,o_rad_hu
        ld a,(lang)
        or a
        jr z,.rh
        ld de,o_rad_en
.rh:    ld b,17
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        pop hl
        push hl
        ld l,h
        ld h,0
        ld b,2
        call pnum0
        ld a,':'
        call pchar
        pop hl
        ld h,0
        ld b,2
        call pnum0
        ld de,o_rcv_hu
        ld a,(lang)
        or a
        jr z,.rc
        ld de,o_rcv_en
.rc:    call pstr
        ld a,(rc_b)
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,CH_DEG
        jp pchar
.tu:    ld a,(gr_hint)          ; training: the step's task and hint come from
        or a                    ; help.asm (texts are back); aground tip here
        ret z
        jp .tip
h_objs: dw h_o0_hu, h_o1_hu, h_o2_hu, h_o3_hu, h_o4_hu, h_o5_hu, h_o6_hu, h_o7_hu, h_o8_hu
; DE = the HU text of an overlay pair: in English the EN text that follows it
hp_lang:
        ld a,(lang)
        or a
        ret z
        ex de,hl
        xor a
        ld b,a
        ld c,a
        cpir
        ex de,hl
        ret

help_prog:
        ld a,(mis_rec+MR_TYPE)
        cp MT_TONS
        jr z,.tons
        cp MT_FLEET
        jr z,.fleet
        cp MT_TANK
        jr z,.tank
        cp MT_DEST
        jr z,.dest
        cp MT_SUB
        jr z,.sub
        cp MT_RECON
        jr z,.rcn
        cp MT_LAND
        jr nc,.spc
        ld a,'-'
        jp pchar
.fleet: ld hl,(score_t)
        ld de,(team_t)
        add hl,de
        jr .t1
.tons:  ld hl,(score_t)
.t1:    call ptons_a
        ld de,h_of
        call pstr
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        call ptons_a
        ld de,h_brt
        jp pstr
.tank:  ld a,(kills+T_TANKER)
        jr .c1
.dest:  ld a,(kills+T_DESTROYER)
        ld hl,kills+T_TORPBOAT
        add a,(hl)
        jr .c1
.sub:   ld a,(kills+T_ESUB)
.c1:    ld l,a
        ld h,0
        call dpnum
        ld de,h_of
        call pstr
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        jp dpnum
.spc:   ld a,(hp_sp)
        jr .rc1
.rcn:   ld a,15
.rc1:   push af
        ld a,(mis_rcn)
        ld l,a
        ld h,0
        call dpnum
        ld de,h_of
        call pstr
        pop af
        ld l,a
        ld h,0
        call dpnum
        ld de,h_min
        jp pstr

help_time:
        ld a,(mis_rec+MR_LIMIT)
        ld l,a
        ld h,0
        ld de,60
        call mul_hl_de
        ld de,(mis_elapsed)
        or a
        sbc hl,de
        jr nc,.ok
        ld hl,0
.ok:    push hl
        ld de,60
        call div16
        push hl
        call dpnum
        ld de,h_hour
        call pstr
        pop hl
        ld de,60
        call mul_hl_de
        ex de,hl
        pop hl
        or a
        sbc hl,de
        call dpnum
        ld de,h_min
        jp pstr

; -> DE = first line, HL = second line of the most useful hint now
help_hint:
        ld a,(gr_hint)          ; ran aground lately (land.asm)
        or a
        jr z,.h0
        ld de,t_gr1
        ld hl,t_gr2
        ret
.h0:    ld a,(damage)
        cp 60
        jr c,.h1
        ld de,t_dmg1
        ld hl,t_dmg2
        ret
.h1:     ld a,(sub_depth+1)
        cp 95
        jr c,.h2
        ld de,t_deep1
        ld hl,t_deep2
        ret
.h2:     ld a,(hp_hu)
        or a
        jr z,.h3
        ld de,t_hunt1
        ld hl,t_hunt2
        ret
.h3:     ld a,(battery+1)
        cp 0x30
        jr nc,.h4
        ld de,t_bat1
        ld hl,t_bat2
        ret
.h4:     ld a,(air)
        cp 40
        jr nc,.h5
        ld de,t_air1
        ld hl,t_air2
        ret
.h5:     ld a,(reserve)
        ld hl,tubes
        ld b,4
.tb:    or (hl)
        inc hl
        djnz .tb
        or a
        jr nz,.h6
        ld de,t_torp1
        ld hl,t_torp2
        ret
.h6:     ld a,(hp_ph)
        ld de,t_src1
        ld hl,t_src2
        or a
        ret z
        cp 7                    ; to the patrol point: look out on the way
        ret z
        ld de,t_atk1
        ld hl,t_atk2
        dec a
        ret z
        ld de,t_shd1
        ld hl,t_shd2
        dec a
        ret z
        ld de,t_home1
        ld hl,t_home2
        dec a
        ret z
        dec a
        ret z
        ld de,t_spc1
        ld hl,t_spc2
        ret

; HL hundreds of tons, no leading spaces
ptons_a:
        push hl
        call dpnum
        pop hl
        ld a,h
        or l
        ret z
        ld a,'0'
        call pchar
        ld a,'0'
        jp pchar

hp_phs: add a,a                 ; A = phase -> DE = its text (copy of ph_str)
        ld l,a
        ld h,0
        ld de,hp_ptab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
hp_ptab: dw p_srch, p_atk, p_shad, p_home, p_run, p_land, p_resc, p_patr
