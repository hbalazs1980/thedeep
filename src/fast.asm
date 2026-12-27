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
        jr nz,.sp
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

; ---------------------------------------------------------------------
; arithmetic without loops (BUILD 306; math.asm has no room before the tables)
; ---------------------------------------------------------------------
; DE * A -> C:HL (unsigned 24-bit), B, DE kept.  The product grows in A:HL from
; the right while the multiplier leaves A on the left
mul16x8:
        ld hl,0
        ld c,l
        or a
        ret z
        add a,a
        jr nc,.n
        ld h,d
        ld l,e
.n:
        DUP 7
        add hl,hl
        adc a,a
        jr nc,$+5
        add hl,de
        adc a,0
        EDUP
        ld c,a
        ret

; HL / DE -> HL (unsigned; / 0 = 0xFFFF).  The carry after a step is the quotient
; bit turned over: it goes into C as it is, the whole is inverted at the end
div16:
        ld a,d
        or a
        jr z,.b
        ld c,l                  ; DE >= 256: the quotient fits in 8 bits, the
        ld l,h                  ; first 8 steps could not subtract
        ld h,0
        DUP 8
        rl c
        adc hl,hl
        sbc hl,de
        jr nc,$+3
        add hl,de
        EDUP
        rl c
        ld a,c
        cpl
        ld l,a
        ld h,0
        ret
.b:     ld b,16                 ; DE < 256: the remainder fits in A
.l:     add hl,hl
        rla
        jr c,.s
        cp e
        jr c,.n
.s:     sub e
        inc l
.n:     djnz .l
        ret

; ---------------------------------------------------------------------
; the rows of a far coast (land.asm draw_land): half width (dl_w) round (dl_xc),
; (dl_step) narrower in every row up from HORIZON-1, (dl_h) rows of colour 2
; ---------------------------------------------------------------------
ld_rows:
        ld hl,hl_ymax
        ld a,HORIZON-1
        cp (hl)
        jr c,.y1
        ld (hl),a
.y1:    dec hl
        ld a,(dl_h)
        ld b,a
        ld a,HORIZON
        sub b
        cp (hl)
        jr nc,.y2
        ld (hl),a
.y2:    ld hl,WIN+(HORIZON-1)*ROWB
        ld (.ra+1),hl
        ld a,(dl_w)
        ld h,a
        ld l,0                  ; HL = half width 8.8
.row:   push bc
        push hl
        ld l,h
        ld h,0
        call draw_land.zm
        ex de,hl
        ld hl,(dl_xc)
        push hl
        add hl,de               ; x1
        bit 7,h
        jr nz,.no
        ld bc,319
        or a
        sbc hl,bc
        jr c,.k
        ld hl,0
.k:     add hl,bc
        ex (sp),hl
        or a
        sbc hl,de               ; x0
        bit 7,h
        jr z,.p
        ld hl,0
.p:     pop de
        ex de,hl
        or a
        sbc hl,de
        jr c,.sk                ; right of the view
        add hl,de               ; HL = last pixel, DE = first
        ld b,high tbl_lmask
        ld a,l
        and 3
        add a,low tbl_rmask
        ld c,a
        ld a,(bc)
        ld (.rm+1),a
        ld a,e
        and 3
        add a,low tbl_lmask
        ld c,a
        ld a,(bc)
        ld c,a
        srl h
        rr l
        srl l
        srl d
        rr e
        srl e
        ld a,l
        sub e
.ra:    ld hl,0
        add hl,de
.rm:    ld b,0
        ld e,0x0F               ; colour 2
        call hl_span
.sk:    ld hl,(.ra+1)
        ld de,-ROWB
        add hl,de
        ld (.ra+1),hl
        pop hl
        ld de,(dl_step)
        or a
        sbc hl,de
        jr nc,.nw
        ld hl,0
.nw:    pop bc
        djnz .row
        ret
.no:    pop hl
        jr .sk

; ---------------------------------------------------------------------
; A = gauge 0..11 (panel_step): CF = its values are what it already shows, keep A.
; The panel is loaded again by panel_init only, which asks for a full round.
; ---------------------------------------------------------------------
ps_chk: push af
        add a,a
        ld l,a
        ld h,0
        ld de,ps_sig
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        call sg_cmp
        ld hl,ps_force
        ld a,(hl)
        or a
        jr z,.k
        dec (hl)
        inc c
.k:     pop de
        ld a,c
        cp 1                    ; CF: nothing new
        ld a,d
        ret
; the label row (view.asm draw_reticle): both view buffers have it already ->
; nothing to do; port_lbl makes its text in loop 0 of 8 and draws it in 0 and 1
lbl_q:  ld hl,lb_sg
        call sg_cmp
        ld hl,lb_n
        ld a,c
        or a
        jr z,.o
        ld (hl),2
.o:     ld a,(lbl_tr)           ; see-through: every time
        ld c,a
        ld a,(gs_on)
        or c
        jr nz,.d
        ld a,(loop_cnt)
        and 6
        jr z,.d
        ld a,(hl)
        or a
        ret z
        dec (hl)
.d:     jp lbl_draw
lb_n:   db 2
        db 0                    ; (the COM must not be 32502 bytes long)
lb_sg:  db 6
        dw view_brg
        db 0
        dw view_brg+1
        db 0
        dw sub_depth+1
        db 0
        dw bino
        db 0
        dw zoom
        db 0
        dw aid_map
        db 0
