; =====================================================================
;  in-mission guidance: task messages, H = task + hint page, K = keys page
;  (page 2 code)
; =====================================================================

; once a game minute from mission_tick: announce the next task when it changes
phase_tick:
        ld a,(game_mode)
        cp GM_TUT
        ret z
        ld hl,(mis_elapsed)
        ld a,h
        or a
        jr nz,.go
        ld a,l
        cp 1
        jp z,wx_msg
        cp 6
        jr nz,.n6
        ld de,p_hkey            ; remind once where help is
        ld a,1
        jp post_msg
.n6:    cp 2
        jr nc,.go
        ld a,0xFF               ; mission start: let the start message stand
        ld (ph_last),a
        ret
.go:    push ix
        call mis_phase
        pop ix
        ld hl,ph_last
        cp (hl)
        ret z
        ld (hl),a
        call ph_str
        push de
        ld de,p_pre
        ld a,3
        call post_msg
        pop de
        jp pstr

; A = phase -> DE = its text
ph_str:
        add a,a
        ld l,a
        ld h,0
        ld de,ph_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
ph_tab: dw p_srch, p_atk, p_shad, p_home, p_run, p_land, p_resc, p_patr

; A = 0 search, 1 attack, 2 shadow, 3 return to harbour, 4 reach the harbour (run),
; 5 landing, 6 rescue, 7 sail from Malta to the patrol point (clobbers IX)
mis_phase:
        ld a,(mis_state)
        or a
        ld a,3
        ret nz
        ld a,(game_mode)
        cp GM_FREE
        jr z,.scan
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        ld a,4
        ret z
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr c,.scan
        cp MT_SUB
        jr z,.scan
        dec a                   ; 5 landing, 6 rescue
        ret
.scan:  ld ix,ships
        ld b,MAX_SHIPS
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_SEEN)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        cp 9000/256
        jr nc,.n
        call is_target
        jr z,.n
        ld a,(game_mode)
        cp GM_FREE
        jr z,.atk
        ld a,(mis_rec+MR_TYPE)
        cp MT_RECON
        ld a,2
        ret z
.atk:   ld a,1
        ret
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        call wp_pos             ; on the way to the patrol point?
        ld a,0
        ret c
        ld bc,(sub_x)           ; there (within 2 km): it is done
        call .nr
        jr nc,.far
        ex de,hl
        ld bc,(sub_y)
        call .nr
        jr nc,.far
        xor a
        ld (mis_rec+MR_CFG),a
        ret
.far:   ld a,7
        ret
.nr:    or a                    ; carry: |HL - BC| < 2000
        sbc hl,bc
        call abs_hl
        ld bc,2000
        or a
        sbc hl,bc
        ret

; career, on the way from Malta: HL = x, DE = y of the patrol point
; (MR_SX/SY); carry: none (reached, or not a career patrol)
wp_pos:
        ld a,(game_mode)
        cp GM_CAREER
        scf
        ret nz
        ld a,(mis_rec+MR_CFG)
        or a
        scf
        ret z
        ld a,(mis_rec+MR_SY)
        ld d,a
        ld e,0
        ld a,(mis_rec+MR_SX)
        ld h,a
        ld l,0
        or a
        ret

; NZ if an enemy is hunting us (clobbers IX)
hunted:
        ld ix,ships
        ld b,MAX_SHIPS
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.n
        ld a,TF_ALLY
        call ty_flag
        jr nz,.n
        or 1
        ret
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        xor a
        ret

; ---------------------------------------------------------------------
; from the game loop: D / L / H / K open their page (game frozen); the same
; key closes it again (scr_xk, checked by scr_wait).  NZ if a page was shown.
page_keys:
        KEYHIT K_D
        ld hl,KX_D
        ld de,yc_dmg_show
        jr nz,.go
        KEYHIT K_L
        ld hl,KX_L
        ld de,yc_echo_show
        jr nz,.go
        KEYHIT K_H
        ld hl,KX_H
        ld de,help_show0
        jr nz,.go
        KEYHIT K_K
        ret z
        ld hl,KX_K
        ld de,help_show1
