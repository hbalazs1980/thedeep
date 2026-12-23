; =====================================================================
;  text output into 4-colour, 80 byte/row bitmaps (page 3 window)
;  txt_ptr = destination, txt_fg / txt_bg = colours 0..3
; =====================================================================

; B = text row (0..12), C = column -> txt_ptr in panel bitmap (SEG_PN mapped)
at_panel:
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; row*128
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl               ; row*512
        add hl,de               ; row*640
        ld a,c
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld de,WIN
        add hl,de
        ld (txt_ptr),hl
        ret

; B = pixel row in a view/status bitmap, C = column
at_rowcol:
        ld a,c
        ld (lbl_col),a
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
        ld a,c
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld (txt_ptr),hl
        ret

; C = column in status line (SEG_VA mapped)
at_status:
        ld hl,WIN+(NICK_STAT&0x3FFF)
        jr at_col
; C = column in message line (SEG_VA mapped)
at_msg:
        ld hl,WIN+(NICK_MSG&0x3FFF)
at_col: ld a,c
        ld (lbl_col),a
        ld a,c
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld (txt_ptr),hl
        ret

; set colours: A = fg, then bg in txt_bg
set_fg:
        ld (txt_fg),a
        ret

; print 0-terminated string DE
pstr:
.lp:    ld a,(de)
        or a
        ret z
        push de
        call pchar
        pop de
        inc de
        jr .lp

; print A spaces
pspaces:
        or a
        ret z
.lp:    push af
        ld a,' '
        call pchar
        pop af
        dec a
        jr nz,.lp
        ret

; print character A at txt_ptr, advance
pchar:
        ld c,a
        ld a,(rl_cap+1)         ; a radio message is being written: copy it
        or a                    ; into the radio log (convrep.asm rl_ch)
        call nz,rl_ch
        ld a,(lbl_on)
        or a
        jr z,.go
        cp 2
        jp z,lbl_tchar          ; see-through label
        ; label cache: skip a character that is already on screen
        push hl
        ld hl,lbl_col
        ld a,(hl)
        inc (hl)
        ld hl,(lbl_ptr)
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,c
        cp (hl)
        ld (hl),a
        pop hl
        jr nz,.go
        ld hl,(txt_ptr)
        inc hl
        inc hl
        ld (txt_ptr),hl
        ret
.go:    ld a,c
        sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,font_data
        add hl,de
        ex de,hl                ; DE = glyph
        ; colour patterns
        ld a,(txt_bg)
        ld hl,tbl_colpat
        add a,l
        ld l,a
        ld a,(hl)
        ld (txt_bgp),a
        ld c,a
        ld a,(txt_fg)
        ld hl,tbl_colpat
        add a,l
        ld l,a
        ld a,(hl)
        xor c
        ld c,a                  ; C = fg^bg
        ld a,(txt_bgp)
        ld (.b1+1),a
        ld (.b2+1),a
        ld hl,(txt_ptr)
.row:   ld a,(de)               ; left nibble doubled = pixel mask
        and 0xF0
        ld b,a
        rrca
        rrca
        rrca
        rrca
        or b
        and c
.b1:    xor 0
        ld (hl),a
        inc hl
        ld a,(de)
        and 0x0F
        ld b,a
        rlca
        rlca
        rlca
        rlca
        or b
        and c
.b2:    xor 0
        ld (hl),a
        ld a,l
        add a,ROWB-1
        ld l,a
        jr nc,.nc
        inc h
.nc:    inc de
        ld a,e                  ; a glyph starts at font_data & 7
        and 7
        cp low font_data & 7
        jr nz,.row
        ld hl,(txt_ptr)
        inc hl
        inc hl
        ld (txt_ptr),hl
        ret

; pchar with lbl_on 2: C = character, drawn in txt_fg, background kept
lbl_tchar:
        ld a,c
        sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,font_data
        add hl,de
        ex de,hl                ; DE = glyph
        ld a,(txt_fg)
        ld hl,tbl_colpat
        add a,l
        ld l,a
        ld c,(hl)               ; C = foreground pattern
        ld hl,(txt_ptr)
.r:     ld a,(de)               ; one byte: (old AND NOT mask) OR (fg AND mask),
        and 0xF0                ; empty halves of a glyph row are skipped
        jr z,.n1
        ld b,a
        rrca
        rrca
        rrca
        rrca
        or b
        ld b,a
        ld a,c
        xor (hl)
        and b
        xor (hl)
        ld (hl),a
