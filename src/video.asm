; =====================================================================
;  video: LPT setup, buffer management, primitives
; =====================================================================

        ASSERT low (NICK_LPT>>4) == 0
video_init:
        ld a,SEG_VA             ; FC up to the message row: 0x2F20.. holds the
        ld bc,0x2F1F            ; overlay subr, 0x3950.. subq (DAT); the LPT
                                ; in between is rebuilt below
        call clear_seg.g2
        ld a,SEG_PN
        call clear_seg
        ld a,SEG_VB             ; view B only: 0x2800-0x2FFF and above the
        ld bc,0x27FF            ; LPT hold the in-game overlay subc (DAT)
        call clear_seg.g2
        ; LPT for buffer A (FC) and buffer B (FE, LD1 +0x8000)
        MAPSEG SEG_VB
        ld c,0x80
        call build_lpt
        MAPSEG SEG_VA
        ld c,0
        call build_lpt
        xor a
        ld (cur_shape),a
        ld a,BORDER_COL
        ld (border_col),a
        ld a,1
        ld (back_buf),a         ; A shown, draw into B
        call lpt_soft
; screen switch (video_init, also when a page closes; scr_lpt): clear_seg or
; the rebuild has just changed the LPT on show, so Nick must restart at once
lpt_restart:
        and 0x3F
        out (0x83),a
        or 0x40
        out (0x83),a
        or 0xC0
        out (0x83),a
        ret

; build the LPT in the mapped segment; C = 0x00 / 0x80 added to view LD1
build_lpt:
        ld a,c
        ld (bl_or),a
        ld hl,lpt_head
        ld de,WIN+(NICK_LPT&0x3FFF)
        ld bc,16
        ldir
        xor a
        ld hl,0                 ; y*80
        ld ix,lpt_vplm
.vl:    push af
        ld a,0xFF
        ld (de),a               ; 1 line
        inc de
        ld a,LPT_MB
        ld (de),a
        inc de
        ld a,(ix+0)
        ld (de),a               ; LM
        inc de
        ld b,a
        ld a,2*LPT_LM0+40
        sub b
        ld (de),a               ; RM
        inc de
        ld a,b
        sub LPT_LM0
        add a,a
        push hl
        add a,l
        ld l,a
        jr nc,.nc
        inc h
.nc:    ld a,l
        ld (de),a               ; LD1 low
        inc de
        ld a,(bl_or)
        or h
        ld (de),a               ; LD1 high
        inc de
        pop hl
        ld bc,80
        add hl,bc
        xor a
        ld b,10
.z:     ld (de),a               ; LD2 + palette
        inc de
        djnz .z
        inc ix
        pop af
        inc a
        cp LPT_NVIEW
        jr c,.vl
        ld hl,lpt_rest
        ld bc,LPT_REST_LEN
        ldir
        ret
bl_or:  db 0

; program Nick with the LPT of the buffer currently shown
; exos_leave: ports only, taken at the next frame reload (a restart after
; every EXOS call rolled the picture: blue-green bars at start-up)
lpt_soft:
        ld a,(pic_on)
        or a
        jp nz,scr_ports
        xor a
        out (0x80),a            ; FIXBIAS
        ld a,(border_col)
        out (0x81),a            ; border
        xor a                   ; low (NICK_LPT>>4) = 0
        out (0x82),a
        ld a,(back_buf)
        or a
        ld a,0xC0|(NICK_LPT>>12)
        jr nz,.p
        ld a,0xC0|(NICK_LPTB>>12)
.p:     out (0x83),a            ; A = port 0x83 value, also for the caller
        ret

; A = segment: fill with zero
; clearing the panel segment also blanks panel row 13 and the row gaps (SEG_VA
; NICK_PROW..), so menus and the title show no lamps; panel_init loads them again
clear_seg:
        cp SEG_PN
        jr nz,.go
        push af
        ld a,SEG_VA
        ld hl,WIN+(NICK_PROW&0x3FFF)
        ld bc,0x3FF
        call .clr
        pop af
        ld bc,0x3EBF            ; the subp overlay (0x3EC0..) stays
        jr .g2
.go:    ld bc,0x3FFF
.g2:    ld hl,WIN
.clr:   ld (cur_p3),a
        out (0xB3),a
        ld e,l
        ld d,h
        inc de
        ld (hl),0
        ldir
        ret

; map the current back (draw) buffer to page 3
map_back:
        call swap_wait
        ld a,(back_buf)
        or a
        ld a,SEG_VA
        jr z,.a
        ld a,SEG_VB
.a:     ld (cur_p3),a
        out (0xB3),a
        ret

; request a buffer swap at the next frame (does not wait)
swap_view:
        ld a,1
        ld (swap_req),a
        ret

