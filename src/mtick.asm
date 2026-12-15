; =====================================================================
;  in-game mission logic (page 2, with the other in-game modules)
; =====================================================================
; ---------------------------------------------------------------------
; called from the game loop: objectives, time limit, tutorial
mission_tick:
        ld a,(game_mode)
        cp GM_TUT
        call z,tut_tick
        ld a,(clk_min)
        ld hl,prev_min
        cp (hl)
        ret z
        ld (hl),a
        ld hl,(mis_elapsed)
        inc hl
        ld (mis_elapsed),hl
        call phase_tick
        ld a,(game_mode)
        cp GM_FREE
        ret z
        ld a,(mis_state)
        or a
        jr nz,.ret
        call objective_done
        ret z                   ; not yet
        ld a,(game_mode)
        cp GM_TUT
        ret z                   ; tutorial ends by its own steps
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.win
        ld a,1
        ld (mis_state),a
        ld de,m_objok
        ld a,3
        jp post_msg
.ret:   ld a,(docked)
        or a
        jr nz,.win
        ; time limit
.tl:    ld a,(game_mode)
        cp GM_TUT
        ret z
        ld a,(mis_rec+MR_LIMIT)
        ld l,a
        ld h,0
        ld de,60
        call mul_hl_de
        ld de,(mis_elapsed)
        or a
        sbc hl,de
        ret nc
        ld a,2
        ld (mis_result),a
        ld de,m_timeup
        ld a,2
        jp post_msg
.win:   ld a,1
        ld (mis_result),a
        ld de,m_misok
        ld a,3
        jp post_msg

; NZ when the objective of mis_rec is fulfilled
objective_done:
        ld a,(mis_rec+MR_TYPE)
        or a
        jr nz,.n0
        ; tonnage: score_t (hundreds) >= goal * 10
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ex de,hl
        ld hl,(score_t)
        or a
        sbc hl,de
        jr nc,.yes
        jr .no
.n0:    ld b,a
        ld hl,kills+T_TANKER
        cp MT_TANK
        jr z,.cnt
        cp MT_DEST
        jr nz,.nd
        ld a,(kills+T_DESTROYER)
        ld hl,kills+T_TORPBOAT
        add a,(hl)
        jr .cnt1
.nd:    cp MT_FLEET
        jr z,.fleet
        cp MT_RECON
        jr z,.recon
        cp MT_LAND
        jr nc,.spec
        ; run: reach the harbour
        ld a,(docked)
        or a
        ret
.cnt:   ld a,(hl)
.cnt1:  ld c,a
        ld a,(mis_rec+MR_GOAL)
        ld b,a
        ld a,c
        cp b
        jr nc,.yes
.no:    xor a
        ret
.yes:   or 1
        ret
.fleet: ; own + friendly tonnage >= goal * 10
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ex de,hl
        push de
        ld hl,(score_t)
        ld de,(team_t)
        add hl,de
        pop de
        or a
        sbc hl,de
        jr nc,.yes
        jr .no
.recon: ; a merchant within 6 km for 15 game minutes
        ld ix,ships
        ld b,MAX_SHIPS
.rl:    ld a,(ix+SH_TYPE)
        or a
        jr z,.rn
        cp T_DESTROYER
        jr nc,.rn
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,6000
        or a
        sbc hl,de
        jr c,.near
.rn:    ld de,SH_SIZE
        add ix,de
        djnz .rl
        jr .no
.near:  ld hl,mis_rcn
        inc (hl)
        ld a,(hl)
        cp 15
        jr c,.no
        ld de,m_recon
        ld a,3
        call post_msg
        jr .yes
.spec:  ; special: lie stopped on the surface at the point (at night if asked)
        call sp_point
        push de
        ld de,(sub_x)
        or a
        sbc hl,de
        pop de
        push hl
        ld hl,(sub_y)
        ex de,hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
        call approx_dist
        push hl
        call sp_point
        pop hl
        ld e,(iy+3)
        ld d,0
        ex de,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        or a
        sbc hl,de
        jp nc,.no               ; not at the point yet
        ld de,t_spsurf
        ld a,(sub_depth+1)
        cp 2
        jr nc,.sph
        ld a,(sub_spd+1)
        or a
        jr z,.sst
        inc a
        jr nz,.sph
