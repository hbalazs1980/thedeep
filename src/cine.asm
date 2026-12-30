; =====================================================================
;  animated history scenes (Balázs 2026-12-23): before career missions
;  1, 6, 11 .. 31 and after the 35th.  DAT overlay over tx_block (cinc),
;  stub cine in logst.asm.  Data: tools/cine.py -> three DAT entries a
;  scene: zcNt (tables, events, texts; after this code), zcNb (clean
;  background + palettes + more sprites; SEG_VA 0) and zcNs (sprites;
;  SEG_VB CI_SP).  Two screens (SEG_PN and SEG_VB, picture rows only) are
;  drawn in turn: restore the old rectangles from the clean background,
;  draw the actors, then point the page LPT at the new one.
;  In: A = 0 career mission 1, 6, 11 .. starts, 0xFE replay menu,
;  7 the closing scene (career_done)
; =====================================================================
CI_BANDS equ 19
CI_H    equ CI_BANDS*8
CI_LEN  equ CI_H*ROWB           ; 12160: one picture
CI_SP   equ CI_LEN              ; sprites / palettes after it
CI_NA   equ 16                  ; actors, drawn in this order
; actor
A_ON    equ 0                   ; 0 free
A_FL    equ 1                   ; bit 0: odd x has its own frames
A_BASE  equ 2                   ; first entry in the frame table
A_NF    equ 3
A_DUR   equ 4
A_MODE  equ 5                   ; 0 loop, 1 once and gone, 2 hold the last
A_X     equ 6                   ; 1/128 pixel (160 a line): high byte = column
A_Y     equ 8                   ; 1/128 line
A_DX    equ 10
A_DY    equ 12
A_CUR   equ 14
A_CNT   equ 15
A_OLD   equ 16                  ; 2 x (offset, width, height): what is drawn
A_SIZE  equ 24
; header of zcNt
T_FRM   equ ci_data             ; frame table: dw data (bit 15: SEG_VA, bit 14: seg_x), db w, h
T_EV    equ ci_data+2           ; events
T_TXT   equ ci_data+4           ; text tables HU, EN
T_BIAS  equ ci_data+8
T_TUNE  equ ci_data+9           ; 0xFF: the finale march

