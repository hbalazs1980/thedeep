; =====================================================================
;  Replay of the patrol on the chart (BUILD 295, Balázs 2026-12-24): DAT
;  overlay repc over tx_block, stub rep_page in trail.asm.  Draws the land
;  with the chart's own code2 routines (xc_hl), then the route point by
;  point with the events; the legend at the right counts them.
;  SPACE: to the end, then on; R: again; ESC: leave.
; =====================================================================
rp_entry:
        ld a,(game_mode)
        or a                    ; GM_TUT
        ret z
        ld a,(rt_n)             ; not a minute at sea
        cp 2
        ret c
.again: call rp_page
        call rp_run
.key:   call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_R
        jr nz,.again
        KEYHIT K_ESC
        jr nz,tq_page
        KEYHIT K_SPACE
        jr nz,tq_page
        KEYHIT K_ENTER
        jr z,.key
        ; fall through: the torpedo analysis
        INCLUDE "torpq.asm"

; ---- the page: land, frame, legend
rp_page:
        call rp_box
        xor a
        call scr_open
        ld hl,scr_pal
        ld b,SCR_BANDS
.p:     ld (hl),MAP_C0
        inc hl
        ld (hl),MAP_C1
        inc hl
        ld (hl),MAP_C2
        inc hl
        ld (hl),MAP_C3
        inc hl
        djnz .p
        call scr_lpt
        MAPSEG SEG_PN
        call .win               ; the chart's variables (code2) through page 3
        ld hl,map_zs+0x4000
        ld b,(hl)               ; the player's own zoom comes back afterwards
        ld a,(rp_zs)
        ld (hl),a
        ld a,b
        ld (rp_oz),a
        ld hl,(rp_cx)
        ld (map_cx+0x4000),hl
        ld hl,(rp_cy)
        ld (map_cy+0x4000),hl
        xor a
        ld (map_fol+0x4000),a
        inc a
        ld (ml_full+0x4000),a
        call .uw
        ld hl,map_origin
        call xc_hl
        ld hl,map_land
        call xc_hl
        call .win
        ld hl,(map_ox+0x4000)
        ld (rp_ox),hl
        ld hl,(map_oy+0x4000)
        ld (rp_oy),hl
        ld a,(rp_oz)
        ld (map_zs+0x4000),a
        ld hl,0xFFFF            ; the TAB chart is drawn whole next time
        ld (ml_lox+0x4000),hl
        call .uw
        ld b,0                  ; frame
        call .fl
        ld b,191
        call .fl
        ld h,PORT_X>>8          ; Malta harbour: white square, sand middle
        ld l,PORT_Y>>8
        call rp_xy
        jr c,.nh
        call rp_harb
.nh:    ; ---- the right side
        ld de,rp_t1_hu
        ld b,1
        ld a,2
        call rp_txt
        ld hl,rp_cnt
        ld b,TE_N
        xor a
.z:     ld (hl),a
        inc hl
        djnz .z
.l:     push af                 ; A = event type: mark, name, 0
        call rp_leg
        ld a,1
        call rp_ln
        pop af
        inc a
        cp TE_N
        jr c,.l
        ld a,206
        ld (rp_mx),a
        ld a,19*8+3
        ld (rp_my),a
        call rp_harb
        ld de,rp_hb_hu
        ld b,19
        ld a,1
        call rp_tx2
        ld b,21*8+3             ; scale: 24 px
        ld de,202
        ld hl,226
        ld a,1
        call hline
        ld b,21
        ld c,29
        call at_panel
        ld a,1
        ld (txt_fg),a
        ld a,(rp_zs)
        ld e,a
        ld d,0
        ld hl,.sc
        add hl,de
        ld a,(hl)
        call pchar
        ld de,s_km
        call pstr
        ld de,rp_k_hu
        call ov_lang
        ld b,24
        ld a,2
        jp scr_ctext
.sc:    db "8421"
.fl:    ld de,0
        ld hl,196
        ld a,1
        jp hline
.win:   di
        ld a,(seg_x)
        out (0xB3),a
        ret
.uw:    ld a,(cur_p3)
        out (0xB3),a
        ei
        ret

; B = row, A = colour, DE = pair: from column 25 (rp_txt) or 27 (rp_tx2)
rp_txt: ld c,25
        jr rp_tx
rp_tx2: ld c,27
rp_tx:  call ov_lang
        jp scr_text

; legend line of event A: B = its row
rp_row: add a,a
        add a,5
        ld b,a
        ret
; its mark
rp_leg: ld (rp_ty),a
        call rp_row
        add a,a
        add a,a
        add a,a
        add a,3
        ld (rp_my),a
        ld a,206
        ld (rp_mx),a
        jp rp_mark
