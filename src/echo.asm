; =====================================================================
;  L = echo sounder page (code3, via yc_echo_show): the paper trace of
;  the Type 758N recorder.  echo_buf is filled in the game by mtick.asm
;  echo_tick (seabed + own depth every 8 game seconds while echo_on);
;  floor_d comes from land.asm floor_tick.  The game is frozen here.
;  Paper: rows 5..22 (bands with ECH_C* colours), 0..250 m = y 52..172.
;  T / ERASE: zoom in and out in four steps (Balázs 2026-12-28: "Az L mélységmérő
;  nézetben lehessen nagyítani / és visszakicsinyíteni / több lépésben"): 250, 125,
;  50, 25 m on the paper.  ech_z (vars.asm) keeps the step for the next time.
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
        call ec_plot
        jp ec_foot

; the scale and the trace in the window of this zoom step
ec_plot:
        call ec_win
        ; depth scale: a dotted line every division, the 150 m crush line red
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
        ld c,a
        ld a,(ec_st)
        ld b,a
        ld a,(ec_top)
        inc c
        jr .gm
.ga:    add a,b
.gm:    dec c
        jr nz,.ga               ; top + k divisions
        ld l,a
        ld h,0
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
        ld de,ECH_X0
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
        ld a,(ec_k)
        inc a
        cp 6
        jr c,.gl
        ld a,150
        call ech_y
        jr nc,.nc
        ld b,a
        ld de,ECH_X0
        ld hl,ECH_X1
        ld a,3
        call hline
.nc:
        ; the trace, oldest on the left, newest at the right edge
        ld a,(echo_n)
        or a
        jr nz,.tr
        ld a,10
        ld b,12
        ld e,1
        jp ech_ctxt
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
        jr nc,.fe
        ld (ec_y),a
        ld a,(ech_z)            ; (at the largest scale a metre is 5 lines)
        add a,4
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
        jr nc,.no
        ld b,a
        push bc
        ld a,2
        call ech_dot
        pop bc
        inc b
        ld a,2
        call ech_dot
.no:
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
        jp ec_axis

; the way run along the bottom line (Balázs 2026-12-28: "a mélységmérőnél lehetne x
; tengely méterben"): the paper goes by time, so ticks at round distances back from
; now, closer together where we were slow.  First ECT: for each sample, the newest
; first, how far back it was (1/8 m)
ECT     equ ECH_TXT+ECH_LEN
ec_axis:
        ld hl,(echo_od)
        ld (ea_hi),hl
        ld a,(echo_pos)
        dec a
        and ECHO_N-1
        ld (ea_ix),a
        ld a,(echo_n)
        ld (ea_rm),a
        ld hl,0
        ld (ea_bs),hl
        ld hl,ECT
        ld (ea_pt),hl
.b:     ld a,(ea_ix)            ; a run of up to 16 samples down to a multiple of 16
        and 15
        inc a
        ld c,a
        ld a,(ea_rm)
        cp c
        jr c,.old               ; its beginning is overwritten: as fast as the last
        ld a,(ea_ix)
        and 0x70
        rrca
        rrca
        rrca
        ld e,a
        ld d,0
        ld hl,echo_dm
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(ea_hi)
        ld (ea_hi),de
        or a
        sbc hl,de
        ld (ea_dl),hl
        push bc
        ld e,c
        ld d,0
        call div16
        pop bc
        ld (ea_rt),hl
        jr .go
.old:   ld c,a
.go:    ld b,c
        ld hl,(ea_bs)
        ld de,(ea_pt)
.w:     ex de,hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        push hl
        ld hl,(ea_rt)
        add hl,de
        pop de
        djnz .w
        ld (ea_pt),de
        ld hl,(ea_bs)
        ld de,(ea_dl)
        add hl,de
        ld (ea_bs),hl
        ld a,(ea_ix)
        sub c
        and ECHO_N-1
        ld (ea_ix),a
        ld a,(ea_rm)
        sub c
        ld (ea_rm),a
        jr nz,.b
        ; the step: fewer than 6 over the whole trace
        ld hl,(ea_pt)
        dec hl
        ld d,(hl)
        dec hl
        ld e,(hl)               ; DE = the oldest sample
        ld hl,ea_stp-2
        ld c,6
.s:     inc hl
        inc hl
        dec c
        jr z,.sf                ; the last one
        push hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push de
        ex de,hl                ; HL = way, DE = step
        ld b,6
.s1:    or a
        sbc hl,de
        jr c,.s2
        djnz .s1
        or a
.s2:    pop de
        pop hl
        jr nc,.s
.sf:    ld e,(hl)
        inc hl
        ld d,(hl)
        ld (ea_st),de
        ld hl,0
        ld (ea_nx),hl
        ld a,41
        ld (ea_lc),a
        ld hl,ECH_X1-2
        ld (ec_x),hl
        ld a,(echo_n)
        ld b,a
        ld hl,ECT
.t:     push bc
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld hl,(ea_nx)
        ld a,h
        or l
        scf
        jr z,.tk                ; 0: at once
        dec hl
        sbc hl,de               ; (carry is clear)
.tk:    call c,.tk1
    ld hl,(ec_x)
        dec hl
        dec hl
        ld (ec_x),hl
        pop hl
        pop bc
        djnz .t
        ret
; a tick at ec_x for ea_nx, and its label where there is room
.tk1:   ld b,ECH_Y0+116
.tl:    push bc
        ld a,1
        call ech_dot
        pop bc
        inc b
        ld a,b
        cp ECH_Y0+121
        jr c,.tl
        ld hl,(ea_nx)
        push hl
        ld de,(ea_st)
        add hl,de
        ld (ea_nx),hl
        pop hl
        ld b,3
.d8:    srl h
        rr l
        djnz .d8                ; metres
        ld c,2                  ; its length: 0M, 50M, 500M, 1000M
        ld a,l
        or h
        jr z,.ln
        inc c
        ld de,100
        call .cp
        jr c,.ln
        inc c
        ld de,1000
        call .cp
        jr c,.ln
        inc c
.ln:    ld a,c
        dec a
        ld (ea_ln),a
        push hl
        ld hl,(ec_x)
        srl h
        rr l
        srl l
        srl l
        ld a,c
        srl a
        ld b,a
        ld a,l
        sub b
        pop hl
        cp 4
        ret c                   ; over the scale's column
        ld b,a                  ; B = column
        add a,c
        ld c,a
        ld a,(ea_lc)
        dec a
        cp c
        ret c                   ; it would touch the last one
        ld a,b
        ld (ea_lc),a
        ld c,b
        ld b,20
        push hl
        call at_panel
        ld a,1
        ld (txt_fg),a
        dec a
        ld (txt_bg),a
        pop hl
        ld a,(ea_ln)
        ld b,a
        call pnum
        ld de,s_m
        jp pstr
.cp:    push hl
        or a
        sbc hl,de
        pop hl
        ret
ea_stp: dw 50*8,100*8,200*8,500*8,1000*8,2000*8
ea_hi:  dw 0
ea_bs:  dw 0
ea_pt:  dw 0
ea_dl:  dw 0
ea_rt:  dw 0
ea_st:  dw 0
ea_nx:  dw 0
ea_ix:  db 0
ea_rm:  db 0
ea_lc:  db 0
ea_ln:  db 0

ec_foot:
        ld a,9
        ld b,22
        ld e,1
        call ech_ctxt
        ld a,8
        ld b,24
        ld e,1
        call ech_ctxt
        ld a,11
        ld b,23
        ld e,1
        call ech_ctxt
.wt:    call wait_frame         ; as screen.asm scr_wait, with the zoom keys (its
        call kbd_edges          ; scr_hook is no use here: yc_hl maps code2 on return)
        call music_tick
        call ec_key
        KEYHIT K_ESC
        jp nz,scr_close
        ld a,(scr_xk)           ; the key that opened the page
        cp 10
        jr nc,.nx
        ld e,a
        ld d,0
        ld hl,kpress
        add hl,de
        ld a,(scr_xk+1)
        and (hl)
        jp nz,scr_close
.nx:    KEYHIT K_SPACE
        jr nz,.sw
        KEYHIT K_ENTER
        jr z,.wt
.sw:
        ld a,(echo_on)          ; SPACE / ENTER: switch it
        xor 1
        ld (echo_on),a
        xor a
        ld (echo_cnt),a         ; first sample tells the water under the keel
        MAPSEG SEG_PN
        call ech_hdr            ; only the two state rows change
        jp .wt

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

; T / ERASE while the page waits for a key
ec_key: ld hl,ech_z
        ld c,(hl)
        KEYHIT K_T
        jr z,.nt
        ld a,(hl)
        cp 3
        jr nc,.nt
        inc (hl)
.nt:    KEYHIT K_ERASE
        jr z,.ne
        ld a,(hl)
        or a
        jr z,.ne
        dec (hl)
.ne:    ld a,(hl)
        cp c
        ret z
        MAPSEG SEG_PN
        ld bc,48*256+128        ; the paper with its scale
        call vclear_rows
        jp ec_plot

; the window: division, lines per metre, first metre.  It begins one division above
; us, or at our division if only that brings the bottom (the last sample) into it
ec_win: ld a,(ech_z)
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,ec_ztab
        add hl,bc
        ld a,(hl)
        ld (ec_st),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (ec_f),de
        ld c,a                  ; C = division
        ld a,(sub_depth+1)
        ld b,-1
.dv:    inc b
        sub c
        jr nc,.dv
        xor a                   ; B = the division we are in
        inc b
        jr .mm
.m:     add a,c
.mm:    djnz .m
        ld e,a                  ; its first metre
        sub c
        jr nc,.a
        xor a
.a:     ld d,a                  ; D = top
        ld a,(echo_n)
        or a
        jr z,.t
        push de
        ld a,(echo_pos)
        dec a
        and ECHO_N-1
        ld l,a
        ld h,0
        add hl,hl
        ld de,echo_buf
        add hl,de
        pop de
        ld a,c
        add a,a
        add a,a
        add a,c
        ld b,a                  ; B = the whole window
        ld a,(hl)
        sub e
        jr c,.t
        cp b
        jr nc,.t                ; too deep for either
        ld a,(hl)
        sub d
        cp b
        jr c,.t
        ld d,e
.t:     ld a,c                  ; not beyond 250 m
        add a,a
        add a,a
        add a,c
        neg
        add a,250
        cp d
        jr c,.s
        ld a,d
.s:     ld (ec_top),a
        ret
ec_ztab: db 50
        dw 123                  ; 256 * lines per metre
        db 25
        dw 246
        db 10
        dw 614
        db 5
        dw 1229

; A = depth (m) -> C: on the paper, A = y = ECH_Y0 + (depth - top) * scale (a
; division = 24 lines); NC: outside the window
ech_y:  ld hl,ec_top
        sub (hl)
        ccf
        ret nc
        ld l,a                  ; more than five divisions?
        ld a,(ec_st)
        ld h,a
        add a,a
        add a,a
        add a,h
        cp l
        ccf
        ret nc
        ld a,l
        ld de,(ec_f)
        call mul16x8
        ld a,h
        add a,ECH_Y0
        scf
        ret
ec_st:  db 0
ec_top: db 0
ec_f:   dw 0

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