; the intro (Balázs 2026-12-29: "egy olyan intro video is ami hangulatba hozza a
; jatekost", first of all, then the opening screen): scene 8, about 11 s;
; the stub dc_init starts it, PROGRESS / HISTORY plays it again
ci_first:                       ; always: HISTORY: OFF is for the career scenes only
        call ci_intro
        push hl                 ; the opening screen over this overlay (like the
        ld hl,dk_init           ; stubs in logst.asm)
        push af
        ld a,D_DCC
        jp ov_go
ci_intro:
        ld a,8
        jr ci_play
; the intro's many pictures of the boat fill the segment of code2, which is loaded
; after it (at the start: for the first time), while its last picture still stands
; the strip below the picture of the intro: A = its colour
ci_low: ld hl,scr_pal+4*CI_BANDS
        ld b,SCR_BANDS-CI_BANDS
        ld de,4
.l:     ld (hl),a
        add hl,de
        djnz .l
        ret

ci_entry:
        cp 0xFE
        jp z,ci_menu
        ld c,a
        ld a,(cin_on)
        or a
        ret z
        ld a,c
        or a
        jr nz,ci_play           ; 7: the closing scene
        ld a,(mis_no)
        ld hl,cin_last          ; the same mission again (retry, or left at the
        cp (hl)                 ; briefing): not twice
        ret z
        ld (hl),a
        ld b,0
.d:     sub 5
        jr c,.r
        inc b
        jr .d
.r:     ld a,b

; play scene A
ci_play:
        ld b,a
        add a,a
        add a,b
        add a,D_ZC0B
        ld (ci_id),a
        call music_stop
        xor a
        ld (ci_end),a
        call scr_open
        ld hl,scr_pal           ; black page, the picture part all black
        ld b,CI_BANDS*4
.bk:    ld (hl),0
        inc hl
        djnz .bk
        xor a
        call ci_low
        call scr_lpt
        ld hl,cs_src            ; (page 2 is EXOS's while it reads: the routine
        ld de,tune_buf          ; waits in the tune's place)
        ld bc,cs_end-ci_skip
        ldir
        ld hl,ci_skip           ; the scenes are at the end of THEDEEP.DAT: seek
        ld (dat_load.skip+1),hl ; instead of reading through 200-350 KB
        ld a,0xC3
        ld (dat_load.skip),a
        call .ldall
        push af
        ld a,0xCD               ; dat_load as it was: call .chunk
        ld (dat_load.skip),a
        ld hl,dat_load.chunk
        ld (dat_load.skip+1),hl
        pop af
        jp nz,ci_out
        ld hl,ci_act            ; the tune, if it is not the finale march
        ld de,tune_buf
        ld bc,TUNE_SZ
        ldir
        jr .fm
.ldall: ld a,(ci_id)            ; tables and texts first: a title while loading
        add a,2
        ld hl,ci_data
        call dat_p2
        ret nz
        xor a
        call ci_text
        ld a,(ci_id)
        inc a
        ld b,SEG_VB
        ld hl,WIN+CI_SP
        call dat_load
        ret nz
        ld a,(ci_id)
        ld b,SEG_VA
        ld hl,WIN
        call dat_load
        ret nz
        ld a,(ci_id)
        cp D_ZC8B
        jr nz,.nx
        ld a,(seg_x)
        ld b,a
        ld a,D_ZC8X
        ld hl,WIN
        call dat_load
        ret nz
.nx:    ld a,(T_TUNE)
        cp 0xFF
        ret z
        add a,D_ZTUNE0
        ld hl,ci_act
        jp dat_p2
.fm:    ld hl,ck_src            ; the kernel: page 0/1, dat_buf is free from here on
        ld de,dat_buf
        ld bc,ck_end-dat_buf
        ldir
        ld a,SEG_VB
        call .full
        ld a,SEG_PN
        call .full
        ld a,(T_BIAS)
        ld (scr_bias),a
        ld hl,WIN+CI_LEN        ; the palettes, read while SEG_VA is mapped
        ld (scr_p16),hl
        ld a,CI_BANDS
        ld (scr_n16),a
        ld a,(ci_id)
        cp D_ZC8B
        ld a,CI_SEA             ; the sea goes on to the bottom of the screen (20:39)
        push af
        call z,ci_low
        call scr_lpt
        pop af
        jr nz,.nl
        ld (WIN+(NICK_PLPT&0x3FFF)+16*(SCR_BANDS+1)+8),a    ; and in the empty lines
        ld a,CI_DIM             ; the note at the bottom: a pale blue
        ld (WIN+(NICK_PLPT&0x3FFF)+16*SCR_BANDS+9),a
.nl:    ld a,(T_TUNE)
        ld hl,tune_buf
        inc a
        jr nz,.mu
        ld hl,tune_finale
.mu:    call music_play
        ld hl,ci_act            ; no actors
        ld de,ci_act+1
        ld bc,ci_vend-ci_act-1
        ld (hl),0
        ldir
        ld hl,(T_EV)
        ld a,(hl)
        inc hl
        ld (ci_dl),a
        ld (ci_ev),hl
        ld a,(frame_cnt)
        ld (ci_lf),a
        call kbd_edges          ; forget the key that started it
        jr ci_loop
.full:  ld hl,0
        ld bc,CI_H*256+ROWB
        jp k_rs

; ---------------------------------------------------------------------
ci_loop:
        ld a,(frame_cnt)
        ld hl,ci_lf
        sub (hl)
        srl a                   ; 25 steps a second, whatever the drawing takes
        jr nz,.go
        call wait_frame
        jr ci_loop
.go:    ld b,a
        add a,a
        add a,(hl)
        ld (hl),a
.t:     push bc
        call ci_tick
        pop bc
        ld a,(ci_end)
        or a
        jr nz,ci_out
        djnz .t
        call ci_draw
        call wait_frame
        call ci_flip
        call kbd_edges
        KEYHIT K_ESC
        jr nz,ci_out
        KEYHIT K_ENTER
        jr nz,ci_out
        KEYHIT K_SPACE
        jr z,ci_loop
ci_out: call music_stop
        call snd_init
        ld a,(ci_id)
        cp D_ZC8B
        jr nz,.k
        call ci_cx              ; (at the end of the silent tune: tools/cine.py CXS)
        xor a                   ; the note away, before its row gets the page colours back
        call ci_text
.k:     xor a
        call ci_low
        xor a                   ; the picture black before the fixed colours go back
        ld (scr_n16),a
        call scr_lpt
        xor a
        ld (scr_bias),a
        ret

; dat_load's .skip while a scene is loaded: EXOS 10 moves the file pointer
; by dl_rem; a device that cannot do it falls back to reading
cs_src:
        DISP tune_buf
ci_skip:
        ld c,0
        call .ch
        jr nz,.old
        ld hl,dat_buf
        ld de,dl_rem
        ld b,3
        or a
.a:     ld a,(de)
        adc a,(hl)
        ld (hl),a
        inc hl
        inc de
        djnz .a
        ld a,(hl)
        adc a,b
        ld (hl),a
        ld c,1
.ch:    ld a,DAT_CHAN
        ld de,dat_buf
        EXOS 10
        or a
        ret
.old:   call dat_load.chunk
        jp dat_load.skip+3
cs_end:
        ENT
        ASSERT cs_end-ci_skip <= TUNE_SZ

; ---------------------------------------------------------------------
; one step: the events that are due, then move the actors
ci_tick:
.ev:    ld a,(ci_dl)
        or a
        jr nz,.mv
        ld hl,(ci_ev)
        ld a,(hl)
        inc hl
        ld de,.done
        push de
        dec a
        jp z,ce_act
        dec a
        jp z,ce_kill
        dec a
        jp z,ce_snd
        dec a
        jp z,ce_col
        dec a
        jp z,ce_txt
        dec a
        jp z,ce_mov
        dec a
        jp z,ce_swp
        dec a
        ret z                   ; 8: only a wait
        dec a
        jp z,ce_vox
        ld a,1                  ; 0: the end
        ld (ci_end),a
        pop de
        ret
.done:  ld a,(hl)
        inc hl
        ld (ci_dl),a
        ld (ci_ev),hl
        jr .ev
.mv:    dec a
        ld (ci_dl),a
        ld ix,ci_act
        ld b,CI_NA
.a:     ld a,(ix+A_ON)
        or a
        jr z,.n
        ld l,(ix+A_X)
        ld h,(ix+A_X+1)
        ld e,(ix+A_DX)
        ld d,(ix+A_DX+1)
        add hl,de
        ld (ix+A_X),l
        ld (ix+A_X+1),h
        ld l,(ix+A_Y)
        ld h,(ix+A_Y+1)
        ld e,(ix+A_DY)
        ld d,(ix+A_DY+1)
        add hl,de
        ld (ix+A_Y),l
        ld (ix+A_Y+1),h
        inc (ix+A_CNT)
        ld a,(ix+A_CNT)
        cp (ix+A_DUR)
        jr c,.n
        ld (ix+A_CNT),0
        ld a,(ix+A_CUR)
        inc a
        cp (ix+A_NF)
        jr c,.f
        ld a,(ix+A_MODE)
        cp 1
        jr c,.f                 ; loop: A = 0
        jr nz,.n                ; hold
        ld (ix+A_ON),0          ; once: gone
        jr .n
.f:     ld (ix+A_CUR),a
.n:     ld de,A_SIZE
        add ix,de
        djnz .a
        ld hl,ci_sper           ; the water: two colours change places
        ld a,(hl)
        or a
        ret z
        inc hl
        dec (hl)
        ret nz
        ld a,(ci_sper)
        ld (hl),a
        ld a,(ci_sb)
        ld b,a
        ld a,(ci_ss)
        call ci_lp
        ld a,(ci_sn)
        ld b,a
.s:     ld c,(hl)
        inc hl
        ld a,(hl)
        ld (hl),c
        dec hl
        ld (hl),a
        ld de,16
        add hl,de
        djnz .s
        ret

; band B, colour A -> HL = its byte in the page LPT (SEG_VA mapped)
ci_lp:  ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add a,24
        ld e,a
        ld d,0
        add hl,de
        ld de,WIN+(NICK_PLPT&0x3FFF)
        add hl,de
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ret

; slot A -> IX
ci_ix:  push hl
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; x 24
        ld de,ci_act
        add hl,de
        push hl
        pop ix
        pop hl
        ret

; --- events: HL = arguments -> HL after them -------------------------
ce_act: ld a,(hl)               ; slot, flags, base, frames, dur, mode, x, y, dx, dy
        inc hl
        call ci_ix
        push ix
        pop de
        ld a,1
        ld (de),a
        inc de
        ld bc,13
        ldir
        xor a
        ld (de),a
        inc de
        ld (de),a
        ret
ce_vox: ld a,(hl)               ; effect voice 0..2, pan, length, its script: into dat_buf behind
        inc hl                  ; the kernel (page 0/1: the interrupt plays it)
        push hl
        ld b,a
        inc b
        ld ix,voices-V_SIZE
        ld hl,CI_VOX-64
.v:     ld de,V_SIZE
        add ix,de
        ld e,64
        add hl,de
        djnz .v
        ex de,hl
        pop hl
        di
        ld (ix+V_PTR),e
        ld (ix+V_PTR+1),d
        ld (ix+V_LEFT),0
        ld a,(hl)
        inc hl
        ld (ix+V_PAN),a
        ld c,(hl)
        inc hl
        ldir
        ei
        ret
CI_VOX      equ dat_buf+DAT_BUFSZ-192
        ASSERT ck_end <= CI_VOX
ce_kill:
        ld a,(hl)
        inc hl
        call ci_ix
        ld (ix+A_ON),0
        ret
ce_snd: ld a,(hl)
        inc hl
        ld b,(hl)
        inc hl
        jp snd_play
ce_col: ld b,(hl)               ; first band, bands, colour index, colour
        inc hl
        ld c,(hl)
        inc hl
        ld a,(hl)
        inc hl
        push hl
        call ci_lp
        pop de
        ld a,(de)
        inc de
        push de
        ld b,c
        ld de,16
.l:     ld (hl),a
        add hl,de
        djnz .l
        pop hl
        ret
ce_txt: ld a,(hl)
        inc hl
        push hl
        call ci_text
        pop hl
        ret
ce_mov: ld a,(hl)               ; slot, dx, dy
        inc hl
        call ci_ix
        push ix
        pop de
        ld a,A_DX
        add a,e
        ld e,a
        jr nc,.n
        inc d
.n:     ld bc,4
        ldir
        ret
ce_swp: ld de,ci_sper           ; period, first band, bands, colour index
        ldi
        push hl
        ld a,1
        ld (de),a
        inc de
        pop hl
        ldi
        ldi
        ldi
        ret

; text A under the picture: lines (colour, string), 0xFF
ci_text:
        ld b,a
        ld hl,(T_TXT)
        ld a,(lang)
        or a
        jr z,.h
        ld hl,(T_TXT+2)
.h:     ld a,b
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        push de
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ld hl,WIN+CI_LEN
        ld de,WIN+CI_LEN+1
        ld bc,(SCR_BANDS-CI_BANDS)*8*ROWB-1
        ld (hl),0
        ldir
        pop de
        ld b,CI_BANDS+1
.l:     ld a,(de)
        inc de
        cp 0xFF
        ret z
        push bc
        push de
        call scr_ctext
        pop de
        pop bc
.e:     ld a,(de)
        inc de
        or a
        jr nz,.e
        inc b                   ; every other row: 20 title, 22, 24
        inc b
        jr .l

; ---------------------------------------------------------------------
; draw the hidden screen
ci_draw:
        ld a,(ci_buf)           ; 0: SEG_VB hidden, 1: SEG_PN
        or a
        ld a,SEG_VB
        ld de,A_OLD
        jr z,.b
        ld a,SEG_PN
        ld de,A_OLD+4
.b:     ld (k_seg),a
        ld ix,ci_act
        add ix,de
        push ix
        ld b,CI_NA
.r:     push bc
        ld c,(ix+2)
        ld a,c
        or a
        jr z,.rn
        ld (ix+2),0
        ld l,(ix+0)
        ld h,(ix+1)
        ld b,(ix+3)
        ld a,(k_seg)
        call k_rs
.rn:    ld de,A_SIZE
        add ix,de
        pop bc
        djnz .r
        pop iy                  ; IY = the rectangle, IX = the actor
        ld ix,ci_act
        ld b,CI_NA
.d:     push bc
        ld a,(ix+A_ON)
        or a
        call nz,.one
        ld de,A_SIZE
        add ix,de
        add iy,de
        pop bc
        djnz .d
        ret
.one:   ld a,(ix+A_CUR)
        bit 0,(ix+A_FL)
        jr z,.nf
        add a,a
        bit 7,(ix+A_X)          ; odd pixel: the shifted frame
        jr z,.nf
        inc a
.nf:    add a,(ix+A_BASE)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld de,(T_FRM)
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (ci_src),de
        ld c,(hl)               ; C = width, B = height
        inc hl
        ld b,(hl)
        ld l,(ix+A_Y)
        ld h,(ix+A_Y+1)
        add hl,hl
        ld a,h                  ; top line
        cp CI_H
        ret nc
        ld l,a                  ; x 80
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,hl
        add hl,de
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(ix+A_X+1)         ; column, signed
        ld e,a
        add a,a
        sbc a,a
        ld d,a
        push hl
        add hl,de
        ld (ci_dst),hl
        pop hl
        ld a,e
        bit 7,e
        jr z,.pos
        add a,c                 ; left of the screen: C = columns still seen
        bit 7,a
        ret nz
        or a
        ret z
        ld (iy+0),l
        ld (iy+1),h
        ld (iy+2),a
        ld (iy+3),b
        jr .slow
.pos:   cp ROWB
        ret nc
        add hl,de
        ld (iy+0),l
        ld (iy+1),h
        ld (iy+3),b
        add a,c
        cp ROWB+1
        jr c,.in
        ld a,ROWB
        sub e
        ld (iy+2),a
.slow:  ld c,e                  ; cut at an edge: byte by byte
        ld hl,(ci_src)
        ld de,(ci_dst)
        jp k_slow
.in:    ld (iy+2),c
        ld hl,(ci_src)
        ld de,(ci_dst)
        jp k_fast

; show the screen just drawn: the high address byte of the picture bands
ci_flip:
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld a,(ci_buf)
        xor 1
        ld (ci_buf),a
        ld c,0x40               ; SEG_PN = Nick 0x4000, SEG_VB = 0x8000
        jr z,.p
        ld c,0x80
.p:     ld hl,WIN+(NICK_PLPT&0x3FFF)+16+5
        ld de,16
        ld b,CI_BANDS
.l:     ld a,(hl)
        and 0x3F
        or c
        ld (hl),a
        add hl,de
        djnz .l
        ret

; ---------------------------------------------------------------------
; copied to dat_buf: maps page 2 away from under this overlay
ck_src:
        DISP dat_buf
; HL = offset, B = rows, C = bytes, A = segment: put the clean picture back
k_rs:   ld (cur_p3),a
        out (0xB3),a
        ld a,SEG_VA
        out (0xB2),a
        set 7,h
.r:     push bc
        push hl
        ld e,l
        ld d,h
        set 6,d
        ld b,0
        ldir
        pop hl
        ld bc,ROWB
        add hl,bc
        pop bc
        djnz .r
k_out:  ld a,(seg_y)
        out (0xB2),a
        ret
; HL = sprite (bit 15: in SEG_VA), DE = screen offset, B = rows
k_map:  ld a,(k_seg)
        ld (cur_p3),a
        out (0xB3),a
        ld a,d
        or 0xC0
        ld d,a
        ld a,SEG_VB
        bit 7,h
        jr z,.o
        ld a,SEG_VA
.o:     bit 6,h                 ; the intro: in the segment of code2
        jr z,.m
        ld a,(seg_x)
        res 6,h
.m:     out (0xB2),a
        set 7,h
        ret
k_fast: push ix
        call k_map
        ld ixh,b
        ld b,0
.row:   push de
.t:     ld a,(hl)
        inc hl
        or a
        jr z,.eol
        jp m,.o
        add a,e                 ; 1..7F: leave that many bytes
        ld e,a
        jr nc,.t
        inc d
        jr .t
.o:     cp 0xC0
        jr nc,.m
        and 0x3F                ; 80 + n: n bytes
        ld c,a
        ldir
        jr .t
.m:     and 0x3F
        jr z,.k
        ld b,a                  ; C0 + n: the same byte n times
        ld a,(hl)
        inc hl
.f:     ld (de),a
        inc de
        djnz .f
        jr .t
.k:     ld a,(de)               ; C0: one byte, mask and picture
        and (hl)
        inc hl
        or (hl)
        inc hl
        ld (de),a
        inc de
        jr .t
.eol:   pop de
        ex de,hl
        ld c,ROWB
        add hl,bc
        ex de,hl
        dec ixh
        jr nz,.row
        pop ix
        jr k_out
; C = the column of the first byte (signed): only 0..79 is written
k_slow: push ix
        ld ixl,c
        call k_map
        ld ixh,b
.row:   push de
        ld c,ixl
.t:     ld a,(hl)
        inc hl
        or a
        jr z,.eol
        jp m,.o
        ld b,a
        add a,c
        ld c,a
        ld a,b
        add a,e
        ld e,a
        jr nc,.t
        inc d
        jr .t
.o:     cp 0xC0
        jr nc,.m
        and 0x3F
        ld b,a
.ol:    ld a,c
        cp ROWB
        jr nc,.os
        ld a,(hl)
        ld (de),a
.os:    inc hl
        inc de
        inc c
        djnz .ol
        jr .t
.m:     and 0x3F
        jr z,.k
        ld b,a
.fl:    ld a,c
        cp ROWB
        jr nc,.fs
        ld a,(hl)
        ld (de),a
.fs:    inc de
        inc c
        djnz .fl
        inc hl
        jr .t
.k:     ld a,c
        cp ROWB
        jr nc,.ms
        ld a,(de)
        and (hl)
        inc hl
        or (hl)
        dec hl
        ld (de),a
.ms:    inc hl
        inc hl
        inc de
        inc c
        jr .t
.eol:   pop de
        ex de,hl
        ld bc,ROWB
        add hl,bc
        ex de,hl
        dec ixh
        jr nz,.row
        pop ix
        jp k_out
k_seg:  db 0
ck_end:
        ENT
        ASSERT ck_end-dat_buf <= DAT_BUFSZ

; ---------------------------------------------------------------------
; PROGRESS / CUTSCENES: the scenes seen so far in this career
ci_menu:
        ld hl,mis_no            ; the raw file: 35 after the last mission
        ld de,car_name
        ld bc,CAR_LEN
        call file_read
        ld a,(mis_no)
        cp NMIS
        jr c,.n
        xor a                   ; (career_load does the same)
        ld (mis_no),a
        ld b,8
        jr .b
.n:     ld b,1
.d:     sub 5
        jr c,.r
        inc b
        jr .d
.r:     ld a,(car_rank)         ; the last rank: the career was finished once
        cp 5
        jr c,.b
        ld b,8
.b:     ld hl,ci_def            ; items: the intro, B scenes, BACK
        inc b
        ld a,b
        ld (ci_ns),a
        inc a
        ld (hl),a
        inc hl
        ex de,hl
        ld hl,ci_names
.i:     push bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push hl
        push de
        ld e,c
        ld d,b
        call ov_lang
        ld c,e
        ld b,d
        pop de
        ld a,c
        ld (de),a
        inc de
        ld a,b
        ld (de),a
        inc de
        pop hl
        pop bc
        djnz .i
        ld hl,s_mback
        ex de,hl
        ld (hl),e
        inc hl
        ld (hl),d
        ld hl,ci_def
        ld de,z_menu_hu
        call ov_lang
        xor a
        call menu_run
        ld hl,ci_ns
        cp (hl)
        ret nc                  ; BACK, ESC
        dec a
        push af
        call m,ci_intro
        pop af
        call p,ci_play
        xor a                   ; not scr_close: it would show the game's panel
        ld (pic_on),a           ; for seconds before the menu (see dcinit.asm)
        call video_init
        ld a,2
        ld (force_full),a
        xor a
        ld (map_frame),a
        ret
ci_names:   dw z_n8_hu, z_n0_hu, z_n1_hu, z_n2_hu, z_n3_hu, z_n4_hu, z_n5_hu, z_n6_hu, z_n7_hu
        INCLUDE "gen/cinetxt.inc"

;  variables: over mis_tab (free here: the missions are loaded after the scene)
ci_def      equ mis_tab
ci_ns       equ ci_def+1+10*2
ci_id       equ ci_ns+1
ci_src      equ ci_id+1
ci_dst      equ ci_src+2
ci_lf       equ ci_dst+2
ci_ev       equ ci_lf+1
ci_dl       equ ci_ev+2
ci_act      equ ci_dl+1            ; cleared at the start, to ci_vend
ci_end      equ ci_act+CI_NA*A_SIZE
ci_buf      equ ci_end+1
ci_sper     equ ci_buf+1            ; period, counter, first band, bands, colour index
ci_sb       equ ci_sper+2
ci_sn       equ ci_sb+1
ci_ss       equ ci_sn+1
ci_vend     equ ci_ss+1
        ASSERT ci_vend <= spr_buf+4*70
ci_data:                        ; zcNt is loaded here (tools/cine.py CI_BASE)