; its name and count in colour A (event rp_ty)
rp_ln:  ld (txt_fg),a
        push af
        ld a,(rp_ty)
        ld hl,rp_nm
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(rp_ty)
        call rp_row
        pop af
        push bc
        call rp_tx2
        pop bc
        ld c,38
        call at_panel
        ld a,(rp_ty)
        ld e,a
        ld d,0
        ld hl,rp_cnt
        add hl,de
        ld l,(hl)
        ld h,d
        ld b,2
        jp pnum
rp_nm:  dw rp_e0_hu, rp_e1_hu, rp_e2_hu, rp_e3_hu, rp_e4_hu, rp_e5_hu, rp_e6_hu

; ---- zoom and centre from the bounding box of the route
rp_box: ld hl,rt_p
        ld a,(rt_n)
        ld b,a
        ld de,0xFF00            ; D = min, E = max: x
        push bc
        call .mm
        pop bc
        push de
        ld hl,rt_p+1
        ld de,0xFF00
        call .mm
        pop hl                  ; H, L = min, max x; D, E: y
        ld a,l
        sub h
        ld c,a
        ld a,e
        sub d
        cp c
        jr nc,.big
        ld a,c
.big:   add a,6                 ; the longer side with a margin
        jr nc,.b1
        ld a,255
.b1:    ld c,3                  ; X8: 32 units of 256 m
        ld b,32
.z:     cp b
        jr c,.zd
        sla b
        dec c
        jr z,.zd
        jr .z
.zd:    ld b,a
        ld a,c
        ld (rp_zs),a
        call .mid
        ld (rp_cx),hl
        ex de,hl
        call .mid
        ld (rp_cy),hl
        ret
.mid:   ld a,h                  ; HL = (H + L) * 64: the middle in 2 m units
        ld h,0
        ld b,h
        ld c,a
        add hl,bc
        ld b,6
.m:     add hl,hl
        djnz .m
        ret
.mm:    ld a,(hl)
        cp d
        jr nc,.a
        ld d,a
.a:     cp e
        jr c,.b
        ld e,a
.b:     inc hl
        inc hl
        djnz .mm
        ret

; H, L = x, y (256 m) -> rp_mx, rp_my = its pixel; carry: off the chart
rp_xy:  push hl
        ld l,h
        ld de,(rp_ox)
        call .ax
        ld (rp_mx),a
        pop hl
        ret c
        ld de,(rp_oy)
        call .ax
        ld (rp_my),a
        ret
.ax:    ld h,l                  ; the middle of the 256 m square: L * 128 + 64
        ld l,0
        srl h
        rr l
        ld a,l
        or 64
        ld l,a
        or a
        sbc hl,de
        ret c
        ld a,(rp_zs)
        or a
        jr z,.a0
        ld b,a
.s:     add hl,hl
        ret c
        djnz .s
.a0:    bit 7,h
        scf
        ret nz
        ld d,0                  ; H.L (0..127) * 3 / 2
        ld a,l
        rlca
        ld a,h
        adc a,a                 ; H.L * 2 (0..255)
        ld e,a
        srl a
        srl a
        ld l,a                  ; * 3/4
        ld a,e
        sub l
        add a,MAP_PX
        or a
        ret

; ---- the run
rp_run: xor a
        ld (rp_i),a
        ld (rp_ei),a
        ld (rp_sk),a
        dec a
        ld (rp_last),a
        ld hl,600               ; the whole route in about 12 s, a point at
        ld a,(rt_n)             ; most 25 frames
        ld e,a
        ld d,0
        call div16
        ld a,h
        or a
        ld a,25
        jr nz,.d
        cp l
        jr c,.d
        ld a,l
.d:     ld (rp_dl),a
        ld a,(rt_n)             ; time of the first point: the end minus
        dec a                   ; the others
        ld l,a
        ld h,0
        ld a,(rt_iv)
        ld e,a
        ld d,h
        call mul_hl_de
        ex de,hl
        ld hl,(mis_elapsed)
        or a
        sbc hl,de
        jr nc,.t0
        ld hl,0
.t0:    ld (rp_t),hl
        call rp_pt              ; the first point
        ld (rp_x0),hl
.lp:    call rp_time
        call rp_evs
        ld a,(rp_dl)
        call rp_wait
        ld hl,(rp_t)
        ld a,(rt_iv)
        ld e,a
        ld d,0
        add hl,de
        ld (rp_t),hl
        ld hl,rp_i
        inc (hl)
        ld a,(rt_n)
        cp (hl)
        jr z,.end
        call rp_pt
        call rp_line
        jr .lp
