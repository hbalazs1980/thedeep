; =====================================================================
;  MY JOLLY ROGER (PROGRESS menu; BUILD 295, Balázs 2026-12-24): DAT
;  overlay flgc over tx_block, stub flag_view in trail.asm.  British
;  submarines flew such a flag on coming home: a white bar for a merchant
;  ship, a red one for a warship, a dagger for a special action.  Counted
;  from the patrol log of the won missions (log.asm; warships are in bits
;  5-7 of the tons word's high byte since BUILD 295).
; =====================================================================
FL_X    equ 24
FL_W    equ 272
FL_Y    equ 15
FL_H    equ 122
FL_ROW  equ 21                  ; bars in a row
fl_entry:
        ld hl,mis_no            ; as MY UNIFORM (career.asm ca_view)
        ld de,car_name
        ld bc,CAR_LEN
        call file_read
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        call z,file_read
        push af
        call nz,.none
        pop af
        ld a,D_MISSIONS         ; mission types (over the menu overlay: we leave
        ld hl,mis_tab           ; through the title screen)
        call z,dat_p2
        call fl_count
        call fl_page
        call scr_wait
        jp scr_close
.none:  xor a                   ; no career
        ld (mis_no),a
        ret

; fl_n: merchants, warships, aircraft, special actions, bonus tasks
fl_count:
        call ts_get             ; hits of 100 torpedoes
        ld hl,(ts_h)
        ld de,(ts_f)
        call ts_pc
        ld a,l
        push af
        ld hl,fl_n
        ld b,5
        xor a
.z:     ld (hl),a
        inc hl
        djnz .z
        pop af
        ld (hl),a
        ld ix,car_log+1+28*4    ; targets on the coast (mex.asm tg_win): 7 bits
        ld b,7
        call ts_get.nb
        ld a,l
        ld ix,car_log+1+29*4    ; special operations (career.asm)
        ld b,SP_N
        ld de,4
.sp:    bit 4,(ix+0)
        jr z,.sn
        inc a
.sn:    add ix,de
        djnz .sp
        ld (fl_n+3),a
        ld a,(mis_no)
        or a
        ret z
        ld b,a
        ld de,mis_tab
        ld ix,car_log
.l:     ld a,(ix+1)             ; warships
        rlca
        rlca
        rlca
        and 7
        ld c,a
        ld hl,fl_n+1
        add a,(hl)
        ld (hl),a
        dec hl
        ld a,(ix+2)             ; all ships - warships
        and 31
        sub c
        jr nc,.m
        xor a
.m:     add a,(hl)
        ld (hl),a
        inc hl
        inc hl
        ld a,(ix+2)             ; aircraft
        rlca
        rlca
        rlca
        and 7
        add a,(hl)
        ld (hl),a
        inc hl
        ld a,(de)               ; landing, rescue
        cp MT_LAND
        jr z,.s
        cp MT_RESC
        jr nz,.ns
.s:     inc (hl)
.ns:    inc hl
        bit 7,(ix+3)            ; bonus task
        jr z,.nb
        inc (hl)
.nb:    ld hl,16
        add hl,de
        ex de,hl
        ld c,4
.i:     inc ix
        dec c
        jr nz,.i
        djnz .l
        ret

fl_page:
        xor a
        call scr_open
        ld hl,scr_pal+4         ; rows 1-17: black, evening blue, white, red
        ld b,17
.p:     ld (hl),0
        inc hl
        ld (hl),FL_BLUE
        inc hl
        ld (hl),0xFF
        inc hl
        ld (hl),FL_RED
        inc hl
        djnz .p
        call scr_lpt
        MAPSEG SEG_PN
        ld de,y_flag
        ld b,0
        ld a,2
        call scr_ctext
        ld bc,8*256+136         ; the sky
        ld de,0
        ld hl,320
        ld a,1
        call fill_box
        ld bc,9*256+135         ; the pole
        ld de,FL_X-6
        ld hl,FL_X-3
        ld a,2
        call fill_box
        ld de,FL_X              ; the cloth in 8 px strips, waving
.st:    push de
        ld a,e
        srl d
        rra
        ld h,a                  ; 0..148: about a wave and a half
        add a,a
        add a,h
        call sin_a
        sra a
        sra a
        sra a
        sra a
        sra a                   ; -4 .. 3
        add a,FL_Y
        ld b,a
        pop de
        push de
        ld hl,8
        add hl,de
        ld c,FL_H
        xor a
        call fill_box
        pop de
        ld hl,8
        add hl,de
        ex de,hl
        ld hl,FL_X+FL_W-1
        or a
        sbc hl,de
        jr nc,.st
        ld hl,fa_skull
        ld de,128
        ld b,21
        ld a,2
        call fl_art
        ld hl,fa_plane          ; left of it the aircraft, right the stars and
        ld de,34                ; under them the daggers
        ld bc,24*256+15
        ld a,(fl_n+2)
        call fl_rowof
        ld hl,fa_star
        ld de,200
        ld bc,24*256+10
        ld a,(fl_n+4)
        call fl_rowof
        ld hl,fa_dagger
        ld de,200
        ld bc,56*256+5
        ld a,(fl_n+3)
        call fl_rowof
        ld a,77                 ; the bars: merchants, then warships
        ld (fl_y),a
        ld a,(fl_n)
        ld bc,2*256+5*FL_ROW    ; B = colour, C = at most
        call fl_bars
        ld a,(fl_n+1)
        ld bc,3*256+3*FL_ROW
        call fl_bars
        ; ---- legend with the numbers
        ld ix,fl_leg
        ld hl,fl_n
.lg:    ld a,(ix+0)
        cp 0xFF
        jr z,.le
        push hl
        ld b,a
        ld c,(ix+1)
        ld e,(ix+2)
        ld d,(ix+3)
        call ov_lang
        push bc
        ld a,1
        call scr_text
        pop bc
        ld a,c
        add a,13
        ld c,a
        call at_panel
        ld a,3
        ld (txt_fg),a
        pop hl
        push hl
        ld l,(hl)
        ld h,0
        ld b,3
        push ix                 ; pnum uses IX
        call pnum
        pop ix
        pop hl
        inc hl
        ld de,4
        add ix,de
        jr .lg
.le:    ld bc,146*256+3         ; their marks: bars, then the small pictures
        ld de,9
        ld a,1
        call fl_bar
        ld bc,146*256+3
        ld de,168
        ld a,3
        call fl_bar
        ld hl,fa_plane
        ld de,6
        ld b,19*8+5
        ld a,1
        call fl_art
        ld hl,fa_dagger
        ld de,166
        ld b,19*8+5
        ld a,1
        call fl_art
        ld hl,fa_star
        ld de,6
        ld b,21*8+5
        ld a,1
        call fl_art
        ld a,(mis_no)
        or a
        jr nz,.sp
        ld de,fg_no_hu
        call ov_lang
        ld b,12
        ld a,2
        call scr_ctext
.sp:    ld de,s_space
        ld b,24
        ld a,2
        jp scr_ctext
; row, column, text pair, in the order of fl_n
fl_leg: db 18,3 : dw fg_e0_hu
        db 18,23 : dw fg_e1_hu
        db 20,3 : dw fg_e2_hu
        db 20,23 : dw fg_e3_hu
        db 22,3 : dw fg_e4_hu
        db 22,23 : dw fg_e5_hu
        db 0xFF

; A pictures HL (16 x 12), at most C, five a row, from DE, B
fl_rowof:
        cp c
        jr c,.c
        ld a,c
.c:     or a
        ret z
        ld c,a
        ld a,5
.l:     push af
        push bc
        push de
        push hl
        ld a,2
        call fl_art
        pop hl
        pop de
        pop bc
        pop af
        dec c
        ret z
        dec a
        jr z,.nr
        push hl
        ld hl,17
        add hl,de
        ex de,hl
        pop hl
        jr .l
.nr:    push hl
        ld hl,-68
        add hl,de
        ex de,hl
        pop hl
        ld a,b
        add a,16
        ld b,a
        ld a,5
        jr .l

; A bars of colour B, at most C, FL_ROW a row from (fl_y) down
fl_bars:
        cp c
        jr c,.c
        ld a,c
.c:     or a
        ret z
        ld c,a
.r:     ld de,35
        ld h,FL_ROW
.l:     push bc
        push de
        push hl
        ld a,b
        push af
        ld a,(fl_y)
        ld b,a
        ld c,3
        pop af
        call fl_bar
        pop hl
        pop de
        pop bc
        ld a,e
        add a,12
        ld e,a
        jr nc,.n
        inc d
.n:     dec c
        jr z,.e
        dec h
        jr nz,.l
        call .e
        jr .r
.e:     ld a,(fl_y)
        add a,6
        ld (fl_y),a
        ret
; one bar at DE, B, height C, colour A
fl_bar: ld hl,9
        add hl,de
        jp fill_box

; 1 bit picture HL (bytes a row, rows, data) at DE, B in colour A
fl_art: ld (.c+1),a
        ld a,(hl)
        ld (.w+1),a
        inc hl
        ld c,(hl)
        inc hl
.r:     push bc
        push de
.w:     ld c,0
.b:     ld a,(hl)
        inc hl
        push hl
        ld l,8
.p:     add a,a
        jr nc,.n
        push af
        push bc
        push de
        push hl
.c:     ld a,0
        call pset
        pop hl
        pop de
        pop bc
        pop af
.n:     inc de
        dec l
        jr nz,.p
        pop hl
        dec c
        jr nz,.b
        pop de
        pop bc
        inc b
        dec c
        jr nz,.r
        ret
fl_y:   db 0
fl_n:   ds 6
        INCLUDE "thstat.asm"
        INCLUDE "gen/flag.inc"
