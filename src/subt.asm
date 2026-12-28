; =====================================================================
;  subt: in-game overlay in SEG_VA (page 3 WIN+0x3A00 .. 0x3BFF) where the
;  full-screen pages have their LPT (NICK_PLPT): panel_init loads it again
;  (DAT entry subt) when a page has closed.  Run through allies.asm zq_hl
;  (page 2 = code2, page 3 = SEG_VA); view2.asm tw_wake does the drawing.
;  The bubble wake of a torpedo (Balázs 2026-12-29: "a torpedo nezhetne ki
;  jobban. Jelenleg csak egy feher vizszintes csik."; he chose the narrow one,
;  "A", without a bar at its tip).
; =====================================================================
TW_LEN  equ 432                 ; length of the wake (m): 19 seconds at 45 knots

; IX = torpedo -> tw_n = pieces of its wake (0: nothing to see), and the numbers
; for view2.asm tw_wake
tw_geo: call obj_delta
        ld (tw_dx),de
        ld (tw_dy),hl
        call tw_pt
        ret c
        ld (tw_x),hl
        ld hl,(tw_pd)
        ld (tw_d),hl
        ld hl,(tw_x)
        ld (tw_y),a
        ld (tw_wake.y+1),a
        ld (tw_wake.x+1),hl
        ; back along its track: the way it has run, TW_LEN at most
        ld hl,4570
        ld e,(ix+9)
        ld d,(ix+10)
        or a
        sbc hl,de
        jr nc,.r0               ; (an enemy's starts with a little more)
        ld hl,0
.r0:    ld de,TW_LEN
        or a
        sbc hl,de
        add hl,de
        jr c,.r1
        ex de,hl
.r1:    call .len
        jr nc,.ok               ; all of it is in front of us
        ld hl,(tw_d)            ; no: up to 42 m from us (rows 120..
        ld de,-42               ; belong to the bridge screen)
        add hl,de
        ld a,(zoom)
        or a
        jr z,.r2
        add hl,hl
        add hl,hl
.r2:    ld de,(tw_a)            ; (never more than before)
        or a
        sbc hl,de
        jr nc,.r3
        add hl,de
        call .len
        jr nc,.ok
.r3:    ld b,5                  ; it runs across: as much as is (halves ..)
.h:     ld hl,tw_try.sx+2
        sra (hl)
        dec hl
        rr (hl)
        ld hl,tw_try.sy+2
        sra (hl)
        dec hl
        rr (hl)
        push bc
        call tw_try
        pop bc
        djnz .h
        ld de,0
        ld (tw_a),de
.ok:    ; pieces: 1-3 rows or 8-16 pixels each
        ld a,(tw_ye)
        ld hl,tw_y
        sub (hl)
        ld d,a
        ld e,0                  ; DE = rows (8.8), signed
        ld hl,(tw_xe)
        ld bc,(tw_x)
        or a
        sbc hl,bc               ; HL = pixels x 8, signed
        ld b,1
        jr .d                   ; (two at least: tw_wake looks at every other)
.n:     ld a,l                  ; -128 .. 127?
        add a,a
        ld a,h
        adc a,0
        jr nz,.d
        ld a,d                  ; and -3 .. 2 rows?
        add a,3
        cp 6
        jr c,.e
.d:     bit 6,b                 ; no: twice as many pieces, 64 at most
        jr nz,.e
        sla b
        sra h
        rr l
        sra d
        rr e
        jr .n
.e:     ld (tw_wake.yi+1),de
        ld (tw_wake.xi+1),hl
        ld a,b
        ld (tw_n),a
        add hl,hl               ; wide steps: longer pieces
        add hl,hl
        add hl,hl
        ld a,h
        or a
        jp p,.hs
        neg
.hs:    ld (tw_ln.w1+1),a
        inc a
        ld (tw_ln.w2+1),a
        ld hl,(tw_a)            ; metres of the wake x 64 / pieces
        DUP 6
        add hl,hl
        EDUP
.ai:    srl b
        jr c,.a1
        srl h
        rr l
        jr .ai
.a1:    ld (tw_wake.ai+1),hl
        ld hl,0
        ld (tw_wake.a+1),hl
        call col_grey           ; land.asm: foam white, its edge grey; at night
        ld a,3                  ; all grey
        jr nc,.day
        dec a
.day:   ld (tw_wake.core+1),a
        ld a,(zoom)             ; the unit of tw_dist: 16 or 64 m -> 4 m
        or a
        ld hl,0
        jr z,.z1
        ld hl,0x8787            ; add a,a twice
.z1:    ld (tw_wake.z4),hl
        ld a,(ix+9)             ; the foam changes as it runs on
        rrca
        rrca
        and 0x3E
        ld (tw_wake.r+1),a
        ld a,(tw_y)
        call tw_dist
        ld (tw_wake.dh+1),a
        jp tw_box               ; twfb.asm
; a wake of HL m -> carry: its end cannot be seen
.len:   ld (tw_a),hl
        push hl
        push hl
        ld a,(ix+8)
        call sin_a
        pop hl
        call mulsin
        call neg_hl
        ld (tw_try.sx+1),hl
        ld a,(ix+8)
        call cos_a
        pop hl
        call mulsin
        ld (tw_try.sy+1),hl
        ld hl,(tw_x)
        ld (tw_xe),hl
        ld a,(tw_y)
        ld (tw_ye),a
        jp tw_try

; one more step from (tw_dx, tw_dy); kept if that point can be seen
tw_try: ld hl,(tw_dx)
.sx:    ld de,0
        add hl,de
        push hl
        ex de,hl
        ld hl,(tw_dy)
.sy:    ld bc,0
        add hl,bc
        push hl
        call tw_pt
        pop de
        pop bc
        ret c
        ld (tw_xe),hl
        ld (tw_ye),a
        ld (tw_dy),de
        ld (tw_dx),bc
        ret

; a point of the water (DE, HL) m from us -> HL = x (13.3), A = row; carry:
; beside or behind us, or nearer than 39 m
tw_pt:  push de
        push hl
        call approx_dist
        ld a,(zoom)
        or a
        jr z,.z1
        srl h                   ; X4
        rr l
        srl h
        rr l
.z1:    ld (tw_pd),hl
        ex de,hl
        ld hl,38
        or a
        sbc hl,de
        jr c,.far
        pop hl
        pop de
        scf
        ret
.far:   ld hl,2400
        call div16
        ld a,l
        add a,HORIZON+1
        pop hl
        pop de
        push af
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de
        pop de                  ; D = row
        ld a,h
        add a,0x38
        cp 0x70                 ; within 79 degrees of the middle
        ccf
        ret c
        ld b,2                  ; X1: 2048 pixels a circle
        ld a,(zoom)
        or a
        jr z,.s
        ld b,0                  ; X4: 8192
        jr .s1
.s:     sra h
        rr l
        djnz .s
.s1:    ld bc,160*8
        add hl,bc
        ld a,d
        or a
        ret
tw_dx:  dw 0
tw_dy:  dw 0
tw_xe:  dw 0
tw_ye:  db 0
tw_x:   dw 0
tw_y:   db 0
tw_a:   dw 0
tw_d:   dw 0
tw_pd:  dw 0
