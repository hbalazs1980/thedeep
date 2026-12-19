; =====================================================================
;  Periscope / bridge label row (code2, called from view.asm draw_reticle).  Normally only the characters that changed are drawn,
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
.nd:    ld a,(title_mode)       ; bridge, chart aids on: the dock's distance
        or a                    ; and bearing instead of X1 (air.asm port_lbl;
        jr nz,.nd0              ; airc is loaded only in a game)
        ld hl,port_lbl
        call yc_hl
        ret nz
.nd0:   ld b,12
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


