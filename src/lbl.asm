; =====================================================================
;  Periscope / bridge label row (code3, called from view.asm draw_reticle
;  through yc_hl).  Normally only the characters that changed are drawn,
;  with the sky colour behind them (lbl_on 1, cache lbl_sh).  When land
;  or a ship reached into the label row, view.asm clears rows 12-19 and
;  sets lbl_tr: then every character is drawn see-through (lbl_on 2,
;  pchar jumps to lbl_tchar in text.asm), so no sky-coloured box stays over the land.
; =====================================================================
lbl_draw:
        ld a,(back_buf)
        ld hl,lbl_sh
        or a
        jr z,.lb0
        ld hl,lbl_sh+40
.lb0:   ld (lbl_ptr),hl
        ld a,(lbl_tr)
        inc a                   ; 1 = changed characters only, 2 = see-through
        ld (lbl_on),a
        xor a
        ld (lbl_tr),a
        call .labels
        xor a
        ld (lbl_on),a
        ret
.labels:
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,12
        ld c,4
        call at_rowcol
        ld a,(sub_depth+1)
        cp 6
        ld de,s_bridge
        jr nc,.lp0
        ld a,(bino)
        or a
        jr z,.lb
        jr .lbx
.lp0:
        ld de,s_peri
.lb:    call pstr
.lbx:
        ld b,12
        ld c,18
        call at_rowcol
        ld a,(view_brg+1)
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,CH_DEG
        call pchar
        ; depth in the periscope view
        ld a,(sub_depth+1)
        cp 6
        jr c,.nd
        ld b,12
        ld c,25
        call at_rowcol
        ld a,(sub_depth+1)
        ld l,a
        ld h,0
        ld b,2
        call pnum
        ld a,' '
        call pchar
        ld a,'M'
        call pchar
.nd:    ld b,12
        ld c,33
        call at_rowcol
        ld a,'X'
        call pchar
        ld a,(zoom)
        or a
        ld a,'1'
        jr z,.zz
        ld a,'4'
.zz:    jp pchar


; ---------------------------------------------------------------------
; TAB chart compass (from code2 map_draw through yc_hl): heading needle
; (white, every 2nd pixel) and the VIEW direction needle (red, every 4th
; pixel: bridge, binoculars, periscope bearing, view_brg). Code2 has no
; room left, so this lives here with its own copy of rose_pt.
; ---------------------------------------------------------------------
map_ndl:
        ld a,(mn_hold)          ; erase the old needles
        ld c,0
        ld d,2
        call .nd
        ld a,(mn_vold)
        ld c,0
        ld d,4
        call .nd
        ld a,(view_brg+1)       ; view first, the heading on top of it
        ld (mn_vold),a
        ld c,3
        ld d,4
        call .nd
        ld a,(sub_head+1)
        ld (mn_hold),a
        ld c,2
        ld d,2
; needle: A = angle, C = colour, D = pixel step
.nd:    ld (.a+1),a
        ld a,c
        ld (.c+1),a
        ld b,32
.l:     push bc
        push de
.a:     ld a,0
        call .pt
.c:     ld a,0
        call pset
        pop de
        pop bc
        ld a,b
        sub d
        ld b,a
        jr nz,.l
        ret
; point on the compass circle: A = angle, B = radius -> DE = x, B = y
.pt:    ld (.pa+1),a
        ld c,a
        ld a,b
        ld (.pr+1),a
        ld a,c
        call sin_a
        ld l,a
        call .pr
        ld de,ROSE_CX
        add hl,de
        push hl
.pa:    ld a,0
        call cos_a
        ld l,a
        call .pr
        ex de,hl
        ld hl,ROSE_CY
        or a
        sbc hl,de
        ld b,l
        pop de
        ret
.pr:    ld a,0                  ; radius
; L = signed sine, A = radius -> HL = sine*radius/128 (signed)
        ld h,0
        bit 7,l
        jr z,.p
        ld h,0xFF
.p:     ld e,a
        ld d,0
        push hl
        pop bc
        ld hl,0
        ld a,8
.m:     add hl,hl
        sla e
        jr nc,.n
        add hl,bc
.n:     dec a
        jr nz,.m
        add hl,hl
        ld l,h
        ld a,h
        rla
        sbc a,a
        ld h,a
        ret
mn_hold:    db 0
mn_vold:    db 0