.end:   ld hl,(mis_elapsed)     ; to where the boat is now
        ld (rp_t),hl
        call rp_time
        ld a,(sub_x+1)
        ld h,a
        ld a,(sub_y+1)
        ld l,a
        call rp_xy
        jr c,.ne
        ld hl,(rp_mx)
        call rp_line
.ne:    ld a,0xFF               ; events after the last point
        ld (rp_i),a
        call rp_evs
        xor a                   ; every mark again: the route crossed some
        ld (rp_ei),a
.m:     ld hl,rt_en
        cp (hl)
        jr nc,.boat
        call rp_evp
        call rp_mark
        ld hl,rp_ei
        inc (hl)
        ld a,(hl)
        jr .m
.boat:  ld de,(rp_x0)           ; the boat: a white dot with a red ring
        ld a,d
        ld d,0
        dec e
        dec e
        ld h,d
        ld l,e
        ld bc,5
        add hl,bc
        sub 2
        ld b,a
        ld c,5
        push bc
        push de
        ld a,3
        push hl
        call fill_box
        pop hl
        pop de
        pop bc
        inc b
        inc de
        dec hl
        ld c,3
        ld a,2
        jp fill_box

; point rp_i -> HL = its pixel (L = x, H = y), also rp_mx, rp_my
rp_pt:  ld a,(rp_i)
        ld l,a
        ld h,0
        add hl,hl
        ld de,rt_p
        add hl,de
        ld a,(hl)
        inc hl
        ld l,(hl)
        ld h,a
        call rp_xy
        ld hl,(rp_mx)
        ret

; the events up to point rp_i (point number <= it: they came after it)
rp_evs: ld a,(rp_ei)
        ld hl,rt_en
        cp (hl)
        ret nc
        call rp_evp
        ld a,(rp_i)
        inc a
        jr z,.go                ; the end: all of them
        cp c
        ret c
.go:    call rp_mark
        ld hl,rp_ty
        ld e,(hl)
        ld d,0
        ld hl,rp_cnt
        add hl,de
        inc (hl)
        ld a,(rp_last)          ; the last one's line white again, this red
        cp 0xFF
        jr z,.nl
        ld c,a
        ld a,e
        push af
        ld a,c
        ld (rp_ty),a
        ld a,1
        call rp_ln
        pop af
        ld (rp_ty),a
.nl:    ld a,(rp_ty)
        ld (rp_last),a
        ld a,3
        call rp_ln
        ld a,(rp_sk)
        or a
        call z,xc_beep
        ld a,12
        call rp_wait
        ld hl,rp_ei
        inc (hl)
        jr rp_evs
; event A -> C = its point, rp_ty, rp_mx, rp_my
rp_evp: ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld de,rt_ev
        add hl,de
        ld c,(hl)
        inc hl
        ld a,(hl)
        ld (rp_ty),a
        inc hl
        ld a,(hl)
        inc hl
        ld l,(hl)
        ld h,a
        push bc
        call rp_xy
        pop bc
        ret nc
        ld a,8                  ; a ship sunk off the shown part: top corner
        ld (rp_mx),a
        ld (rp_my),a
        ret

; mark rp_ty centred on (rp_mx, rp_my), kept inside the chart
rp_mark:
        ld a,(rp_ty)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,rp_gl
        add hl,de
        ld a,(hl)
        ld (.c+1),a
        inc hl
        ld a,(rp_mx)
        cp 6
        jr nc,.x1
        ld a,6
