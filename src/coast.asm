; ---------------------------------------------------------------------
; near coast (code3; land.asm draw_land jumps here through yc_hl after the
; far silhouettes): every land cell (1 km, land_map) within 2.6 km is drawn
; as a dark block on the horizon, as wide as the cell looks from here and
; taller the closer it is, so a coast ahead is seen before the boat runs
; onto it (Balázs ran aground on a coast the views did not show).
; ---------------------------------------------------------------------
coast_draw:
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(sub_y+1)
        call .c0
        ld (cd_cy),a
        ld b,5
.ry:    push bc
        ld a,(sub_x+1)
        call .c0
        ld (cd_cx),a
        ld b,5
.rx:    push bc
        call cd_cell
        ld hl,cd_cx
        inc (hl)
        pop bc
        djnz .rx
        ld hl,cd_cy
        inc (hl)
        pop bc
        djnz .ry
        ret
.c0:    rrca                    ; cell = metres >> 10, minus 2
        rrca
        and 63
        sub 2
        ret

cd_cell:
        ld a,(cd_cx)
        cp 64
        ret nc                  ; off the map (also -1, -2)
        ld c,a
        ld a,(cd_cy)
        cp 64
        ret nc
        ld l,a                  ; land_map is code2 data: read it via page 3
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,c
        srl a
        srl a
        ld e,a
        ld d,0
        add hl,de
        ld de,land_map+0x4000
        add hl,de
        di
        ld a,(seg_x)
        out (0xB3),a
        ld b,(hl)
        ld a,(cur_p3)
        out (0xB3),a
        ei
        ld a,c
        and 3
        ld c,a
        ld a,b
        jr z,.m
.r:     rrca
        rrca
        dec c
        jr nz,.r
.m:     and 3
        ret z                   ; sea
        ld (cd_t),a             ; 1 low land, 2 hills, 3 mountains
        ; centre of the cell relative to the boat
        ld a,(cd_cy)
        ld de,(sub_y)
        call .rel
        push hl
        ld a,(cd_cx)
        ld de,(sub_x)
        call .rel
        ex de,hl                ; DE = dx
        pop hl                  ; HL = dy
        push de
        push hl
        call approx_dist
        ld (cd_d),hl
        ld de,2600
        or a
        sbc hl,de
        pop hl
        pop de
        ret nc                  ; too far
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de               ; bearing relative to the view
        ld a,h
        add a,0x30
        cp 0x60
        ret nc                  ; not within +-67 degrees
        ld b,5                  ; X1: >> 5, X4: >> 3
        ld a,(zoom)
        or a
        jr z,.sh
        ld b,3
.sh:    sra h
        rr l
        djnz .sh
        ld de,160
        add hl,de
        ld (cd_xc),hl
        ld hl,(cd_d)            ; d / 8, at least 30 (240 m)
        ld b,3
.s8:    srl h
        rr l
        djnz .s8
        ld a,l
        cp 30
        jr nc,.d1
        ld l,30
.d1:    ex de,hl
        push de
        ld hl,20862             ; half width: 512 m seen from d (pixels at X1)
        call div16
        call .zm
        ld (cd_w),hl
        pop de
        ld a,(cd_t)             ; height by terrain (Balázs: the coast grows as we close it)
        add a,a
        add a,low cd_kt-2
        ld l,a
        ld h,high cd_kt
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        call div16
        call .zm
        ld a,l
        cp 34
        jr c,.h1
        ld a,34
.h1:    ld c,a                  ; at least 2 (d < 2600)
        ld a,HORIZON
        sub c
        ld b,a
        ld hl,(cd_xc)           ; x0 = xc - w, at least 0
        ld de,(cd_w)
        or a
        sbc hl,de
        jr nc,.x0
        ld hl,0
.x0:    push hl
        ld hl,(cd_xc)           ; x1 = xc + w, at most 320
        add hl,de
        ld de,320
        or a
        sbc hl,de
        jr c,.x1
        ld hl,0
.x1:    add hl,de
        pop de
        or a
        sbc hl,de
        ret c
        ret z                   ; nothing on screen
        add hl,de
        ld a,2                  ; land grey, like the far silhouettes (black read as a wall)
        jp fill_box
.rel:   add a,a                 ; A = cell -> HL = cell centre - DE (m)
        add a,a
        add a,2
        ld h,a
        ld l,0
        or a
        sbc hl,de
        ret
.zm:    ld a,(zoom)
        or a
        ret z
        add hl,hl
        add hl,hl
        ret
        ASSERT high (cd_kt) == high (cd_kt+5)
cd_kt:  dw 1200, 2250, 3750      ; low land / hills / mountains: rows = K / (d/8)
cd_t:   db 0
cd_cx:  db 0
cd_cy:  db 0
cd_d:   dw 0
cd_xc:  dw 0
cd_w:   dw 0
