; =====================================================================
;  The patrol's route and events for the replay (src/replay.asm), the
;  mission code of random missions (BUILD 295, Balázs 2026-12-24: "Mind a
;  4-et kérem").  Page 0/1: called from code2, code3 and overlays.
;  Data: vars.asm rt_* (saved with the game).
; =====================================================================
TE_TORP     equ 0           ; torpedo fired        (merged within a point)
TE_MER      equ 1           ; merchant sunk by us
TE_WAR      equ 2           ; warship sunk by us
TE_AIR      equ 3           ; aircraft shot down
TE_DMG      equ 4           ; damage taken         (merged within a point)
TE_DONE     equ 5           ; main task done
TE_BON      equ 6           ; bonus task done
TE_N        equ 7

; the weather changes (src/wxch.asm)
wx_go:  push hl
        ld hl,wc_entry
        push af
        ld a,D_WXC
        jp ov_go

; events.  Keep IX, IY.
ev_dmg:                         ; ships.asm add_damage: keeps AF, BC
        ld hl,alarm_t
        ld (hl),ALARM_T
        push af
        push bc
        ld a,TE_DMG
        call rt_own
        pop bc
        pop af
        ret
ev_air: ld hl,air_k
        inc (hl)
        ld a,TE_AIR
; A = event, at our own place
rt_own: ld de,(sub_x)
        ld hl,(sub_y)
        ld e,h
; A = event, D, E = x, y (256 m)
rt_add: ld c,a
        ld a,(game_mode)
        or a
        ret z
        ld a,(rt_en)
        cp RT_EV
        ret nc
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        push de
        ld de,rt_ev-4
        add hl,de               ; the last event (0xFF, .. before the first)
        pop de
        ld a,c
        and 3
        jr nz,.new
        ld a,(rt_en)            ; torpedoes and damage leave room for the rest
        cp RT_EV-6
        ret nc
        ld a,(rt_n)
        cp (hl)
        jr nz,.new
        inc hl
        ld a,(hl)
        dec hl
        cp c
        ret z
.new:   inc hl
        inc hl
        inc hl
        inc hl
        ld a,(rt_n)
        ld (hl),a
        inc hl
        ld (hl),c
        inc hl
        ld (hl),d
        inc hl
        ld (hl),e
        ld hl,rt_en
        inc (hl)
        ret