.x1:    cp 190
        jr c,.x2
        cp 200                  ; (the legend's marks are at 206)
        jr nc,.x2
        ld a,189
.x2:    sub 3
        ld e,a
        ld a,(rp_my)
        cp 5
        jr nc,.y1
        ld a,5
.y1:    cp 187
        jr c,.y2
        ld a,186
.y2:    sub 3
        ld b,a
        ld c,7
.r:     ld a,(hl)
        inc hl
        push hl
        push de
.b:     add a,a
        jr nc,.n
        push af
        push bc
        push de
        ld d,0
.c:     ld a,0
        call pset
        pop de
        pop bc
        pop af
.n:     inc e
        or a
        jr nz,.b
        pop de
        pop hl
        inc b
        dec c
        jr nz,.r
        ret
; colour, 7 rows of 7 pixels (bit 7 = left)
rp_gl:  db 2, 0x00,0x00,0x38,0x38,0x38,0x00,0x00        ; torpedo: dot
        db 3, 0x82,0xC6,0x6C,0x38,0x6C,0xC6,0x82        ; merchant: X
        db 3, 0xFE,0xC6,0xAA,0x92,0xAA,0xC6,0xFE        ; warship: boxed X
        db 2, 0x10,0x10,0xFE,0xFE,0x10,0x38,0x10        ; aircraft
        db 1, 0x92,0x54,0x00,0xD6,0x00,0x54,0x92        ; damage: burst
        db 2, 0x40,0x7C,0x7E,0x7C,0x40,0x40,0x40        ; main task: flag
        db 1, 0x10,0x10,0xFE,0x7C,0x38,0x6C,0x44        ; bonus task: star

; harbour mark: white square, sand middle
rp_harb:
        ld bc,0x0307
        ld a,2
        call .b
        ld bc,0x0103
        ld a,1
.b:     push af                 ; B = half, C = size, A = colour
        ld a,(rp_mx)
        sub b
        ld e,a
        ld d,0
        ld a,(rp_my)
        sub b
        ld b,a
        ld l,c
        ld h,d
        add hl,de
        pop af
        jp fill_box

; dotted line from (rp_x0) to HL (L = x, H = y), which becomes rp_x0
rp_line:
        ld de,(rp_x0)
        ld a,l
        ld bc,rp_sx
        call .df
        ld (rp_dx),a
        ld a,h
        ld e,d
        ld bc,rp_sy
        call .df
        ld (rp_dy),a
        ld hl,rp_dx
        cp (hl)
        jr nc,.m
        ld a,(hl)
.m:     or a
        ret z
        ld (rp_st),a
        ld b,a
        srl a
        ld (rp_ex),a
        ld (rp_ey),a
.l:     push bc
        ld hl,rp_ex
        ld de,rp_dx
        ld ix,rp_x0
        call .ad
        ld hl,rp_ey
        ld de,rp_dy
        inc ix
        call .ad
        ld hl,rp_ph             ; every second pixel
        inc (hl)
        bit 0,(hl)
        jr z,.nd
        ld de,(rp_x0)
        ld b,d
        ld d,0
        ld a,2
        call pset
.nd:    pop bc
        djnz .l
        ret
.df:    sub e                   ; A - E -> A = |d|, (BC) = its sign
        push af
        sbc a,a
        or 1
        ld (bc),a
        pop af
        ret nc
        neg
        ret
.ad:    ld a,(de)               ; error += d; over the steps: one pixel
        add a,(hl)
        jr c,.o
        ld (hl),a
        ld a,(rp_st)
        dec a
        cp (hl)
        ret nc
        ld a,(hl)
.o:     ld c,a
        ld a,(rp_st)
        ld b,a
        ld a,c
        sub b
        ld (hl),a
        inc de                  ; rp_sx / rp_sy after rp_dx / rp_dy
        ld a,(de)
        add a,(ix+0)
        ld (ix+0),a
        ret

; elapsed time, row 3
rp_time:
        ld de,rp_t2_hu
        ld b,3
        ld a,1
        call rp_txt
        ld a,3
        ld (txt_fg),a
        ld hl,(rp_t)
        ld de,60
        call div16
        push hl
        ld b,3
        call pnum
        ld a,':'
        call pchar
        pop hl                  ; minutes = the rest
        ld de,60
        call mul_hl_de
        ex de,hl
        ld hl,(rp_t)
        or a
        sbc hl,de
        ld b,2
        jp pnum0

; A frames; SPACE / ENTER / ESC: no more waiting
rp_wait:
        ld b,a
.l:     ld a,(rp_sk)
        or a
        ret nz
        push bc
        call wait_frame
        call kbd_edges
        call music_tick
        pop bc
        KEYHIT K_ESC
        jr nz,.s
        KEYHIT K_ENTER
        jr nz,.s
        KEYHIT K_SPACE
        jr z,.n
.s:     ld a,1
        ld (rp_sk),a
        ret
.n:     djnz .l
        ret

rp_zs:  db 0
rp_oz:  db 0
rp_cx:  dw 0
rp_cy:  dw 0
rp_ox:  dw 0
rp_oy:  dw 0
rp_mx:  db 0                    ; rp_my must follow
rp_my:  db 0
rp_x0:  dw 0
rp_dx:  db 0                    ; rp_sx must follow
rp_sx:  db 0
rp_dy:  db 0
rp_sy:  db 0
rp_st:  db 0
rp_ex:  db 0
rp_ey:  db 0
rp_ph:  db 0
rp_i:   db 0
rp_ei:  db 0
rp_ty:  db 0
rp_last: db 0
rp_sk:  db 0
rp_dl:  db 0
rp_t:   dw 0
rp_cnt: ds TE_N
