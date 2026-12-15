; =====================================================================
;  math helpers
; =====================================================================

; DE * A -> C:HL (unsigned 24-bit)
mul16x8:
        ld hl,0
        ld c,l
        or a
        ret z
        ld b,8
        ; skip leading zero bits (small multipliers are common)
.z:     dec b
        add a,a
        jr nc,.z
        ld h,d          ; top set bit: HL = DE
        ld l,e
        inc b
        jr .n
.l:     add hl,hl
        rl c
        add a,a
        jr nc,.n
        add hl,de
        jr nc,.n
        inc c
.n:     djnz .l
        ret

; HL = (HL * A) >> 8   (unsigned, A 0..255)
mulfrac:
        ex de,hl
        call mul16x8
        ld l,h
        ld h,c
        ret

; HL = signed((HL * A_signed) >> 7), HL unsigned magnitude
mulsin:
        or a
        jp p,.pos
        neg
        ex de,hl
        call mul16x8
        add hl,hl
        rl c
        ld l,h
        ld h,c
        jp neg_hl
.pos:   ex de,hl
        call mul16x8
        add hl,hl
        rl c
        ld l,h
        ld h,c
        ret

neg_hl:
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret

; HL = HL - DE (dsub) or HL - BC (dsub_bc) for map coordinates (metres 0..64000):
; a difference beyond +-32767 is clamped to +-32767, so distances stay large and
; bearings keep their direction (the patrol area is 64 km since 2026-12)
dsub_bc:
        or a
        sbc hl,bc
        jr dsub.chk
dsub:   or a
        sbc hl,de
.chk:   jr c,.neg               ; the inputs are UNSIGNED: the borrow is the sign,
        bit 7,h                 ; the 17-bit difference must fit in 16 signed bits
        ret z
        ld hl,0x7FFF
        ret
.neg:   bit 7,h
        ret nz
        ld hl,0x8001
        ret

; HL = |HL|
abs_hl:
        bit 7,h
        ret z
        jr neg_hl

; HL / DE -> HL (unsigned), DE <> 0.  remainder in DE? (not kept)
div16:
        ld a,h
        ld c,l
        ld hl,0
        ld b,16
.l:     sla c
        rla
        adc hl,hl
        sbc hl,de
        jr nc,.s
        add hl,de
        jr .n
.s:     inc c
.n:     djnz .l
        ld h,a
        ld l,c
        ret

; HL = min, DE = max (min <= max, max > 0) -> A = min*256/max (clamped 255)
div_frac:
        ld b,8
        ld c,0
.l:     add hl,hl
        jr c,.one
        or a
        sbc hl,de
        jr nc,.ones
        add hl,de
        or a
        rl c
        djnz .l
        ld a,c
        ret
.one:   or a
        sbc hl,de
.ones:  scf
        rl c
        djnz .l
        ld a,c
        ret

; atan2: DE = dx (east +), HL = dy (south +), signed -> HL = bearing16 (0 = north, clockwise)
atan2:
        ld a,d
        ld (at_sx),a
        ld a,h
        ld (at_sy),a
        call abs_hl
        ex de,hl
        call abs_hl             ; HL = |dx|, DE = |dy|
        ld a,h
        or l
        or d
        or e
        jr nz,.nz
        ld hl,0
        ret
.nz:    ; theta = angle from north axis toward east within quadrant
        or a
        sbc hl,de
        add hl,de
        jr nc,.xbig             ; |dx| >= |dy|
        ; |dx| < |dy|: theta = atan(|dx|/|dy|)
        call div_frac           ; HL=min=|dx|, DE=max=|dy|
        call .tbl
        jr .quad
.xbig:  ; theta = 16384 - atan(|dy|/|dx|)
        ex de,hl
        call div_frac
        call .tbl
        ex de,hl
        ld hl,16384
        or a
        sbc hl,de
.quad:  ; HL = theta
        ld a,(at_sy)
        bit 7,a
        jr nz,.north
        ; south half: 32768 -/+ theta
        ex de,hl
        ld hl,32768
        ld a,(at_sx)
        bit 7,a
        jr nz,.sw
        or a
        sbc hl,de               ; SE: 180 - theta
        ret
.sw:    add hl,de               ; SW: 180 + theta
        ret
.north: ld a,(at_sx)
        bit 7,a
        ret z                   ; NE: theta
        jp neg_hl               ; NW: 360 - theta
.tbl:   ld l,a
        ld h,0
        add hl,hl
        ld de,tbl_atan
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret

; approx distance: DE = dx, HL = dy (signed) -> HL = dist (max + 3/8 min)
approx_dist:
        call abs_hl
        ex de,hl
        call abs_hl
        ; HL=|dx| DE=|dy|
        or a
        sbc hl,de
        add hl,de
        jr nc,.ok               ; HL >= DE
        ex de,hl
.ok:    ; HL = max, DE = min
        srl d
        rr e
        srl d
        rr e                    ; min/4
        add hl,de
        srl d
        rr e                    ; min/8
        add hl,de
        ret

; A = sin(A) signed
sin_a:
        ld h,high tbl_sin
        ld l,a
        ld a,(hl)
        ret
cos_a:
        add a,64
        jr sin_a

; move object: IX -> struct with x24 at +2..+4, y24 at +5..+7
; A = heading byte, HL = distance (8.8 metres, unsigned)
move_obj:
        ld (mv_h),a
        ld (mv_d),hl
        call sin_a
        ld hl,(mv_d)
        call mulsin             ; HL = dx (8.8 signed)
        ld a,h
        rla
        sbc a,a
        ld c,a
        ld a,l
        add a,(ix+2)
        ld (ix+2),a
        ld a,h
        adc a,(ix+3)
        ld (ix+3),a
        ld a,c
        adc a,(ix+4)
        ld (ix+4),a
        ; y: -cos
        ld a,(mv_h)
        call cos_a
        neg
        ld hl,(mv_d)
        call mulsin
        ld a,h
        rla
        sbc a,a
        ld c,a
        ld a,l
        add a,(ix+5)
        ld (ix+5),a
        ld a,h
        adc a,(ix+6)
        ld (ix+6),a
        ld a,c
        adc a,(ix+7)
        ld (ix+7),a
        ret
