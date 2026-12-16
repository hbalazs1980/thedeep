; =====================================================================
;  tutorial tour engine: assembled at tx_block (code3 address space),
;  saved as DAT entry tourc and loaded there by tour_go (src/tour.asm).
;  Text block at TOUR_TXT (tools/tours.py): header (frame segment, text
;  segment: 0 = both view buffers; text box x byte, y, width bytes,
;  height; title colour, line colour; first unit number), footer,
;  units, 0xFF.
;  Unit: frame x byte, width bytes, y, height (width 0: none), title,
;  lines, empty string.  Frames are XOR (colour c -> 3-c): a second XOR
;  removes them, so nothing has to be saved.
; =====================================================================
tour_main:                      ; -> A = 1 if skipped with ESC
        ld a,(cur_p3)           ; blank panel row 13 and the row gaps (scr_close
        push af                 ; -> panel_init loads them again)
        ld a,SEG_VA             ; from +16: the screen-page LPT (NICK_PLPT,
        ld hl,WIN+(NICK_PROW&0x3FFF)+16 ; used by the TAB chart) ends 16
        ld bc,0x3FF-16          ; bytes into NICK_PROW (chart tour was black)
        call clear_seg.clr
        pop af
        ld (cur_p3),a
        out (0xB3),a
        ld a,(TOUR_TXT+8)       ; number of the first unit
        ld (tc_n),a
        ld hl,TOUR_TXT+9
.ft:    ld a,(hl)
        inc hl
        or a
        jr nz,.ft
.unit:  ld a,(hl)
        cp 0xFF
        ld a,0
        ret z
        ld (tc_rec),hl
        ld a,(TOUR_TXT+1)
        ld hl,tc_text
        call tc_segs
        xor a
        ld (tc_on),a
        call tc_blink
.wt:    call wait_frame
        call kbd_edges
        ld a,(frame_cnt)
        and 15
        call z,tc_blink
        KEYHIT K_ESC
        jr nz,.esc
        KEYHIT K_SPACE
        jr nz,.nx
        KEYHIT K_ENTER
        jr z,.wt
.nx:    call tc_off
        ld hl,(tc_rec)
        ld de,4
        add hl,de
.sk:    ld a,(hl)               ; skip title + lines up to the empty string
        inc hl
        or a
        jr z,.nu
.s2:    ld a,(hl)
        inc hl
        or a
        jr nz,.s2
        jr .sk
.nu:    ld a,(tc_n)
        inc a
        ld (tc_n),a
        jr .unit
.esc:   call tc_off
        ld a,1
        ret
tc_off: ld a,(tc_on)
        or a
        ret z
tc_blink:
        ld a,(tc_on)
        xor 1
        ld (tc_on),a
        ld a,(TOUR_TXT)
        ld hl,tc_frame
; A = segment (0: both view buffers), HL = routine: call it with each mapped
tc_segs:
        ld (.c+1),hl
        or a
        jr nz,.one
        ld a,SEG_VA
        call .one
        ld a,SEG_VB
.one:   ld (cur_p3),a
        out (0xB3),a
.c:     jp 0

; XOR frame of the current unit into the mapped buffer
tc_frame:
        ld ix,(tc_rec)
        ld a,(ix+1)
        or a
        ret z
        ld b,(ix+2)
        call .hrow
        ld a,(ix+2)
        add a,(ix+3)
        dec a
        ld b,a
        call .hrow
        ld b,(ix+2)
        inc b
        ld a,(ix+3)
        sub 2
        ret c
        ret z
        ld c,a
.sd:    call tc_adr
        ld a,(hl)
        xor 0xCC
        ld (hl),a
        ld e,(ix+1)
        dec e
        ld d,0
        add hl,de
        ld a,(hl)
        xor 0x33
        ld (hl),a
        inc b
        dec c
        jr nz,.sd
        ret
.hrow:  call tc_adr
        ld e,(ix+1)
.hr:    ld a,(hl)
        cpl
        ld (hl),a
        inc hl
        dec e
        jr nz,.hr
        ret
; HL = WIN + B*80 + (ix+0)
tc_adr: ld l,b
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
        ld e,(ix+0)
        ld d,WIN/256
        add hl,de
        ret

; text box of the current unit into the mapped buffer
tc_text:
        ld a,(TOUR_TXT+1)       ; text over the view: plain dark palette
        or a
        jr nz,.np
        ld hl,tc_dark
        ld de,tc_dark+NB_VIEW
        call set_view_palette
.np:    ld ix,TOUR_TXT
        ld b,(ix+3)             ; clear the box
        ld c,(ix+5)
.cl:    call tc_adr2
        ld e,(ix+4)
.c2:    ld (hl),0
        inc hl
        dec e
        jr nz,.c2
        inc b
        dec c
        jr nz,.cl
        xor a
        ld (txt_bg),a
        ld a,(ix+6)
        ld (txt_fg),a
        ld de,(tc_rec)
        inc de
        inc de
        inc de
        inc de
        ld a,(ix+3)
        add a,3
        ld b,a
        call .ln                ; title
        ld a,(ix+7)
        ld (txt_fg),a
        ld a,b
        add a,3
        ld b,a
.ll:    ld a,(de)
        or a
        jr z,.ft
        call .ln
        jr .ll
.ft:    ld a,(ix+3)             ; footer: number + text
        add a,(ix+5)
        sub 16                  ; panel box: pixel row 88 = panel text row 11
        ld b,a                  ; (rows 8..12 have LPT gaps: no straddling)
        ld a,(ix+2)
        srl a
        ld c,a
        call at_rowcol
        ld a,(tc_n)
        ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,TOUR_TXT+9
        jp pstr
.ln:    push bc
        ld a,(ix+2)
        srl a
        ld c,a
        push de
        call at_rowcol
        pop de
        call pstr
        inc de
        pop bc
        ld a,b
        add a,10
        ld b,a
        ret
tc_adr2:
        push ix
        ld ix,TOUR_TXT+2        ; (ix+0) = box x byte
        call tc_adr
        pop ix
        ret
tc_dark:    ds NB_VIEW,SCR_C0
            db SCR_C1, SCR_C2, SCR_C3
tc_rec:     dw 0
tc_n:       db 0
tc_on:      db 0
TOUR_TXT:
