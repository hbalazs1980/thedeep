; =====================================================================
;  subu: in-game overlay in SEG_VA between the status line and the message
;  row (page 3 WIN+0x2B20 .. 0x2BFF).  video_init clears it, panel_init loads
;  it again (DAT entry subu); the TAB chart leaves it alone.  Run through
;  allies.asm zq_hl (page 2 = code2, page 3 = SEG_VA).
;  In harbour (moved from sim.asm 2026-12-29: the wakes of the torpedoes
;  needed room outside the video memory, where code runs much slower).
; =====================================================================
dock_check:
        ld a,(sub_depth+1)
        cp SURF_D+1
        jp nc,.no
        ld hl,(sub_spd)
        call abs_hl
        ld a,h
        or a
        jp nz,.no
        ld hl,(sub_x)
        ld de,PORT_X
        call dsub
        push hl
        ld hl,(sub_y)
        ld de,PORT_Y
        call dsub
        pop de
        call approx_dist
        ld de,900
        or a
        sbc hl,de
        jp nc,.no
        ; docked: resupply
        ld a,(docked)
        or a
        jr nz,.sup
        ld a,1
        ld (docked),a
        ld de,m_dock
        call dock_msg           ; convrep.asm: also ends the mission at once
.sup:   ld hl,(fuel)
        ld de,500
        add hl,de
        jr nc,.f
        ld hl,0xFFFF
.f:     ld (fuel),hl
        ld hl,(battery)
        ld de,500
        add hl,de
        jr nc,.b
        ld hl,0xFFFF
.b:     ld (battery),hl
        ld a,(air)
        add a,4
        jr nc,.a
        ld a,255
.a:     ld (air),a
        ; repairs: every section +1% per REP_SEC game seconds, all at once
        ld a,(damage)
        or a
        jr z,.d
        ld hl,(rep_t)
        inc hl
        ld (rep_t),hl
        ld de,REP_SEC
        or a
        sbc hl,de
        jr c,.d
        ld (rep_t),hl
        ld hl,sec_cond
        ld b,6
.r:     ld a,(hl)
        cp 100
        jr nc,.rn
        inc (hl)
.rn:    inc hl
        djnz .r
        call dmg_recalc
.d:     ld a,8
        ld (reserve),a
        ld hl,tubes
        ld b,4
.t:     ld (hl),255
        inc hl
        djnz .t
        ; finished?
        ld a,(docked)
        cp 2
        ret z
        ld a,(fuel+1)
        cp 255
        ret nz
        ld a,(battery+1)
        cp 255
        ret nz
        ld a,(damage)
        or a
        ret nz
        ld a,2
        ld (docked),a
        ld de,m_docked
        ld a,1
        jp post_msg
.no:    xor a
        ld (docked),a
        ret
