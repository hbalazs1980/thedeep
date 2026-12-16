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

help_task:                      ; body in the dmgc overlay (helpo.asm hp_entry)
        ld a,(game_mode)
        or a
        jr z,.ns                ; GM_TUT: none of these is shown
        call mis_phase
        ld (hp_ph),a
        call hunted
        ld (hp_hu),a
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr c,.ns
        push iy                 ; IY is kept (the overlay load needs it)
        call sp_point
        ld a,(iy+2)
        pop iy
        and 0x7F
        ld (hp_sp),a
.ns:    ld hl,help_ov
        call yc_hl
        MAPSEG SEG_PN
        ld a,(game_mode)
        or a                    ; GM_TUT: the step's task and hint (rows 5-9)
        call z,help_tut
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
hp_pg:      db 0
ph_last:    db 0xFF