; wait until a requested swap has happened (before drawing again)
; The beam is under the view for 146 of the 312 lines (VINT level, port B4
; bit 4, tools/gen.py): the swap is done at once there, the new LPT base is
; taken at the frame reload and the old buffer is free to draw into
; (2026-12-24, Balázs: "Minden % számíthat"; the wait took 5..12 % of a loop)
swap_wait:
.w:     ld a,(swap_req)
        or a
        ret z
        in a,(0xB4)
        and 0x10
        jr z,.w
        di
        ld a,(swap_req)         ; the interrupt may just have done it
        or a
        call nz,isr_swap
        ei
        ret

; clear rows 0..A-1 of the mapped view buffer (A = 1..128)
vclear:
        or a
        ret z
        ld b,a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; n*16
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl               ; n*64
        add hl,de               ; n*80
        ld de,WIN
        add hl,de
        ld (vc_sp),sp
        ld sp,hl
        ld hl,0
        dec b
        jr z,.last
.lp:
        DUP 40
        push hl
        EDUP
        djnz .lp
.last:  ; first row: 39 pushes, then the last word by hand, so that an
        ; interrupt never finds SP at the start of the window
        DUP 39
        push hl
        EDUP
        ld sp,(vc_sp)
        ld (WIN),hl
        ret

; clear C rows starting at row B (B > 0) of the mapped buffer, interrupts off
vclear_rows:
        ld a,c
        or a
        ret z
        ld a,b
        add a,c                 ; end row
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,WIN
        add hl,de
        ld b,c
        di
        ld (vc_sp),sp
        ld sp,hl
        ld hl,0
.lp:
        DUP 40
        push hl
        EDUP
        djnz .lp
        ld sp,(vc_sp)
        ei
        ret

; fill rows of the mapped buffer with byte pattern: B = first row, C = count, A = byte
vfill_rows:
        push af
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ; bytes = C*80
        push hl
        ld l,c
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld b,h
        ld c,l
        pop hl
        pop af
        ld (hl),a
        dec bc
        ld a,b
        or c
        ret z
        ld d,h
        ld e,l
        inc de
        ldir
        ret

; ---------------------------------------------------------------------
; hline: B = y (0..127), DE = x0, HL = x1 (exclusive), A = colour 0..3
; x values signed 16-bit, clipped to 0..320.  Works on the mapped buffer
; (all 80 byte/row bitmaps that start at WIN: view buffers and panel).
; ---------------------------------------------------------------------
hline:
        ld (hl_col),a
        ld a,b
hline_lim: cp 200               ; 192 while the TAB chart is drawn (map_redraw)
        ret nc
        ld (hl_y),a
        ; track drawn row range
        push hl
        ld hl,hl_ymin
        cp (hl)
        jr nc,.t1
        ld (hl),a
.t1:    inc hl
        cp (hl)
        jr c,.t2
        ld (hl),a
.t2:    pop hl
        bit 7,d
        jr z,.x0ok
        ld de,0
.x0ok:  bit 7,h
        ret nz
        ld a,h
        or a
        jr z,.x1ok
        dec a
        jr nz,.clamp
        ld a,l
        cp 64
        jr c,.x1ok
.clamp: ld hl,320
.x1ok:  or a
        sbc hl,de
        ret c
        ret z
        add hl,de
hline_nc:                       ; entry without clipping: DE<HL valid
        dec hl                  ; (rewritten for speed 2026-12-23)
        ex de,hl                ; L = x0, E = last pixel
        ld a,l
        and 3
        ld c,a
        ld a,e
        and 3
        ld b,a
        srl h                   ; x < 320: H is 0 after one shift
        rr l
        srl l                   ; L = first byte
        srl d
        rr e
        srl e                   ; E = last byte
        ld a,e
        sub l
        ld (.n+1),a
        ld d,high tbl_lmask
        ld a,c
        add a,low tbl_lmask
        ld e,a
        ld a,(de)
        ld c,a                  ; C = left mask
        ld a,b
        add a,low tbl_rmask
        ld e,a
        ld a,(de)
        ld b,a                  ; B = right mask
        ld e,l                  ; row address
        ld a,(hl_y)
        ld l,a
        ld h,0
        add hl,hl
        ld a,l
        add a,low view_rowaddr
        ld l,a
        ld a,h
        adc a,high view_rowaddr
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        add a,e
        ld l,a
        jr nc,.nc
        inc h
.nc:    ld a,(hl_col)           ; colour pattern
        ld de,tbl_colpat
        add a,e
        ld e,a
        ld a,(de)
        ld e,a                  ; E = pattern
.n:     ld a,0
hl_span:                        ; HL = first byte, A = more bytes, B, C = right and
        or a                    ; left mask, E = pattern (also fast.asm)
        jr nz,.multi
        ld a,b                  ; single byte
        and c
        ld c,a
        ld a,e
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
        ret
.multi: ld d,a
        ld a,e
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
        inc hl
        ld c,b
        dec d
        jr z,.right
        ld a,d
        cp 32
        jp nc,hl_wide           ; coast, clouds: with the stack (fast.asm)
        ld b,d                  ; fill 4 bytes a turn
        srl b
        jr nc,.m1
        ld (hl),e
        inc hl
