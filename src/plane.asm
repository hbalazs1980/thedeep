; ---------------------------------------------------------------------
; enemy aircraft in the picture (code3, resident; called from code2
; draw_plane through yc_hl, only in the game: its tables and variables are
; in the air.asm overlay)
; ---------------------------------------------------------------------
; the plane in the bridge / binocular / periscope picture: a dark
; silhouette, as wide as the real span looks from here, in the outline of
; its type seen nose on; then the bombs and smoke over the harbour
; dp3 moved to air.asm (airc) 2026-12-17 for room

; ---- drawing helpers for plane.asm (resident code3)
; A = (pl_w * C) / 16
pl_mul: ld a,(pl_w)
        ld e,a
        ld d,0
        ld hl,0
        inc c
.m:     dec c
        jr z,.d
        add hl,de
        jr .m
.d:     srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
        ret
pl_sub: push de                 ; HL -= A (DE, A kept)
        ld e,a
        ld d,0
        or a
        sbc hl,de
        pop de
        ret
pl_add: push de                 ; HL += A
        ld e,a
        ld d,0
        add hl,de
        pop de
        ret
; row B: a bar pl_x +- A in colour 1
pl_bar: ld hl,(pl_x)
        call pl_sub
        ex de,hl
        ld hl,(pl_x)
        call pl_add
        inc hl
        ld a,(pl_col)
        jp pl_hl                ; K rows high (air.asm dp3)

; a dark plume on the horizon: HL = x centre, C = height; narrow at the
; ground, widening upwards (half width a quarter of the height left),
; ragged, leaning east with the wind
hb_col: ld a,HB_COL
        ld (pl_col),a
        ld (pl_hl+1),a          ; HB_COL = 1: plume rows 1 pixel high
        ld a,HORIZON
        sub c
        ld b,a
.r:     push bc
        push hl
        ld a,c
        rra
        rra
        rra
        and 31
        ld e,a
        ld d,0
        add hl,de               ; lean
        ld (pl_x),hl
        call rnd
        and 1
        ld e,a
        ld a,c
        srl a
        srl a
        add a,e
        inc a
        call pl_bar
        pop hl
        pop bc
        inc b
        dec c
        jr nz,.r
        ret

; a bar of the plane's outline: hline, but K rows high (dp3 sets K)
pl_hl:  ld c,1
        ld a,1                  ; colour 1 (pl_col is always 1)
        jp fill_box

pl_out: db 0                    ; (from air.asm, room)

; ---- aircraft tables by type (moved from the airc overlay 2026-12-21 for
; the bigger outlines; read only while code3 is mapped)
ar_msgs:    dw y_apl0, y_apl1, y_apl2, y_apl3
ar_spds:    db 70, 105, 125, 95         ; m per game second (250/380/450/340 km/h)
ar_dmgb:    db 4, 6, 9, 12              ; bomb damage % = this + 0..15
ar_hitc:    db 77, 102, 115, 140        ; hit chance on a friendly ship (/256)
ar_span:    dw 541, 431, 409, 281       ; half span px at X1 * 8 (26.5/21.2/20.1/13.8 m)