.n1:    inc hl
        ld a,(de)
        and 0x0F
        jr z,.n2
        ld b,a
        rlca
        rlca
        rlca
        rlca
        or b
        ld b,a
        ld a,c
        xor (hl)
        and b
        xor (hl)
        ld (hl),a
.n2:    ld a,l
        add a,ROWB-1
        ld l,a
        jr nc,.nc
        inc h
.nc:    inc de
        ld a,e
        and 7
        cp low font_data & 7
        jr nz,.r
        ld hl,(txt_ptr)
        inc hl
        inc hl
        ld (txt_ptr),hl
        ret

; print HL as unsigned decimal, B = field width (1..5), right aligned
pnum:
        push bc
        call utoa               ; num_buf = 5 chars
        pop bc
        ld a,5
        sub b
        ld e,a
        ld d,0
        ld hl,num_buf
        add hl,de
        ex de,hl
        jp pstr

; print HL zero-padded, width B
pnum0:
        push bc
        call utoa
        ld hl,num_buf
        ld b,4
.z:     ld a,(hl)
        cp ' '
        jr nz,.d
        ld (hl),'0'
.d:     inc hl
        djnz .z
        pop bc
        ld a,5
        sub b
        ld e,a
        ld d,0
        ld hl,num_buf
        add hl,de
        ex de,hl
        jp pstr

; HL -> num_buf (5 chars, leading spaces), 0-terminated
utoa:
        ld ix,num_buf
        ld de,10000
        call .dig
        ld de,1000
        call .dig
        ld de,100
        call .dig
        ld de,10
        call .dig
        ld a,l
        add a,'0'
        ld (ix+0),a
        ld (ix+1),0
        ; leading zeros -> spaces
        ld hl,num_buf
        ld b,4
.lz:    ld a,(hl)
        cp '0'
        ret nz
        ld (hl),' '
        inc hl
        djnz .lz
        ret
.dig:   ld a,'0'-1
.l:     inc a
        or a
        sbc hl,de
        jr nc,.l
        add hl,de
        ld (ix+0),a
        inc ix
        ret

; print string DE centred in a 40 column line; B = pixel row (view bitmap)
pcentre_view:
        push de
        push bc
        call strlen
        pop bc
        ld c,a
        ld a,40
        sub c
        srl a
        ld c,a
        call at_rowcol
        pop de
        jp pstr

; A = length of string DE
strlen:
        ld h,d
        ld l,e
        ld c,0
.l:     ld a,(hl)
        or a
        jr z,.e
        inc hl
        inc c
        jr .l
.e:     ld a,c
        ret

; big text: 2x2 scaled glyphs into view buffer. B = y, C = x byte column (char = 4 bytes)
; DE = string, colour in txt_fg (bg = 0)
pbig:
        ld a,b
        ld (big_y),a
        ld a,c
        ld (big_x),a
.ch:    ld a,(de)
        or a
        ret z
        push de
        sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,font_data
        add hl,de               ; glyph
        ld b,8
        ld a,(big_y)
        ld c,a
.row:   push bc
        push hl
        ld a,(hl)
        ld (big_bits),a
        ; two output rows
        ld b,c
        call .line
        pop hl
        pop bc
        push bc
        push hl
        ld a,(hl)
        ld (big_bits),a
        ld b,c
        inc b
        call .line
        pop hl
        pop bc
        inc hl
        inc c
        inc c
        djnz .row
        ld a,(big_x)
        add a,4
        ld (big_x),a
        pop de
        inc de
        jr .ch
; draw one doubled row of 8 bits -> 16 pixels = 4 bytes at row B, column big_x
.line:  ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(big_x)
        ld e,a
        ld d,0
        add hl,de
        ld a,(txt_fg)
        ld de,tbl_colpat
        add a,e
        ld e,a
        ld a,(de)
        ld c,a                  ; pattern
        ld b,4
.by:    ld a,(big_bits)
        ; take top 2 bits -> 4 pixels (each doubled)
        ld e,0
        rlca
        jr nc,.b1
        ld e,0xCC
.b1:    rlca
        jr nc,.b2
        ld d,a
        ld a,e
        or 0x33
        ld e,a
        ld a,d
.b2:    ld (big_bits),a
        ld a,e
        and c
        ld d,a
        ld a,e
        cpl
        and (hl)
        or d
        ld (hl),a
        inc hl
        djnz .by
        ret
