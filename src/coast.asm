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
        ld b,6                  ; 6 x 6 cells round the nearest cell corner
.ry:    push bc
        ld a,(sub_x+1)
        call .c0
        ld (cd_cx),a
        ld b,6                  ; hold every cell within 2.6 km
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
        jp cd_harb
.c0:    add a,2                 ; first cell = (metres + 512) >> 10, minus 3
        rrca                    ; (5 x 5 round the boat's own cell missed a
        rrca                    ; shore 2.2 km away, Balázs 2026-12-21)
        and 63
        sub 3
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
        ld bc,2600
        call cd_at
        ret c                   ; too far or not in view
        push de
        ld hl,20862             ; half width: 512 m seen from d (pixels at X1)
        call div16
        call cd_zm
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
        call cd_zm
        ld a,l
        cp 34
        jr c,.h1
        ld a,34
.h1:    ld c,a                  ; rows, at least 2 (d < 2600)
        ld a,HORIZON
        sub c
        ld b,a
        ; a cell is two mounds, not a box (Balazs: the grey rectangle looked
        ; lame): each half as wide, the right one a quarter lower, so a coast
        ; gets an uneven skyline with sloping ends
        ld hl,(cd_w)
        srl h
        rr l
        ld (cd_w),hl
        ex de,hl
        ld hl,(cd_xc)
        push hl
        or a
        sbc hl,de
        ld (cd_xc),hl
        push bc
        call .mnd
        pop bc
        pop hl
        ld de,(cd_w)
        add hl,de
        ld (cd_xc),hl
        ld a,c
        srl a
        srl a
        ld e,a
        add a,b
        ld b,a
        ld a,c
        sub e
        ld c,a
        ; row half width = w - inset, inset 2C px at the top .. -2C at the
        ; waterline: the sides slope, neighbouring mounds merge into a ridge
.mnd:   ld a,c
        ld (cd_t),a
.row:   push bc
        ld a,c
        add a,a
        ld hl,cd_t
        sub (hl)
        ld e,a
        rla
        sbc a,a
        ld d,a
        ex de,hl
        add hl,hl
        ex de,hl                ; DE = inset (signed), 4 px per row
        ld hl,(cd_w)
        or a
        sbc hl,de
        bit 7,h
        jr nz,.sk
        ex de,hl                ; DE = half width of this row
        ld hl,(cd_xc)
        push hl
        add hl,de
        ex (sp),hl              ; x1 on the stack
        or a
        sbc hl,de
        ex de,hl                ; DE = x0
        pop hl                  ; HL = x1 (hline clips)
        ld a,2                  ; land grey, like the far silhouettes
        call hline
.sk:    pop bc
        inc b
        dec c
        jr nz,.row
        ret
.rel:   add a,a                 ; A = cell -> HL = cell centre - DE (m)
        add a,a
        add a,2
        ld h,a
        ld l,0
        or a
        sbc hl,de
        ret
cd_zm:  ld a,(zoom)
        or a
        ret z
        add hl,hl
        add hl,hl
        ret
; DE = dx, HL = dy (m), BC = range: C if out of range or out of view, else
; cd_d = distance, cd_xc = screen x, DE = d/8 (at least 30)
cd_at:
        push de
        push hl
        call approx_dist
        ld (cd_d),hl
        ld d,b
        ld e,c
        or a
        sbc hl,de
        pop hl
        pop de
        ccf
        ret c                   ; too far
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de               ; bearing relative to the view
        ld a,h
        add a,0x30
        cp 0x60
        ccf
        ret c                   ; not within +-67 degrees
        ld b,5                  ; X1: >> 5, X4: >> 3
        ld a,(zoom)
        or a
        jr z,.sh3
        ld b,3
.sh3:    sra h
        rr l
        djnz .sh3
        ld de,160
        add hl,de
        ld (cd_xc),hl
        ld hl,(cd_d)            ; d / 8, at least 30 (240 m)
        ld b,3
.s83:    srl h
        rr l
        djnz .s83
        ld a,l
        cp 30
        jr nc,.d13
        ld l,30
.d13:    ex de,hl
        or a
        ret

; Grand Harbour from the sea (Balazs: from 1 km the dock must be seen):
; a dark skyline of 16 m units around the harbour mark, within 4 km
cd_harb:
        ld hl,PORT_Y
        ld de,(sub_y)
        or a
        sbc hl,de
        push hl
        ld hl,PORT_X
        ld de,(sub_x)
        or a
        sbc hl,de
        ex de,hl
        pop hl
        ld bc,4000
        call cd_at
        ret c
        ld hl,666               ; 16 m seen from d
        call div16
        call cd_zm
        ld a,l
        ld (cd_t),a             ; u = pixels per unit
        ld b,24                 ; left end: 24 units left of the mark
        ld e,a
        ld d,0
        ld hl,(cd_xc)
.lf:    or a
        sbc hl,de
        djnz .lf
        ld (cd_xc),hl
        ld hl,hb_sky
.el:    ld a,(hl)               ; width (units), 0 = end
        or a
        ret z
        inc hl
        ld c,(hl)               ; height (8 m units)
        inc hl
        push hl
        push bc
        call .mu
        ld de,(cd_xc)
        ld (cd_w),de            ; x0
        add hl,de
        ld (cd_xc),hl           ; x1 = next x0
        pop bc
        ld a,c
        call .mu
        srl h
        rr l                    ; rows = h * u / 2
        ld a,h
        or a
        ld a,l
        jr z,.r1
        ld a,60
.r1:    cp 60
        jr c,.r2
        ld a,60
.r2:    ld c,a
        ld a,HORIZON
        sub c
        ld b,a
        ld de,(cd_w)
        ld hl,(cd_xc)
        ld a,1                  ; dark, like the raid smoke
        inc c
        dec c
        call nz,fill_box
        pop hl
        jr .el
.mu:    ld hl,0                 ; HL = A * u
        or a
        ret z
        ld b,a
        ld a,(cd_t)
        ld e,a
        ld d,0
.m:     add hl,de
        djnz .m
        ret
; (width, height): breakwater, lighthouse, harbour mouth, Fort St Elmo,
; Valletta houses, dome, houses, spire, houses, creek, dockyard cranes
hb_sky: db 6,1, 1,4, 5,0, 8,2, 5,4, 2,6, 4,4, 1,9, 6,3, 2,0, 1,7, 3,2, 1,7, 3,2, 0
        ASSERT high (cd_kt) == high (cd_kt+5)
cd_kt:  dw 1200, 2250, 3750      ; low land / hills / mountains: rows = K / (d/8)
cd_t:   db 0
cd_cx:  db 0
cd_cy:  db 0
cd_d:   dw 0
cd_xc:  dw 0
cd_w:   dw 0
