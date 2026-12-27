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
        cp MT_MINE              ; special operation (spcom.asm)
        ld de,(gm_task)
        jr nc,.o
        add a,a
        ld l,a
        ld h,0
        ld de,h_objs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
.oe:    call ov_lang            ; objective texts are overlay pairs (HU, EN)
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
        jp z,.np
        or a                    ; GM_TUT: the step's task and hint
        jp z,.tu
        ld a,(mis_rec+MR_TYPE)  ; tankers, escorts, submarines: how many ("... HADIHAJÓT: 1")
        cp MT_SUB
        jp z,.gn
        dec a
        cp MT_DEST
        jr nc,.n1
.gn:
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_GOAL)
        add a,'0'
        call pchar
.n1:    ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.nr
        ld de,h_ret_hu
        call ov_lang
        ld bc,4*256+1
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
        call ov_lang
        pop af
        ld bc,5*256+1
        call scr_text
.nr:    ld de,h_prog
        ld bc,6*256+1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call help_prog
        ld de,h_left
        ld bc,7*256+1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call help_time
        call bh.hrow            ; bonus task rows 19-20 (2026-12-21)
.np:    ld de,h_now
        ld bc,9*256+1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        ld a,(hp_ph)            ; precomputed by help_task (code2)
        call hp_phs
        call pstr
.tip:   ld de,h_tip
        ld bc,11*256+1
        ld a,2
        call scr_text
        call help_hint
        push hl
        bit 7,d                 ; an overlay text pair, else a page-0/1 text
        call nz,ov_lang
        ld bc,12*256+1
        ld a,1
        call scr_text
        pop de
        bit 7,d
        call nz,ov_lang
        ld bc,13*256+1
        ld a,1
        call scr_text
.wx:    ld hl,rl_key            ; radio log (convrep.asm), newest first;
        ld (scr_hook),hl        ; ▲▼ page it (scr_wait calls rl_key)
        xor a
        ld (rl_pg),a
        jp rl_show
.tu:    ld a,(gr_hint)          ; training: the step's task and hint come from
        or a                    ; help.asm (texts are back); aground tip here
        jp z,.wx                ; the radio log is shown in lessons too
        jp .tip
h_objs: dw h_o0_hu, h_o1_hu, h_o2_hu, h_o3_hu, h_o4_hu, h_o5_hu, h_o6_hu, h_o7_hu, h_o8_hu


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
        cp MT_MINE
        jr nc,.so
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
        ld hl,(mis_rec+MR_GOAL)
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
.so:    ld bc,(gm_goal)
        ld a,(sp_st+1)          ; S_HIT
        jr .c2
.sub:   ld a,(kills+T_ESUB)
.c1:    ld bc,(mis_rec+MR_GOAL)
.c2:    push bc
        call num_of
        pop hl
        ld h,0
        jp dpnum
.spc:   ld a,(hp_sp)
        jr .rc1
.rcn:   ld a,15
.rc1:   push af
        ld a,(mis_rcn)
        call num_of
        pop af
        ld l,a
        ld h,0
.min:   call dpnum
        ld de,h_min
        jp pstr
num_of: ld l,a                  ; "n / "
        ld h,0
        call dpnum
        ld de,h_of
        jp pstr

help_time:
        ld a,(mis_state)        ; the objective is done: no limit for the way home
        or a                    ; (while the bonus task is open its time runs on)
        jr z,.lim
        ld a,(bn_st)
        sub 0x41
        cp 10
        jr c,.lim
        ld de,h_nolim_hu
        call ov_lang
        jp pstr
.lim:   ld hl,(mis_rec+MR_LIMIT)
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
        jr help_prog.min

; -> DE = first line, HL = second line of the most useful hint now
help_hint:                      ; the second line of a pair follows the first in ovs_dmg.inc
        ld a,(gr_hint)          ; ran aground lately (land.asm)
        or a
        ld de,t_gr1_hu
        jr nz,.two
        ld a,(damage)
        cp 60
        ld de,t_dmg1_hu
        jr nc,.two
        ld a,(sub_depth+1)
        cp 95
        ld de,t_deep1_hu
        jr nc,.two
        ld a,(hp_hu)
        or a
        ld de,t_hunt1_hu
        jr nz,.two
        ld a,(battery+1)
        cp 0x30
        ld de,t_bat1_hu
        jr c,.two
        ld a,(air)
        cp 40
        ld de,t_air1_hu
        jr c,.two
        ld a,(reserve)
        ld hl,tubes
        ld b,4
.tb:    or (hl)
        inc hl
        djnz .tb
        ld de,t_torp1_hu
        jr nz,.h6
.two:   ld h,d                  ; HL = the text after (HU, EN) of DE
        ld l,e
        call .sk
.sk:    ld a,(hl)
        inc hl
        or a
        jr nz,.sk
        ret
.h6:     ld a,(hp_ph)
        ld de,t_src1
        ld hl,t_src2
        or a
        ret z
        cp 7                    ; to the patrol point, or a special operation:
        ret nc                  ; look out on the way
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
        call .z
.z:     ld a,'0'
        jp pchar

hp_phs: cp 8                    ; special operation
        jp nc,gm_now
        add a,a                 ; A = phase -> DE = its text (copy of ph_str)
        ld l,a
        ld h,0
        ld de,hp_ptab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
hp_ptab: dw p_srch, p_atk, p_shad, p_home, p_run, p_land, p_resc, p_patr

; from rt_tick (trail.asm): the two radio messages (Balázs 2026-12-24): the
; convoy has left the area; the announced bonus task is done (once: bn_st bit 5)
rt_chk: ld hl,rt_f
        bit 1,(hl)
        jr z,.b
        res 1,(hl)
        ld de,x_cleft_hu
        call .say
.b:     ld a,(bn_st)
        bit 5,a
        ret nz
        call bh.test
        ret z
        ld hl,bn_st
        set 5,(hl)
        ld a,TE_BON
        call rt_own
        ld de,x_bdone_hu
.say:   call ov_lang
        ld hl,tut_buf
        call bh.cpy
        ld de,tut_buf
        ld a,3
        jp post_msg

; from rt_tick: the route is full: every second point goes, the interval doubles
rt_half:
        ld a,RT_MAX/2
        ld (rt_n),a
        ld b,a
        ld hl,rt_p
        ld d,h
        ld e,l
.l:     ld a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(hl)
        ld (de),a
        inc de
        inc hl
        inc hl
        inc hl
        djnz .l
        ld hl,rt_iv
        sla (hl)
        ld hl,rt_ev
        ld de,4
        ld b,RT_EV
.e:     srl (hl)
        add hl,de
        djnz .e
        ret

; from cd_wait (trailm.asm): the mission code of a random mission with the
; difficulty on row 20 of the orders and debriefing pages
cd_line:
        ld a,(rn_code)
        or a
        ret z
        ld de,s_code
        ld b,20
        ld c,6
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld de,rn_code
        call pstr
        ld a,(difficulty)
        add a,a
        ld l,a
        ld h,0
        ld de,diff_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,20
        ld c,18
        ld a,1
        jp scr_text

