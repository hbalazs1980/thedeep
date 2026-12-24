; =====================================================================
;  Drawing helpers for speed (page 0/1, 2026-12-23, Balázs: "nézd át, hogy
;  nem lehetne-e valahol esetleg gyorsítani?")
; =====================================================================
; panel row 13 (SEG_VA, NICK_PROW = panel row 24 while FC is mapped):
; RADAR lamp red while transmitting, ECHO lamp red while the sounder pings
; (drawn when they change, else every 32nd loop: the panel may have been reloaded)
rad_lamps:
        ld a,(rad_tx)
        add a,a
        ld hl,echo_on
        or (hl)
        ld hl,rl_last
        cp (hl)
        ld (hl),a
        jr nz,.go
        ld a,(loop_cnt)
        and 31
        ret nz
.go:
        ld a,(cur_p3)
        push af
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld a,(rad_tx)
        ld c,6
        call .one
        ld a,(echo_on)
        ld c,25
        call .one
        pop af
        ld (cur_p3),a
        out (0xB3),a
        ret
.one:   or a
        ld a,C_RED
        jr nz,.on
        ld a,C_BLACK
.on:    ld b,(NICK_PROW&0x3FFF)/640
        jp lamp
rl_last:    db 0xFF

; ---------------------------------------------------------------------
; one source row of a ship that is wholly inside the view (rs_fast), HL =
; its span count, A = spans (from draw_ship_row, view.asm): the row address
; once, the scale table holds x + (rs_left & 3), so a span needs no 16-bit
; clipping.  About three times as fast as hline per span (2026-12-23).
; ---------------------------------------------------------------------
fast_row:
        push ix
        ld ixl,a
        inc hl
        push hl
        ld a,(rs_y)
        ld hl,hl_ymin
        cp (hl)
        jr nc,.t1
        ld (hl),a
.t1:    inc hl
        cp (hl)
        jr c,.t2
        ld (hl),a
.t2:    ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(rs_b0)            ; rs_left / 4
        ld l,a
        ld h,0
        add hl,de
        ld (.adr+1),hl
        pop hl
.sp:    ld d,high scl_tab
        ld a,(hl)
        inc hl
        add a,low scl_tab
        ld e,a
        ld a,(de)
        ld b,a                  ; B = x0
        ld a,(hl)
        inc hl
        add a,low scl_tab
        ld e,a
        ld a,(de)
        ld c,a                  ; C = x1 (exclusive)
        ld e,(hl)               ; colour
        inc hl
        push hl
.mj:    jr .nm                  ; (fast_chk sets the distance: 0 = mirrored)
        ld a,(rs_fm)            ; mirrored: L - x (both with the shift)
        ld d,a
        sub c
        ld l,a
        ld a,d
        sub b
        ld c,a
        ld b,l
.nm:    ld a,c
        cp b
        jr z,.one               ; at least one pixel
        dec c                   ; C = last pixel
.one:   ld h,high tbl_colpat
        ld a,e
        add a,low tbl_colpat
        ld l,a
        ld e,(hl)               ; E = pattern
        ld h,high tbl_lmask
        ld a,c
        and 3
        add a,low tbl_rmask
        ld l,a
        ld d,(hl)               ; D = right mask
        ld a,b
        and 3
        add a,low tbl_lmask
        ld l,a
        ld a,(hl)               ; left mask
        ld (.lm+1),a
        srl b
        srl b
        srl c
        srl c
        ld a,c
        sub b
        ld c,a                  ; bytes after the first
        ld a,b
.adr:   ld hl,0
        add a,l
        ld l,a
        jr nc,.nc
        inc h
.nc:    ld b,d
        ld a,c
.lm:    ld c,0
        call hl_span            ; video.asm
        pop hl
        dec ixl
        jp nz,.sp
        pop ix
        ret
        ASSERT high scl_tab == high (scl_tab+128)
; BC = 2 * length (kept) -> HL = 256 * shift, rs_fast (render_ship)
fast_chk:
        xor a
        ld (rs_fast),a
        ld hl,(rs_left)
        bit 7,h
        jr nz,.no
        ld de,(rs_l)
        add hl,de
        ld de,-320
        add hl,de
        jr c,.no                ; reaches the right edge
        ld a,(rs_left)
        and 3
        ld h,a
        ld l,0
        ld a,(rs_l)
        add a,h
        jr c,.no
        add a,h
        ld (rs_fm),a
        ld a,(rs_mir)
        dec a                   ; 1 = mirrored
        jr z,.m
        ld a,fast_row.nm-fast_row.mj-2
.m:     ld (fast_row.mj+1),a
        ld a,1
        ld (rs_fast),a
        ret
.no:    ld hl,0
        ret
pl_n:       db 0                ; port_lbl (train.asm): pictures that still need the text
pl_z:       db 0xFF             ; its zoom
rs_fast:    db 0
rs_fm:      db 0
vs_sw:      db 0                ; the ship sort swapped something (view.asm)

; vfill (video.asm): one column of bytes
vf_col:   ; A = byte mask, HL = top byte, B = rows
        ld d,a
        ld a,(vf_c)
        add a,low tbl_colpat
        ld e,a
        ld a,d
        ld d,high tbl_colpat
        ld c,a
        ld a,(de)
        and c
        ld e,a                  ; E = pattern
        ld a,c
        cpl
        ld c,a                  ; C = keep mask
        ld a,b                  ; four rows a turn, B' counts (2026-12-23;
        ld b,e                  ; the interrupt does not use BC' DE' HL')
        ld de,ROWB
        exx
        ld c,a
        and 3
        ld b,a
        exx
        jr z,.g
.s:     ld a,(hl)
        and c
        or b
        ld (hl),a
        add hl,de
        exx
        dec b
        exx
        jr nz,.s
.g:     exx
        ld a,c
        srl a
        srl a
        ld b,a
        exx
        ret z
.l:
        DUP 4
        ld a,(hl)
        and c
        or b
        ld (hl),a
        add hl,de
        EDUP
        exx
        dec b
        exx
        jr nz,.l
        ret

; IX = ship: NZ if it is one of the enemies the mission sends us to: the whole
; convoy (it is found when any of it is seen, Balázs 2026-12-23), in a
; submarine hunt the submarine
en_near:
        ld a,(mis_rec+MR_TYPE)
        cp MT_SUB
        jp z,is_target
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.no
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jr nc,.no
        or a
        ret
.no:    xor a
        ret

; hl_span (video.asm): D >= 32 middle bytes from HL, E = pattern, C = right mask.
; Pushed from the top down; an interrupt only writes its return address below
; SP, so the first two bytes are filled by hand at the end.
hl_wide:
        ld (.hl+1),hl
        ld a,l
        add a,d
        ld l,a
        jr nc,.nc
        inc h
.nc:    ld (.end+1),hl
        ld (.sp+1),sp
        ld a,d
        ld d,e
        srl a
        jr nc,.ev
        dec hl
        ld (hl),e
.ev:    ld sp,hl
        dec a                   ; the last word by hand
        ld b,a
        and 7
        jr z,.bl
.o:     push de
        dec a
        jr nz,.o
.bl:    srl b
        srl b
        srl b
.l:
        DUP 8
        push de
        EDUP
        djnz .l
.sp:    ld sp,0
.hl:    ld hl,0
        ld (hl),e
        inc hl
        ld (hl),e
.end:   ld hl,0
        ld a,e
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
        ret

; the screws of the nearest ship under water (extp.asm prop_scan): one beat per
; prop_per frames, dying away -> E, D = left, right volume, HL = noise clock
prop_beat:
        ld de,0
        ld a,(pic_on)
        ld hl,title_mode
        or (hl)
        ret nz
        ld hl,prop_ph
        inc (hl)
        ld a,(hl)
        inc hl                  ; prop_per
        cp (hl)
        ld b,(hl)
        jr c,.r
        dec hl
        xor a
        ld (hl),a
.r:     ld de,(prop_vl)
        srl a
        bit 4,b                 ; slow beat (16 frames or more): it rings twice as long
        jr z,.f
        srl a
.f:     ld hl,(prop_frq)
        ld b,a
        inc b
        jr .d
.h:     srl e
        srl d
.d:     djnz .h
        ret

prop_ph:    db 0
prop_per:   db 10
prop_vl:    dw 0                ; left, right
prop_frq:   dw 0

; moved here: no room before the tables (tbl_sin stays at 0x4100)
; A = random byte (16-bit xorshift)
rnd:
        push hl
        ld hl,(rnd_state)
        ld a,h
        rra
        ld a,l
        rra
        xor h
        ld h,a
        ld a,l
        rra
        ld a,h
        rra
        xor l
        ld l,a
        xor h
        ld h,a
        ld (rnd_state),hl
        pop hl
        ret

; A = tour: load engine + texts and run it -> A = 1 if skipped
tour_one:
        push af
        ld a,(seg_y)
        ld b,a
        ld a,D_TOURC
        ld hl,WIN+(tx_block-0x8000)
        call dat_load
        pop af
        add a,a
        add a,D_TOUR0_EN+1      ; HU entry (entries: tourN_en, tourN_hu)
        ld hl,lang
        sub (hl)
        ld b,a
        ld a,(seg_y)
        ld c,a
        ld a,b
        ld b,c
        ld hl,WIN+(TOUR_TXT-0x8000)
        call dat_load
        call map_y
        call tour_main
        jp map_x                ; keeps AF
tr_seen:    db 0
tr_last:    db 0xFF
tr_wait:    db 0
