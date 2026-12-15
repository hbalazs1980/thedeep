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
ph_tab: dw p_srch, p_atk, p_shad, p_home, p_run, p_land, p_resc

; A = 0 search, 1 attack, 2 shadow, 3 return to harbour, 4 reach the harbour (run)
; (clobbers IX)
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
        xor a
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
.k:     call help_keys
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
        ld de,h_tip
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
h_objs: dw h_o0, h_o1, h_o2, h_o3, h_o4, h_o5, h_o6, h_o7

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
        ld a,(damage)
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

help_keys:
        call key_custom
        jr z,.std
        call yc_keys_list       ; redefined: the real bindings
        jr .e
.std:   ld de,k_title
        ld b,1
        ld a,2
        call scr_ctext
        ld hl,k_tab
        ld b,3
.l:     ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,d
        or e
        jr z,.e
        push hl
        push bc
        ld c,0
        ld a,1
        call scr_text
        pop bc
        pop hl
        inc b
        jr .l
.e:     ld de,h_back
        ld b,23
        ld a,1
        jp scr_ctext
k_tab:  dw k_0, k_1, k_2, k_3, k_4, k_5, k_6, k_7, k_8, k_9, k_10, k_11, k_12, k_13, 0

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

; ---------------------------------------------------------------------
; D = damage report: side view with each section coloured by its state,
; list with condition %, effects and the dockyard repair time.  Frozen game.
dmg_show:
        ld a,(map_on)
        or a
        call nz,map_close
        xor a
        call scr_open
        ld hl,scr_pal+2*4       ; bands 2..8: navy, green, yellow, red
        ld b,7
.p:     ld (hl),SCR_C0
        inc hl
        ld (hl),DMG_C1
        inc hl
        ld (hl),DMG_C2
        inc hl
        ld (hl),DMG_C3
        inc hl
        djnz .p
        call scr_lpt
        MAPSEG SEG_PN
        push ix
        ld de,d_title
        ld b,0
        ld a,2
        call scr_ctext
        ; the boat, section by section
        ld hl,dmg_shape
.sec:   ld a,(hl)
        inc hl
        cp 0xFF
        jr z,.dig
        call sec_col
        ld (dm_col),a
.sp:    ld a,(hl)
        inc hl
        cp 0xFF
        jr z,.sec
        ld b,a
        ld e,(hl)
        inc hl
        ld d,0
        sla e
        rl d
        ld c,(hl)
        inc hl
        push hl
        ld l,c
        ld h,0
        add hl,hl
        ld a,(dm_col)
        call hline
        pop hl
        jr .sp
        ; numbers on the sections (hull: coloured digit under the keel)
.dig:   ld hl,dmg_digits
        ld b,6
.dg:    push bc
        ld a,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        push hl
        push af
        call sec_col
        ld e,a
        pop af
        push af
        cp 5
        ld a,e
        jr z,.hu
        ld (txt_bg),a
        xor a
        ld (txt_fg),a
        jr .dc
.hu:    ld (txt_fg),a
        xor a
        ld (txt_bg),a
.dc:    call at_panel
        pop af
        add a,'1'
        call pchar
        pop hl
        pop bc
        djnz .dg
        ; list
        ld b,0
.ls:    push bc
        ld a,b
        add a,a
        add a,10
        ld (dm_row),a
        ; name
        ld a,b
        add a,'1'
        ld (dm_nm),a
        ld de,dm_nm
        ld a,(dm_row)
        ld b,a
        ld c,1
        ld a,1
        call scr_text
        pop bc
        push bc
        ld a,b
        add a,a
        ld l,a
        ld h,0
        ld de,d_snames
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(dm_row)
        ld b,a
        ld c,3
        ld a,1
        call scr_text
        ; condition %
        pop bc
        push bc
        ld hl,sec_cond
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        ld (dm_val),a
        ld c,36
        cp 10
        jr c,.cl
        dec c
        cp 100
        jr c,.cl
        dec c
.cl:    ld a,(dm_row)
        ld b,a
        call at_panel
        pop bc
        push bc
        ld a,b
        call sec_col
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld a,(dm_val)
        ld l,a
        ld h,0
        call pnum_a
        ld a,'%'
        call pchar
        ; effect line
        pop bc
        push bc
        ld a,(dm_val)
        ld de,d_ok
        ld c,1
        cp 50
        jr nc,.ef
        ld a,b
        add a,a
        ld l,a
        ld h,0
        ld de,d_effs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld c,3
        ld a,b
        cp 1
        jr nz,.ef
        ld a,(dm_val)
        cp 25
        jr nc,.ef
        ld de,d_e1b
.ef:    ld a,(dm_row)
        inc a
        ld b,a
        ld a,c
        ld c,5
        call scr_text
        pop bc
        inc b
        ld a,b
        cp 6
        jp c,.ls
        ; repairs
        ld a,(damage)
        or a
        ld de,d_allok
        jr z,.rp
        ld a,(docked)
        or a
        ld de,d_norep
        jr z,.rp
        ld de,d_rep
        ld b,22
        ld c,1
        ld a,2
        call scr_text
        ; worst section deficit x REP_SEC/60 minutes
        ld hl,sec_cond
        ld b,6
        ld c,100
.mn:    ld a,(hl)
        cp c
        jr nc,.mx
        ld c,a
.mx:    inc hl
        djnz .mn
        ld a,100
        sub c
        ld l,a
        ld h,0
        ld de,REP_SEC/60
        call mul_hl_de
        push hl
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
        call pstr
        jr .bk
.rp:    ld b,22
        ld c,1
        ld a,2
        call scr_text
.bk:    ld de,h_back
        ld b,24
        ld a,1
        call scr_ctext
        pop ix
        call scr_wait
        jp scr_close

; A = section -> A = colour 1 green (>= 70%), 2 yellow (>= 40%), 3 red
sec_col:
        push hl
        push de
        ld e,a
        ld d,0
        ld hl,sec_cond
        add hl,de
        ld a,(hl)
        pop de
        pop hl
        cp 40
        jr c,.r
        cp 70
        jr c,.y
        ld a,1
        ret
.y:     ld a,2
        ret
.r:     ld a,3
        ret

d_snames:   dw d_s0, d_s1, d_s2, d_s3, d_s4, d_s5
d_effs:     dw d_e0, d_e1, d_e2, d_e3, d_e4, d_e5
dm_col:     db 0
dm_row:     db 0
dm_val:     db 0
dm_nm:      db '1',0
        INCLUDE "gen/dmgsub.inc"