; land_map at cell (cd_cx), (cd_cy) -> A = 0 sea (or off the map), 1..3 land; Z
cd_look:
        ld a,(cd_cx)
        ld c,a
        ld a,(cd_cy)
        ld l,a
        or c
        cp 64
        ld a,0
        jr nc,.z                ; off the map (also -1, -2)
        ld h,a                  ; land_map is code2 data: read it via page 3
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,c
        srl a
        srl a
        ld e,a
        ld d,0
        add hl,de
        ld de,land_map+0x4000
        add hl,de
        di
        ld a,(seg_x)
        out (0xB3),a
        ld b,(hl)
        ld a,(cur_p3)
        out (0xB3),a
        ei
        ld a,c
        and 3
        ld c,a
        ld a,b
        jr z,.m
.r:     rrca
        rrca
        dec c
        jr nz,.r
.m:     and 3
.z:     or a
        ret
ps_force:   db 16               ; so many steps draw in any case
; number of values, then the address and the last value of each
ps_sig: dw .de,.sp,.co,.te,.ba,.ai,.ox,.fu,.bl,.dm,.to,.la
        MACRO PSV a
        dw a
        db 0
        ENDM
.de:    db 1
        PSV sub_depth+1
.sp:    db 2
        PSV sub_spd
        PSV sub_spd+1
.co:    db 2
        PSV sub_head
        PSV sub_head+1
.te:    db 1
        PSV telegraph
.ba:    db 1
        PSV battery+1
.ai:    db 1
        PSV air
.ox:    db 1
        PSV oxygen+1
.fu:    db 1
        PSV fuel+1
.bl:    db 1
        PSV ballast
.dm:    db 1
        PSV damage
.to:    db 6
        PSV tubes
        PSV tubes+1
        PSV tubes+2
        PSV tubes+3
        PSV reserve
        PSV tdepth
.la:    db 10
        PSV rudder
        PSV planes
        PSV engine
        PSV compressor
        PSV peri_up
        PSV time_scale
        PSV map_scale
        PSV gun_ammo
        PSV mg_rnd
        PSV mg_rnd+1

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

; a shell or a shot-down plane falls into the sea: sound, column (shell.asm)
SPL_N   equ 64                  ; frames
spl_pl: ld (sh_d),hl            ; HL = range of a plane
spl_go: ld a,HORIZON+2          ; (even row: in front of the ships)
        ld (gs_sb),a
        ld a,SPL_N
        ld (sh_spl),a
        ld b,PAN_C
        ld a,FX_SPLASH
        jp snd_play

; a column of water: HL = its middle, B = foot row, C = height (up to 44).  Row by
; row from the foot; each edge wanders by a pixel a row, drawn towards 9 pixels
; from the middle, so it is torn and boils in every picture (BUILD 319; regular
; billows looked like a fir tree); round top; white with a grey shade on the
; right, at night all grey
spout:  ld de,0x0808            ; half widths: D left, E right
.l:     dec b
        push bc
        push hl
        ld a,e
        call .st
        ld e,a
        ld a,d
        call .st
        ld d,a
        push de
        ld d,0
        push hl
        add hl,de
        ex (sp),hl
        ld e,a
        or a
        sbc hl,de
        ex de,hl                ; DE = left edge
        pop hl
        push hl
        push de
        push bc
        ld a,2
        call hline              ; all of it grey, then the lit part
        pop bc
        pop de
        call col_grey           ; (land.asm: code2 is mapped for both callers)
        pop hl
        dec hl
        dec hl
        dec hl
        ld a,3
        call nc,hline
        pop de
        pop hl
        pop bc
        dec c
        jr nz,.l
        ret
; A = half width, C = rows left -> A = that of the next row, at most 2 C
.st:    push bc
        ld b,a
        call rnd
        and 15
        inc a
        cp b
        sbc a,a
        add a,a
        add a,b
        inc a                   ; one less or one more
        ld b,a
        ld a,c
        add a,a
        cp b
        jr c,.t
        ld a,b
.t:     pop bc
        ret

; fill box: B = y, C = height, DE = x0, HL = x1(excl), A = colour
; The clipping, the masks and the address are worked out once, by hline: its
; .n is a RET meanwhile.  The rows below only repeat the span (BUILD 314).
fill_box:
        ld (fb_col),a
        dec c                   ; one row
        jp z,hline
        inc c
.lp:    push bc
        push de
        push hl
        ld hl,0xFFC9            ; RET, and a mark: not drawn yet
        ld (hline_nc.n),hl
        pop hl
        push hl
        ld a,(fb_col)
        call hline
        ld a,0x3E               ; LD A,n
        ld (hline_nc.n),a
        ld a,(hline_nc.n+1)
        inc a
        jr nz,.on
        pop hl                  ; clipped away: the next row
        pop de
        pop bc
        inc b
        dec c
        jr nz,.lp
        ret
.on:    dec a
        ld (.k+1),a
        ld (fb_a),hl
        pop hl
        pop hl
        pop hl                  ; H = y, L = height
        dec l
        ld a,(hline_lim+1)
        dec a
        sub h
        cp l
        jr nc,.f
        ld l,a
.f:     ld a,h
        add a,l                 ; the last row
        ld h,l
        push hl
        ld hl,hl_ymax
        cp (hl)
        jr c,.m
        ld (hl),a
.m:     pop af                  ; A = rows - 1
        inc a
        ld hl,(fb_a)
.r:     push af
        push hl
        push de
        push bc
.k:     ld a,0
        call hl_span
        pop bc
        pop de
        pop hl
        ld a,l
        add a,ROWB
        ld l,a
        jr nc,.c
        inc h
.c:     pop af
        dec a
        jr nz,.r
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
