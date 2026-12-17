; =====================================================================
;  L = echo sounder page (code3, via yc_echo_show): the paper trace of
;  the Type 758N recorder.  echo_buf is filled in the game by mtick.asm
;  echo_tick (seabed + own depth every 8 game seconds while echo_on);
;  floor_d comes from land.asm floor_tick.  The game is frozen here.
;  Paper: rows 5..22 (bands with ECH_C* colours), 0..250 m = y 52..172.
; =====================================================================
ECH_Y0  equ 52                  ; 0 m: middle of text row 6
ECH_X0  equ 32
ECH_X1  equ 288

ec_show:
        ld a,(cur_p3)           ; the page's texts (e_N) follow this code:
        push af                 ; DAT ech_hu / ech_en (2026-12-17, frees code3)
        ld a,(seg_y)
        ld b,a
        ld a,(lang)
        add a,D_ECH_HU          ; lang 0/1, D_ECH_EN follows (asserted)
        ld hl,WIN+(ECH_TXT-0x8000)
        call dat_load
        pop af
        ld (cur_p3),a
        out (0xB3),a
        xor a
        call scr_open
        ld hl,scr_pal+4*5
        ld b,18
.p:     ld (hl),ECH_C0
        inc hl
        ld (hl),ECH_C1
        inc hl
        ld (hl),ECH_C2
        inc hl
        ld (hl),ECH_C3
        inc hl
        djnz .p
        call scr_lpt
        MAPSEG SEG_PN
        ld a,0
        ld b,0
        ld e,2
        call ech_ctxt
        call ech_hdr
        ; legend
        ld a,5
        ld bc,5*256+5
        ld e,1
        call ech_txt
        ld a,6
        ld bc,5*256+14
        ld e,2
        call ech_txt
        ld a,7
        ld bc,5*256+25
        ld e,3
        call ech_txt
        ; depth scale: dotted lines every 50 m, the 150 m crush line red
        xor a
.gl:    ld (ec_k),a
        ld c,a
        add a,a
        add a,c                 ; k*3
        add a,6
        ld b,a
        ld c,0
        call at_panel
        ld a,1
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld a,(ec_k)
        ld l,a
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,hl
        add hl,de
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de               ; k*50
        ld b,3
        call pnum
        ld de,s_m
        call pstr
        ld a,(ec_k)
        ld c,a
        add a,a
        add a,c
        add a,a
        add a,a
        add a,a                 ; k*24
        add a,ECH_Y0
        ld b,a
        ld a,(ec_k)
        cp 3
        jr nz,.dot
        ld de,ECH_X0
        ld hl,ECH_X1
        ld a,3
        call hline
        jr .gn
.dot:   ld de,ECH_X0
.dl:    push bc
        push de
        ld a,1
        call pset
        pop de
        pop bc
        inc de
        inc de
        inc de
        inc de
        ld a,e
        cp ECH_X1&255
        jr nz,.dl
.gn:    ld a,(ec_k)
        inc a
        cp 6
        jr c,.gl
        ; the trace, oldest on the left, newest at the right edge
        ld a,(echo_n)
        or a
        jr nz,.tr
        ld a,10
        ld b,12
        ld e,1
        call ech_ctxt
        jp .foot
.tr:    ld (ec_i),a
        ld b,a
        ld a,(echo_pos)
        sub b
        and ECHO_N-1
        ld (ec_k),a
        ld l,b
        ld h,0
        add hl,hl
        ex de,hl
        ld hl,ECH_X1
        or a
        sbc hl,de
        ld (ec_x),hl
.smp:   ld a,(ec_k)
        ld l,a
        ld h,0
        add hl,hl
        ld de,echo_buf
        add hl,de
        ld a,(hl)               ; seabed: a dark smear 4 lines deep
        inc hl
        ld c,(hl)
        push bc
        call ech_y
        ld (ec_y),a
        ld a,4
        ld (ec_r),a
