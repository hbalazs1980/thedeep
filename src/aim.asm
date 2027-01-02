; =====================================================================
;  Aiming aid (code3; SETTINGS: AIMING AID, aid_aim).  A simplified
;  torpedo director: for the visible enemy ship nearest to the middle of
;  the periscope / bridge view (within 5 km) it marks, with a small
;  triangle above the horizon, where to aim so that a 45-knot Mk VIII
;  meets the target:  sin(lead) = Vt / 45 * sin(course - bearing).
;  On normal and hard difficulty the estimate of the enemy's speed is a
;  little off (a fixed error per ship), as it was with real estimates.
;  Called from view_overlay (view2.asm) through yc_hl.
; =====================================================================
AIM_Y       equ HORIZON-15      ; top row of the triangle

aim_draw:                       ; (view_overlay calls gun_draw first)
        ld a,(aid_aim)
        or a
        ret z
        ld a,(title_mode)
        or a
        ret nz
        ld a,(cur_shape)
        cp 2                    ; VS_BINO: no mark in the binoculars
        ret z
        ld a,0xFF
        ld (aim_best),a
        ld a,(aim_sl)           ; C = the last target's slot counter (+0x80: locked)
        ld c,a
        ld ix,ships
        ld b,MAX_SHIPS
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n0
        push bc
        ld a,(ix+SH_SEEN)       ; 1 = in sight
        dec a
        jr nz,.n
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld a,TF_ALLY
        call ty_flag
        jr nz,.n
        ld a,(ix+SH_DIST+1)
        cp 5000/256+1
        jr nc,.n
        ld a,(ix+SH_BRG+1)
        ld hl,view_brg+1
        sub (hl)
        jp p,.p
        neg
.p:     cp 21                   ; within ~28 degrees of the view centre
        jr nc,.n
        inc a                   ; 1..21: only the locked ship may count 0 (one
        ld e,a                  ; dead ahead took the mark back from O's choice)
        ld d,0x80               ; D: bit 7 = locked (C bit 7: last one locked)
        KEYHIT K_O              ; O: the next ship in slot order after the
        jr z,.ns                ; last one, round, and it stays locked while
        ld a,c                  ; it is in the window (Balázs 2026-12-21
        and 0x7F                ; "billentyűvel is lehessen váltani")
        sub b
        dec a
        and 0x7F                ; the last one itself: 7F, when she is alone
        jr .np
.ns:    ld a,c                  ; the last target counts at half its angle,
        and 0x7F                ; so the mark stays on one ship and does not
        cp b                    ; hop between two of a convoy (Balázs
        ld a,e                  ; 2026-12-21 "ugrál a célzó")
        jr nz,.nl
        bit 7,c
        jr z,.h
        xor a                   ; locked by O: always this one
        jr .np
.h:     srl a
.nl:    ld d,0
.np:
        ld hl,aim_best
        cp (hl)
        jr nc,.n
        ld (hl),a
        ld (aim_ix),ix
        ld a,b
        or d
        ld (aim_sl),a
.n:     pop bc
.n0:    ld de,SH_SIZE
        add ix,de
        djnz .l
        ld a,(aim_best)
        inc a
        ret z
        ld a,(gs_on)            ; no mark in the gun / Lewis sights: no torpedo
        or a                    ; from there (Balázs 2026-12-22); gs_draw prints
        ret nz                  ; the range of the ship picked here
        ld ix,(aim_ix)
        ; lead (1/65536 turns) = Vt * sin(course - bearing) * 117 / 64
        ld a,(ix+SH_HEAD)
        sub (ix+SH_BRG+1)
        call sin_a
        push af                 ; sign of the lead
        bit 7,a
        jr z,.ps
        neg
.ps:    ld e,(ix+SH_SPD)        ; speed 8.8 x |sin|, then x 117 / 64 on the
        ld d,(ix+SH_SPD+1)      ; whole part: with whole knots the mark
        call mul16x8            ; jumped 1/7 of the lead when a ship slowed
        ld e,h                  ; from 7.0 to 6.9 knots (Balázs 2026-12-21
        ld d,c                  ; "ugrál a célzó")
        ld a,117
        call mul16x8            ; C:HL
        ld b,6
.sh:    srl c
        rr h
        rr l
        djnz .sh
        pop af
        bit 7,a
        jr z,.pos
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
.pos:   ; estimate error: (-1..2) x difficulty x 0.7 degrees, fixed per ship
        ld a,(difficulty)
        or a
        jr z,.ne
        ld b,a
        ld a,ixl
        rrca
        rrca
        rrca
        xor ixl
        and 3
        dec a
        dec b
        jr z,.em
        add a,a                 ; normal: x1, hard: x2
.em:    ld d,a
        ld e,0
        sra d
        rr e                    ; DE = err * 128 (0.7 degrees)
        add hl,de
.ne:    push hl
        call sb_brg             ; as she is drawn (convrep.asm)
        pop de
        add hl,de               ; aim bearing
        ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.z
        ld b,3
.z:     sra h
        rr l
        djnz .z
        ld de,160
        add hl,de               ; x
        bit 7,h
        ret nz
        ld de,-4
        add hl,de
        ret nc                  ; x < 4
        ld (aim_x),hl           ; x - 4
        ld de,-312
        add hl,de
        ret c
        ; triangle pointing down: 9, 7, 5, 3, 1 pixels wide
        ld bc,AIM_Y*256+9
.tr:    push bc
        ld hl,(aim_x)
        ex de,hl
        ld l,c
        ld h,0
        add hl,de
        call aim_pen
        call hline
        ld hl,(aim_x)
        inc hl
        ld (aim_x),hl
        pop bc
        inc b
        dec c
        dec c
        jp p,.tr
        ret
aim_best:   db 0
aim_ix:     dw 0
aim_sl:     db 0
aim_x:      dw 0
; Grand Harbour skyline from seaward (coast.asm cd_harb, Balázs 2026-12-21:
; "a dokk nem lehetne élethűbb?"): one byte per block, (height in 4 m) << 3
; | (width in 16 m) - 1, left to right: Fort Ricasoli, its breakwater light,
; the harbour mouth with Fort St Angelo inside, St Elmo light, Fort St Elmo,
; Valletta on its bastions with the Carmelite dome, St Paul's spire and St
; John's two towers, Floriana, a dockyard crane
hb_sky: db 9,18,27,32,27,33,16,10,24,48,16,1,24,41,56,64,56,41,24,1,16,56,9,16,25,35,48,33,40,49,64,73
        db 80,73,88,104,120,128,120,104,81,88,81,96,112,160,112,81,72,81,112,120,89,120,112,73,65,42,32,41,1,25,80,0
