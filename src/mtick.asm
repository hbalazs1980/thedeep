; =====================================================================
;  in-game mission logic (page 2, with the other in-game modules)
; =====================================================================
; ---------------------------------------------------------------------
; called from the game loop: objectives, time limit, tutorial
mission_tick:
        call echo_tick
        ld a,(rad_tx)           ; radar transmitting (also with its view
        or a                    ; closed): escorts may take a bearing
        ld hl,rad_esm
        call nz,yc_hl
        ld a,(game_mode)
        cp GM_TUT
        call z,tut_go
        ld a,(clk_min)
        ld hl,prev_min
        cp (hl)
        ret z
        ld (hl),a
        ld hl,(mis_elapsed)
        inc hl
        ld (mis_elapsed),hl
        ld hl,gr_hint           ; aground hint fades after 10 game minutes
        ld a,(hl)
        or a
        jr z,.ng
        dec (hl)
.ng:
        call phase_tick
        ld hl,bn_tick           ; bonus task announcement (mission.asm), after
        call yc_hl              ; the phase message so that it stays
        ld a,(game_mode)
        cp GM_FREE
        ret z
        ld a,(mis_state)
        or a
        jr nz,.ret
        call objective_done
        jr z,.tl                ; not yet: only the time limit (2026-12-23: it was
                                ; never checked before the objective was done)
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
.nd:    ld hl,kills+T_ESUB
        cp MT_SUB
        jr z,.cnt
        cp MT_FLEET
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
        call dsub
        pop de
        push hl
        ld hl,(sub_y)
        ex de,hl
        call dsub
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
        cp 6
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
        ld d,(iy+1)
        ld e,l
        ret
; x, y (256 m; 64 km area), minutes (+0x80: only at night), radius (16 m)
sp_tab: db 58,22,0x80|10,50     ; 0: beach on the Sicilian coast (COPP party, Husky)
        db 162,106,3,25         ; 1: the airmen's dinghy

; ---------------------------------------------------------------------
; training (KIKÉPZÉS): the step logic is in code3 (src/train.asm); the tour
; of a view seen for the first time starts here, as it needs code2 (map_open)
tut_go: ld a,(tut_step)
        ld hl,tut_end
        cp (hl)
        ret nc
        call tour_check
        jp yc_tut_tick

; ---------------------------------------------------------------------

; ---------------------------------------------------------------------
; echo sounder (Type 758N): while on, one sample every 8 game seconds into
; echo_buf (seabed, own depth) and every 4th sample the water under the keel.
echo_tick:
        ld a,(echo_on)
        or a
        ret z
        ld a,(clk_sec)
        ld hl,echo_t
        cp (hl)
        ret z
        and 7
        ret nz
        ld a,(clk_sec)
        ld (hl),a
        ; noisy trace: the stylus wanders a metre or two
        ld a,(frame_cnt)
        and 3
        ld hl,floor_d
        add a,(hl)
        ld c,a
        ld a,(echo_pos)
        ld l,a
        ld h,0
        add hl,hl
        ld de,echo_buf
        add hl,de
        ld (hl),c
        inc hl
        ld a,(sub_depth+1)
        ld (hl),a
        ld a,(echo_pos)
        inc a
        and ECHO_N-1
        ld (echo_pos),a
        ld a,(echo_n)
        cp ECHO_N
        jr nc,.full
        inc a
        ld (echo_n),a
.full:  ld hl,echo_cnt
        ld a,(hl)
        inc (hl)
        and 3
        ret nz
        ld de,m_keel
        ld a,1
        call post_msg
        ld a,(sub_depth+1)
        ld c,a
        ld a,(floor_d)
        sub c
        jr nc,.p
        xor a
.p:     ld l,a
        ld h,0
        call pnum_a
        ld de,s_spm
        jp pstr