.fr:    ld a,(ec_y)
        cp 176
        jr nc,.fe
        ld b,a
        ld a,1
        call ech_dot
        ld hl,ec_y
        inc (hl)
        ld hl,ec_r
        dec (hl)
        jr nz,.fr
.fe:    pop bc
        ld a,c                  ; own depth: 2 x 2 blue
        call ech_y
        ld b,a
        push bc
        ld a,2
        call ech_dot
        pop bc
        inc b
        ld a,2
        call ech_dot
        ld hl,(ec_x)
        inc hl
        inc hl
        ld (ec_x),hl
        ld a,(ec_k)
        inc a
        and ECHO_N-1
        ld (ec_k),a
        ld hl,ec_i
        dec (hl)
        jr nz,.smp
.foot:  ld a,9
        ld b,22
        ld e,1
        call ech_ctxt
        ld a,8
        ld b,24
        ld e,1
        call ech_ctxt
.wt:    call scr_wait
        jp nz,scr_close         ; ESC
        ld a,(echo_on)          ; SPACE / ENTER: switch it
        xor 1
        ld (echo_on),a
        xor a
        ld (echo_cnt),a         ; first sample tells the water under the keel
        MAPSEG SEG_PN
        call ech_hdr            ; only the two state rows change
        jr .wt

; rows 2-3: on/off state and the current soundings (cleared first)
ech_hdr:
        ld b,2
        call .clr
        ld b,3
        call .clr
        ld a,(echo_on)
        or a
        ld a,2
        ld e,1
        jr z,.st
        ld a,1
        ld e,3
.st:    ld b,2
        call ech_ctxt
        ld a,(echo_on)
        or a
        jr z,.nov
        ld a,3
        ld bc,3*256+2
        ld e,1
        call ech_txt
        ld a,(floor_d)
        ld bc,3*256+10
        call ech_num
        ld a,4
        ld bc,3*256+18
        ld e,1
        call ech_txt
        ld a,(sub_depth+1)
        ld c,a
        ld a,(floor_d)
        sub c
        jr nc,.kp
        xor a
.kp:    ld bc,3*256+34
        call ech_num
        ret
.nov:   ret
.clr:   ld c,0
        call at_panel
        xor a
        ld (txt_bg),a
        ld de,ec_sp
        jp pstr
ec_sp:  ds 40,' '
        db 0

; 2 pixels wide at (ec_x, B), colour A
ech_dot:
        ld de,(ec_x)
        ld hl,(ec_x)
        inc hl
        inc hl
        jp hline

; A = depth (m) -> A = y = ECH_Y0 + depth * 123 / 256 (50 m = 24 lines)
ech_y:  ld l,a
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,hl
        ld b,h
        ld c,l                  ; 4d
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; 128d
        or a
        sbc hl,bc
        sbc hl,de               ; 123d
        ld a,h
        add a,ECH_Y0
        ret

; A = number (m), B = row, C = column: "123 M" in colour 1
ech_num:
        push af
        call at_panel
        ld a,1
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        pop af
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,s_spm
        jp pstr

; A = echo text n, B = row, C = column, E = colour
ech_txt:
        push bc
        push de
        call ech_fmt
        pop de
        pop bc
        ld a,e
        ld de,tut_buf
        jp scr_text
; centred: A = text, B = row, E = colour
ech_ctxt:
        push bc
        push de
        call ech_fmt
        pop de
        pop bc
        ld a,e
        ld de,tut_buf
        jp scr_ctext

; text A -> tut_buf.  This overlay lies over the start of tx_block, so
; count from the first echo text, not from tx_block (tut_fmt would count
; the zeros in this code; the page showed the wrong texts until 2026-12-17)
ech_fmt:
        ld b,a
        inc b
        ld hl,ECH_TXT
        jp tut_fmt.n

ec_k:   db 0
ec_i:   db 0
ec_r:   db 0
ec_y:   db 0
ec_x:   dw 0