.go:    ld (scr_xk),hl
        push de
        ld a,(map_on)
        or a
        call nz,map_close
        pop hl
        call .jp
        ld a,0xFF
        ld (scr_xk),a
        or a
        ret
.jp:    jp (hl)
help_show0:
        xor a
        jr help_show
help_show1:
        ld a,1
; A = first page (0 task and hint, 1 keys). The game is frozen meanwhile.
help_show:
        ld (hp_pg),a
        ld a,(map_on)
        or a
        call nz,map_close
.pg:    xor a
        call scr_open
        MAPSEG SEG_PN
        push ix
        ld a,(hp_pg)
        or a
        jr nz,.k
        call help_task
        jr .w
.k:     call yc_help_keys   ; code3 (dmg.asm)
.w:     pop ix
        call scr_wait
        jr nz,.out
        ld a,(hp_pg)
        or a
        jr nz,.out
        inc a
        ld (hp_pg),a
        jr .pg
.out:   jp scr_close

help_task:
        ld de,h_title
        ld b,1
        ld a,2
        call scr_ctext
        ld de,h_ofree
        ld a,(game_mode)
        cp GM_FREE
        jr z,.o
        ld de,h_otut
        or a                    ; GM_TUT
        jr z,.o
        ld a,(mis_rec+MR_TYPE)
        add a,a
        ld l,a
        ld h,0
        ld de,h_objs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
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
.np:    ld de,h_now
        ld b,9
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        call mis_phase
        call ph_str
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
.wx:
        ld de,h_wx
        ld b,15
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        call wx_text
        ld de,h_more
        ld b,23
        ld a,1
        jp scr_ctext
.tu:    call help_tut
        ld a,(gr_hint)          ; aground: what to do (rows 11-13)
        or a
        jr z,.wx
        jr .tip
; training: task and hint of the current step (t_N / u_N, keys filled in);
; the H page also completes the "H: task and hint" step (tc_flag)
help_tut:
        ld a,(tut_step)
        cp TUT_HLP              ; only that step: other tc_flag steps stay
        jr nz,.nf
        ld (tut_flag),a
.nf:
        ld hl,tut_end
        cp (hl)
        ret nc
        add a,a
        push af
        ld de,h_task
        ld b,5
        call .ln
        pop af
        inc a
        ld de,h_tip
        ld b,8
.ln:    push bc
        push af
        ld c,1
        ld a,2
        call scr_text
        pop af
        ld hl,tut_fmt           ; code3 (keys.asm) -> tut_buf
        call yc_hl
        pop bc
        inc b
        ld de,tut_buf
        ld c,1                  ; same column as the labels (Balázs 20:25)
        ld a,1
        jp scr_text
h_objs: dw h_o0, h_o1, h_o2, h_o3, h_o4, h_o5, h_o6, h_o7, h_o8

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
        call pnum_a
        ld de,h_of
        call pstr
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        jp pnum_a
.spc:   call sp_point
        ld a,(iy+2)
        and 0x7F
        jr .rc1
.rcn:   ld a,15
.rc1:   push af
        ld a,(mis_rcn)
        ld l,a
        ld h,0
        call pnum_a
        ld de,h_of
        call pstr
        pop af
        ld l,a
        ld h,0
        call pnum_a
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
        call pnum_a
        ld de,h_hour
        call pstr
        pop hl
        ld de,60
        call mul_hl_de
        ex de,hl
        pop hl
        or a
        sbc hl,de
        call pnum_a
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
.h2:     call hunted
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
.h6:     call mis_phase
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

; print HL without leading spaces
pnum_a:
        call utoa
        ld de,num_buf
        ld b,4
.s:     ld a,(de)
        cp ' '
        jr nz,.p
        inc de
        djnz .s
.p:     jp pstr
; HL hundreds of tons, no leading spaces
ptons_a:
        push hl
        call pnum_a
        pop hl
        ld a,h
        or l
        ret z
        ld a,'0'
        call pchar
        ld a,'0'
        jp pchar

hp_pg:      db 0
ph_last:    db 0xFF