.sst:   bit 7,(iy+2)
        jr z,.snt
        call is_night
        ld de,t_spdark
        jr nc,.sph
.snt:   ld a,(mis_rcn)
        or a
        jr nz,.sp1
        ld de,m_landgo
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr z,.sg
        ld de,m_rescgo
.sg:    ld a,1
        call post_msg
.sp1:   ld hl,mis_rcn
        inc (hl)
        ld b,(hl)
        push bc
        call sp_point
        pop bc
        ld a,(iy+2)
        and 0x7F
        dec a
        cp b
        jp nc,.no
        ld de,m_landok
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr z,.so
        ld de,m_rescok
.so:    ld a,3
        call post_msg
        jp .yes
.sph:   ld a,2
        call post_msg
        jp .no

; special mission point (MR_GOAL indexes sp_tab) -> HL = x, DE = y (m), IY -> record
sp_point:
        ld a,(mis_rec+MR_GOAL)
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld iy,sp_tab
        add iy,de
        ld h,(iy+0)
        ld l,0
        srl h
        rr l
        ld d,(iy+1)
        ld e,0
        srl d
        rr e
        ret
; x, y (128 m), minutes (+0x80: only at night), radius (16 m)
sp_tab: db 58,22,0x80|10,50     ; 0: beach on the Sicilian coast (COPP party, Husky)
        db 162,106,3,25         ; 1: the airmen's dinghy

; ---------------------------------------------------------------------
; tutorial: one prompt at a time, shown again every few seconds
tut_tick:
        ld a,(tut_step)
        cp 12
        ret nc
        call tut_cond
        jr z,.notyet
        ld hl,tut_step
        inc (hl)
        xor a
        ld (tut_t),a
        ld (tut_flag),a
        ld a,(tut_step)
        cp 6
        call z,tut_ship
        ld a,(tut_step)
        cp 12
        jr c,.show
        ld a,1
        ld (mis_result),a
        ld de,s_tutok
        ld a,3
        jp post_msg
.notyet:
        ld a,(frame_cnt)
        and 0x0F
        ret nz
        ld hl,tut_t
        ld a,(hl)
        dec (hl)
        and 0x1F
        ret nz
.show:  ld a,(tut_step)
        add a,a
        ld l,a
        ld h,0
        ld de,tut_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,3
        jp post_msg

tut_strs:   dw t_0,t_1,t_2,t_3,t_4,t_5,t_6,t_7,t_8,t_9,t_10,t_11

; NZ when the current step is done
tut_cond:
        ld a,(tut_step)
        or a
        jr nz,.s1
        ld a,(rudder)
        or a
        ret
.s1:    dec a
        jr nz,.s2
        ld a,(telegraph)
        cp 3
        ret
.s2:    dec a
        jr nz,.s3
        ld a,(tut_flag)         ; set when the chart was closed
        or a
        ret
.s3:    dec a
        jr nz,.s4
        ld a,(engine)
        xor 1
        ret
.s4:    dec a
        jr nz,.s5
        ld a,(sub_depth+1)
        cp 7
        jr nc,.y
.n:     xor a
        ret
.y:     or 1
        ret
.s5:    dec a
        jr nz,.s6
        ld a,(peri_up)
        or a
        ret z
        ld a,(zoom)
        or a
        ret
.s6:    dec a
        jr nz,.s7
        ld a,(fired_t)          ; a torpedo was fired
        or a
        ret
.s7:    dec a
        jr nz,.s8
        ld a,(kills+T_FREIGHTER)
        or a
        ret
.s8:    dec a
        jr nz,.s9
        ld a,(tut_flag)         ; set when the outside view was used
        or a
        ret
.s9:    dec a
        jr nz,.s10
        ld a,(sub_depth+1)
        cp 40
        jr nc,.y
        jr .n
.s10:   dec a
        jr nz,.s11
        ld a,(sub_depth+1)
        cp 2
        jr c,.y
        jr .n
.s11:   ld a,(docked)
        or a
        ret

; target ship for the tutorial: a slow lone freighter crossing ahead
tut_ship:
        ld hl,0
        ld (conv_wait),hl
        ret

; ---------------------------------------------------------------------