.m1:    srl b
        jr nc,.m2
        ld (hl),e
        inc hl
        ld (hl),e
        inc hl
.m2:    jr z,.right             ; Z still from the last srl
.mid:   ld (hl),e
        inc hl
        ld (hl),e
        inc hl
        ld (hl),e
        inc hl
        ld (hl),e
        inc hl
        djnz .mid
.right: ld a,e
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
        ret

; pset: B = y, DE = x (0..319, unclipped), A = colour
pset:
        ld (hl_col),a
        ld a,b
pset_lim: cp 200                 ; off the bitmap (also negative rows); TAB chart: 192
        ret nc
        ld a,e
        and 3
        ld c,a
        srl d
        rr e
        srl d
        rr e
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        push bc
        ld bc,view_rowaddr
        add hl,bc
        pop bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld d,0
        add hl,de
        ; mask = 0x88 >> p
        ld a,0x88
        inc c
.sh:    dec c
        jr z,.m
        rrca
        and 0x77
        jr .sh
.m:     ld c,a
        ld a,(hl_col)
        push hl
        ld hl,tbl_colpat
        add a,l
        ld l,a
        ld a,(hl)
        pop hl
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
        ret

; fill box: B = y, C = height, DE = x0, HL = x1(excl), A = colour
fill_box:
        ld (fb_col),a
.lp:    push bc
        push de
        push hl
        ld a,(fb_col)
        call hline
        pop hl
        pop de
        pop bc
        inc b
        dec c
        jr nz,.lp
        ret

; fast narrow box (hydrophone bars, ticks): DE = x0, L = width 1..4,
; B = y0, C = rows (>0), A = colour.  Same result as fill_box, row range tracked.
vfill:
        ld (vf_c),a
        ld a,l
        ld (vf_w),a
        ld a,d
        or a
        jr z,.xok
        dec a
        jr nz,.slow             ; negative or too far right
        ld a,e
        cp 61
        jr c,.xok
.slow:  ld a,(vf_w)
        ld l,a
        ld h,0
        add hl,de
        ld a,(vf_c)
        jr fill_box
.xok:   ld a,b
        ld hl,hl_ymin
        cp (hl)
        jr nc,.t1
        ld (hl),a
.t1:    add a,c
        dec a
        inc hl
        cp (hl)
        jr c,.t2
        ld (hl),a
.t2:    ; pixel run (pixel k = bit 7-k), moved right by x0 & 3
        ld a,(vf_w)
        ld hl,vf_run-1
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld h,(hl)
        ld a,e
        and 3
        jr z,.ns
.sh:    srl h
        dec a
        jr nz,.sh
.ns:    ld a,h
        and 0xF0
        ld l,a
        ld a,h
        rrca
        rrca
        rrca
        rrca
        and 0x0F
        or l
        ld (vf_m1),a
        ld a,h
        and 0x0F
        ld l,a
        rlca
        rlca
        rlca
        rlca
        or l
        ld (vf_m2),a
        ; address WIN + y0*80 + x0/4
        push bc
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld b,h
        ld c,l
        add hl,hl
        add hl,hl
        add hl,bc
        srl d
        rr e
        srl e
        add hl,de
        ld de,WIN
        add hl,de
        pop bc
        ld b,c
        push hl
        push bc
        ld a,(vf_m1)
        call vf_col
        pop bc
        pop hl
        ld a,(vf_m2)
        or a
        ret z
        inc hl
        jp vf_col
vf_run: db 0x80,0xC0,0xE0,0xF0
vf_c:   db 0
vf_w:   db 0
vf_m1:  db 0
vf_m2:  db 0

; HL -> NB_VIEW colour-0 values, DE -> 3 shared colours (1..3); ISR copies
set_view_palette:
        ld a,(de)
        ld (pv_c1),a
        inc de
        ld a,(de)
        ld (pv_c2),a
        inc de
        ld a,(de)
        ld (pv_c3),a
        ld de,pal_buf
        ld b,NB_VIEW
.lp:    ld a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(pv_c1)
        ld (de),a
        inc de
        ld a,(pv_c2)
        ld (de),a
        inc de
        ld a,(pv_c3)
        ld (de),a
        inc de
        djnz .lp
        ld hl,0                 ; colour 2 is grey everywhere again
        ld (hp_cur),hl
        ld (hp_cur+2),hl
        ld a,1
        ld (pal_req),a
        ret

; whole view one colour (flash): A = colour
flash_view_palette:
        ld hl,0
        ld (hp_cur),hl
        ld (hp_cur+2),hl
        ld hl,pal_buf
        ld b,NB_VIEW*4
.lp:    ld (hl),a
        inc hl
        djnz .lp
        ld a,1
        ld (pal_req),a
        ret

        ALIGN 8
tbl_lmask:  db 0xFF,0x77,0x33,0x11
tbl_rmask:  db 0x88,0xCC,0xEE,0xFF

view_rowaddr:
.y = 0
        DUP 200
        dw WIN + .y*ROWB
.y = .y + 1
        EDUP
