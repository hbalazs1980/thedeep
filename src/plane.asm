; ---------------------------------------------------------------------
; enemy aircraft in the picture (code3, resident; called from code2
; draw_plane through yc_hl, only in the game: its tables and variables are
; in the air.asm overlay)
; ---------------------------------------------------------------------
; the plane in the bridge / binocular / periscope picture: a dark
; silhouette, as wide as the real span looks from here, in the outline of
; its type seen nose on; then the bombs and smoke over the harbour
dp3:
        call hb_draw
        ld a,1
        ld (pl_col),a
        ld a,(pa_st)
        or a
        ret z
        ld hl,(pa_dist)
        ld de,(cur_vis)
        or a
        sbc hl,de
        ret nc
        ld a,(pa_brg)           ; relative bearing (16 bit)
        ld h,a
        ld l,0
        ld de,(view_brg)
        or a
        sbc hl,de
        push hl                 ; x = 160 + rel/42 (x1) or rel/10 (x4)
        call abs_hl
        ld de,42
        ld a,(zoom)
        or a
        jr z,.z
        ld de,10
.z:     call div16
        ld de,170
        push hl
        or a
        sbc hl,de
        pop hl
        pop de
        ret nc                  ; outside the picture
        bit 7,d
        jr z,.r
        call neg_hl
.r:     ld de,160
        add hl,de
        ld (pl_x),hl
        ld hl,(pa_dist)         ; height above the horizon: grows closer
        ld de,250
        call div16
        ld a,l
        cp 40
        jr c,.y
        ld a,40
.y:     ld b,a
        ld a,(pa_alt)
        cp 60
        jr nc,.al
        ld c,a                  ; falling: below the normal height
        ld a,60
        sub c
        srl a
        add a,b
        ld b,a
.al:    ld a,HORIZON-4-40
        add a,b
        ld (pl_y),a
        ld hl,(pa_dist)         ; DE = d/8 + 1
        ld b,3
.d8:    srl h
        rr l
        djnz .d8
        inc hl
        ex de,hl
        ld a,(pa_typ)           ; half span in pixels at X1 = span*163/d
        add a,a
        ld c,a
        ld b,0
        ld hl,ar_span
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(zoom)
        or a
        jr z,.zs
        add hl,hl
        add hl,hl
.zs:    call div16
        ld a,h
        or a
        ld a,l
        jr z,.s3
        ld a,255                ; very close: it fills the view
.s3:    ld (pl_w),a
        ld a,(pa_typ)           ; the rows of its outline
        add a,a
        add a,a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,ar_shape          ; 16 bytes per type
        add hl,de
.row:   ld a,(hl)
        cp 0x80
        ret z
        inc hl
        push hl
        ld hl,pl_y
        add a,(hl)
        ld b,a                  ; the row
        pop hl
        ld c,(hl)               ; inner (eighths of the half span)
        inc hl
        push hl
        call pl_mul
        ld (pl_in),a
        pop hl
        ld c,(hl)               ; outer
        inc hl
        push hl
        call pl_mul
        ld (pl_out),a
        ld a,(pl_in)
        or a
        ld a,(pl_out)
        jr nz,.two
        call pl_bar             ; one bar x-o .. x+o
        jr .nx
.two:   ld hl,(pl_x)            ; two bars: x-o .. x-i and x+i .. x+o
        call pl_sub
        ex de,hl
        ld hl,(pl_x)
        ld a,(pl_in)
        call pl_sub
        inc hl
        push bc
        ld a,1
        call hline
        pop bc
        ld hl,(pl_x)
        ld a,(pl_in)
        call pl_add
        ex de,hl
        ld hl,(pl_x)
        ld a,(pl_out)
        call pl_add
        inc hl
        ld a,1
        call hline
.nx:    pop hl
        jr .row

; ---- drawing helpers for plane.asm (resident code3)
; A = (pl_w * C) / 8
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
        jp hline

; a dark plume on the horizon: HL = x centre, C = height; narrow at the
; ground, widening upwards (half width a quarter of the height left),
; ragged, leaning east with the wind
hb_col: ld a,HB_COL
        ld (pl_col),a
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


