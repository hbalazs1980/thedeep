; =====================================================================
;  cabin instrument panel: dials, tube gauges, lamps, chart table, status
;  static background is pre-rendered (tools/panel_gfx.py, RLE) and a copy
;  of rows 0..95 is kept at PN_COPY to restore what needles/marks covered
; =====================================================================
MAP_X0      equ 224
MAP_CX      equ 272
MAP_CY      equ 48
PN_COPY     equ WIN+0x2080          ; copy of panel rows 0..95 (FD segment)
PN_COPY_ROWS equ 96
PN_COPY_FULL equ 48                 ; rows 0..47 whole (dials), 48..95 only the chart's 24 bytes:
PN_COPY2    equ PN_COPY+PN_COPY_FULL*ROWB
PN_COPY_END equ PN_COPY2+(PN_COPY_ROWS-PN_COPY_FULL)*(ROWB-MAP_X0/4) ; the extp overlay follows
DIAL_CY     equ 28
NEEDLE_L    equ 16
TUBE_W      equ 40          ; (56 until 2026-12-19: BALLASZT needs 8 columns)
C_STEEL     equ 0
C_CREAM     equ 1
C_BLACK     equ 2
C_RED       equ 3

panel_init:
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        xor a                   ; D_PANEL = 0
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        ld a,D_EXTP             ; the patrol-view overlay behind the bitmap
        ld b,SEG_PN
        ld hl,extp
        call dat_load
        ld a,D_SUBT             ; the torpedoes' wakes (subt.asm)
        ld hl,subt
        call .va
        ld a,D_SUBU
        ld hl,subu
        call .va
        ld a,(lang)             ; row 13 (RADAR / ECHO lamps) and the row gaps
        add a,D_PROW_HU
        ld hl,WIN+(NICK_PROW&0x3FFF)
        call .va
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ; labels in the current language
        ld hl,panel_labels
.lb:    ld a,(hl)
        cp 0xFF
        jr z,.lbe
        ld b,a
        inc hl
        ld c,(hl)
        inc hl
        ld a,(hl)
        ld (txt_fg),a
        inc hl
        ld a,(hl)
        ld (txt_bg),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        push de
        call at_panel
        pop de
        call pstr
        pop hl
        jr .lb
.lbe:   ; keep a clean copy
        ld hl,WIN
        ld de,PN_COPY
        ld bc,PN_COPY_FULL*ROWB
        ldir
        ld a,PN_COPY_ROWS-PN_COPY_FULL ; below the dials only the cabin chart changes
.cp:    ld c,MAP_X0/4           ; (B = 0)
        add hl,bc
        ld c,ROWB-MAP_X0/4
        ldir
        dec a
        jr nz,.cp
        xor a
        ld (map_frame),a
        ld (mp_cnt),a
        ld hl,dials
        ld de,DL_SIZE
        ld b,4
.dv:    ld (hl),a               ; invalidate
        add hl,de
        djnz .dv
        ld a,16                 ; draw every gauge once
        ld (ps_force),a
        ret
.va:    ld b,SEG_VA
        jp dat_load

; row, col, fg, bg, string
panel_labels:
        db 7,0,C_CREAM,C_BLACK : dw pl_depth
        db 7,7,C_CREAM,C_BLACK : dw pl_speed
        db 7,14,C_CREAM,C_BLACK : dw pl_head
        db 8,0,C_BLACK,C_STEEL : dw pl_batt
        db 9,0,C_BLACK,C_STEEL : dw pl_air
        db 10,0,C_BLACK,C_STEEL : dw pl_oxy
        db 8,13,C_BLACK,C_STEEL : dw pl_fuel
        db 9,13,C_BLACK,C_STEEL : dw pl_ball
        db 10,13,C_BLACK,C_STEEL : dw pl_dmg
        db 11,0,C_BLACK,C_STEEL : dw pl_torp
        db 11,12,C_BLACK,C_STEEL : dw pl_rud
        db 11,22,C_BLACK,C_STEEL : dw pl_time
        db 12,0,C_BLACK,C_STEEL : dw pl_diesel
        db 12,8,C_BLACK,C_STEEL : dw pl_elec
        db 12,14,C_BLACK,C_STEEL : dw pl_comp
        db 12,21,C_BLACK,C_STEEL : dw pl_peri
        db 0xFF

; one step per frame
panel_step:
        ld a,(panel_phase)
        inc a
        and 15
        ld (panel_phase),a
        cp 12
        call c,ps_chk           ; nothing changed on that gauge: fast.asm
        ret c
        push af
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ld a,C_CREAM
        ld (txt_fg),a
        ld a,C_BLACK
        ld (txt_bg),a
        pop af
        add a,a
        ld l,a
        ld h,0
        ld de,ps_table
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)

ps_table:
        dw ps_depth, ps_speed, ps_compass, ps_tele
        dw ps_bat, ps_air, ps_oxy, ps_fuel
        dw ps_ball, ps_dmg, ps_torp, ps_lamps
        dw draw_map, status_bar_c, msg_tick, engine_sound

; ---------------------------------------------------------------------
; dials. struct: +0 valid, +1 angle, +2 cx, +3 counter col,
;                +4 bbox byte x0, +5 bytes, +6 y0, +7 rows
DL_SIZE     equ 8
dials:
        db 0,0,28,2, 0,0,0,0
        db 0,0,84,9, 0,0,0,0
        db 0,0,140,16, 0,0,0,0
        db 0,0,196,0, 0,0,0,0

ps_depth:
        ld a,(sub_depth+1)
        push af
        ld e,a
        ld d,0
        ld a,197
        call mul16x8
        ld a,h
        add a,160
        ld ix,dials
        call dial_needle
        pop af
        ld l,a
        ld h,0
        ld b,3
        jr dial_counter

ps_speed:
        ld hl,(sub_spd)
        call abs_hl
        push hl
        ex de,hl
        ld a,52
        call mul16x8            ; C:HL = spd*52 ; >>10 = 13 units/kn (dial 0..15 kn)
        ld a,h
        srl c
        rra
        srl c
        rra
        ld b,a
        ld a,c
        or a
        ld a,b
        jr nz,.cap
        cp 196
        jr c,.ok
.cap:   ld a,196
.ok:    add a,160
        ld ix,dials+DL_SIZE
        call dial_needle
        pop hl
        ld l,h
        ld h,0
        ld b,3
        jr dial_counter

ps_compass:
        ld a,(sub_head+1)
        ld ix,dials+2*DL_SIZE
        call dial_needle
        ld bc,5*256+15          ; row 5, a window of five characters: "050,3"
        call at_panel
        push ix
        ld hl,(sub_head)
        call deg_str
        xor a                   ; no degree sign here
        ld (num_buf+6),a
        call pstr
        pop ix
        jr dial_hub

; HL = value, B = digits, IX = dial: counter on text row 5
dial_counter:
        ld a,(ix+3)
        ld c,a
        push hl
        push bc
        ld b,5
        call at_panel
        pop bc
        pop hl
        push ix
        call pnum
        pop ix
        ; needle may cross the counter: draw it again on top
dial_hub:
        ld a,(ix+0)
        or a
        ret z
        ld a,(ix+1)
        jp needle_draw

ps_tele:
        ld a,(telegraph)
        ld e,a
        ld d,0
        ld hl,tel_angles
        add hl,de
        ld a,(hl)
        ld ix,dials+3*DL_SIZE
        call dial_needle
        ld b,7
        ld c,22
        call at_panel
        ld a,(telegraph)
        add a,a
        ld l,a
        ld h,0
        ld de,tel_names
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr
tel_names:  dw s_tel0,s_tel1,s_tel2,s_tel3,s_tel4
tel_angles: db 256-71, 256-36, 0, 36, 71

; IX = dial, A = new angle: erase old needle (restore), draw new one
dial_needle:
        ld b,a
        ld a,(ix+0)
        or a
        jr z,.new
        ld a,(ix+1)
        cp b
        ret z                   ; unchanged
        push bc
        ld b,(ix+6)
        ld c,(ix+7)
        ld e,(ix+4)
        ld d,(ix+5)
        call restore_rect
        pop bc
.new:   ld (ix+0),1
        ld (ix+1),b
        ld a,b
        call needle_draw
        ; bounding box (bytes / rows) incl. hub
        ld a,(nd_x0)
        ld b,a
        ld a,(nd_x1)
        cp b
        jr nc,.o1
        ld c,b
        ld b,a
        ld a,c
.o1:    ; B = min x, A = max x
        inc a
        srl a
        srl a
        ld c,a
        ld a,b
        dec a
        srl a
        srl a
        ld (ix+4),a
        ld b,a
        ld a,c
        sub b
        inc a
        ld (ix+5),a
        ld a,(nd_y1)
        cp DIAL_CY-1
        jr c,.up
        ld (ix+6),DIAL_CY-1
        sub DIAL_CY-1-2
        ld (ix+7),a             ; rows = y1 - (cy-1) + 2
        ret
.up:    dec a
        ld (ix+6),a
        ld b,a
        ld a,DIAL_CY+2
        sub b
        ld (ix+7),a
        ret

; A = angle, IX = dial: draw needle (red) + hub (black)
needle_draw:
        ld (nd_ang),a
        ld l,(ix+2)
        ld h,DIAL_CY
        ld (nd_x0),hl           ; and nd_y0
        call sin_a
        ld hl,NEEDLE_L
        call mulsin
        ld a,(ix+2)
        add a,l
        ld (nd_x1),a
        ld a,(nd_ang)
        call cos_a
        ld hl,NEEDLE_L
        call mulsin
        ld a,DIAL_CY
        sub l
        ld (nd_y1),a
        ld a,C_RED
        call draw_line
        ; hub
        ld a,(ix+2)
        dec a
        ld e,a
        ld d,0
        add a,3
        ld l,a
        ld h,d
        ld b,DIAL_CY-1
        ld c,3
        ld a,C_BLACK
        jp fill_box

; Bresenham line in the mapped panel: nd_x0,nd_y0 -> nd_x1,nd_y1, colour A
draw_line:
        ld (ln_col),a
        ld hl,(nd_x0)           ; and nd_y0
        ld (ln_x),hl
        ld a,(nd_x1)
        ld hl,nd_x0
        sub (hl)
        ld c,1
        jr nc,.dxp
        neg
        ld c,0xFF
.dxp:   ld (ln_dx),a
        ld a,c
        ld (ln_sx),a
        ld a,(nd_y1)
        ld hl,nd_y0
        sub (hl)
        ld c,1
        jr nc,.dyp
        neg
        ld c,0xFF
.dyp:   ld (ln_dy),a
        ld a,c
        ld (ln_sy),a
        ; err = dx - dy
        ld a,(ln_dx)
        ld l,a
        ld h,0
        ld a,(ln_dy)
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ld (ln_err),hl
.lp:    ld de,(ln_x)            ; and ln_y
        ld b,d
        ld d,0
        ld a,(ln_col)
        call pset
        ld a,(ln_x)
        ld hl,nd_x1
        cp (hl)
        jr nz,.go
        ld a,(ln_y)
        ld hl,nd_y1
        cp (hl)
        ret z
.go:    ld hl,(ln_err)
        add hl,hl               ; e2
        push hl
        ; if e2 > -dy  (e2 + dy > 0): err -= dy, x += sx
        ld a,(ln_dy)
        ld e,a
        ld d,0
        add hl,de
        bit 7,h
        jr nz,.nx
        ld a,h
        or l
        jr z,.nx
        ld hl,(ln_err)
        or a
        sbc hl,de
        ld (ln_err),hl
        ld a,(ln_sx)
        ld hl,ln_x
        add a,(hl)
        ld (hl),a
.nx:    pop hl
        ; if e2 < dx: err += dx, y += sy
        ld a,(ln_dx)
        ld e,a
        ld d,0
        or a
        sbc hl,de
        bit 7,h
        jr z,.lp
        ld hl,(ln_err)
        add hl,de
        ld (ln_err),hl
        ld a,(ln_sy)
        ld hl,ln_y
        add a,(hl)
        ld (hl),a
        jr .lp

; ---------------------------------------------------------------------
; glass tube gauges: rows 8..10, two columns
ps_bat:     ld a,(battery+1)
            ld b,8
            ld hl,52
            jr tube_low
ps_air:     ld a,(air)
            ld b,9
            ld hl,52
            jr tube_low
ps_oxy:     ld a,(oxygen+1)
            ld b,10
            ld hl,52
            jr tube_low
ps_fuel:    ld a,(fuel+1)
            ld b,8
            ld hl,172
            jr tube_low
ps_ball:    ld a,(ballast)
            ld b,9
            ld hl,172
            ld c,C_CREAM
            call draw_tube
            ld b,9*8+2              ; red mark: neutral trim (ballast 128)
            ld c,4
            ld de,172+20
            ld hl,172+22
            ld a,C_RED
            jp fill_box
ps_dmg:     ld a,(damage)
            ld c,a
            add a,a
            add a,c
            srl a                   ; *1.5
            add a,c                 ; ~ *2.5
            jr nc,.k
            ld a,255
.k:         cpl                     ; ÁLLAPOT / STATE: full = intact (Balázs
            ld b,10                 ; 2026-12-27: the 100 % of the D page is the
            ld hl,172               ; condition, not the damage)
            ld c,C_CREAM
            cp 156
            jr nc,draw_tube
            ld c,C_RED
            jr draw_tube
tube_low:   ld c,C_CREAM
            cp 40
            jr nc,draw_tube
            ld c,C_RED
; A = value 0..255, B = panel row, C = colour, HL = inner x0
draw_tube:
        ld (db_x0),hl
        push bc
        ; px = v*5/32 (0..39 of TUBE_W 40)
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld de,(db_x0)
        add hl,de
        ld (db_px),hl
        pop bc
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,2
        ld b,a
        ld (db_y),a
        ld a,c
        ld c,4
        ld hl,(db_px)
        call fill_box
        ld a,(db_y)
        ld b,a
        ld c,4
        ld hl,(db_x0)
        ld de,TUBE_W
        add hl,de
        ld de,(db_px)
        ld a,C_BLACK
        jp fill_box

; A = colour, C = text column, B = text row: light the lamp in that cell
lamp:
        push af
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,2
        ld b,a
        ld l,c
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        inc hl
        inc hl
        ld d,h
        ld e,l
        inc hl
        inc hl
        inc hl
        inc hl
        ld c,4
        pop af
        jp fill_box

ps_torp:
        ld hl,tubes
        ld c,5
        ld b,4
.lp:    push bc
        push hl
        ld a,(hl)
        or a
        ld a,C_BLACK
        jr z,.p
        ld a,(hl)
        cp 255
        ld a,C_CREAM
        jr z,.p
        ld a,C_RED
.p:     ld b,11
        call lamp
        pop hl
        pop bc
        inc hl
        inc c
        djnz .lp
        ld b,11
        ld c,9
        call at_panel
        ld a,(tdepth)
        ld e,a
        ld d,0
        ld hl,s_tdep
        add hl,de
        ld a,(hl)
        call pchar
        ld a,(reserve)
        ld l,a
        ld h,0
        ld b,1
        jp pnum

ps_lamps:
        ; rudder
        ld b,11
        ld c,17
        call at_panel
        ld a,(rudder)
        or a
        ld de,rud_c
        jr z,.p
        ld de,rud_r
        jp p,.p
        ld de,rud_l
.p:     call pstr
        ld a,(planes)           ; dive planes held: arrow in the middle
        or a
        jr z,.np
        ld b,11
        ld c,19
        call at_panel
        ld a,(planes)
        add a,a
        ld a,CH_UP              ; -2 = rise
        jr c,.pu
        ld a,CH_DOWN
.pu:    call pchar
.np:    ; engine lamps
        ld a,(engine)
        or a
        ld a,C_RED
        jr nz,.d1
        ld a,C_BLACK
.d1:    ld b,12
        ld c,6
        call lamp
        ld a,(engine)
        or a
        ld a,C_CREAM
        jr z,.d2
        ld a,C_BLACK
.d2:    ld b,12
        ld c,12
        call lamp
        ld a,(compressor)
        or a
        ld a,C_CREAM
        jr nz,.d3
        ld a,C_BLACK
.d3:    ld b,12
        ld c,19
        call lamp
        ld a,(peri_up)
        or a
        ld a,C_CREAM
        jr nz,.d4
        ld a,C_BLACK
.d4:    ld b,12
        ld c,25
        call lamp
        ; time scale (sim.asm ts_show: at once when T or M is pressed)
        ld hl,ps_ts             ; code3 (gun.asm)
        jp yc_hl
; data for code2 ps_ts / gun_draw (kept in page 0/1 for code2 room)
rud_c:  db ' ',' ',CH_BAR,' ',' ',0
rud_l:  db CH_LEFT,CH_LEFT,CH_BAR,' ',' ',0
rud_r:  db ' ',' ',CH_BAR,CH_RIGHT,CH_RIGHT,0
ts_chars:   db 'X1X4X81632'
ms_km:      db 3,12,98
nd_ang:     db 0
nd_x0:      db 0
nd_y0:      db 0
nd_x1:      db 0
nd_y1:      db 0
ln_col:     db 0
ln_x:       db 0
ln_y:       db 0
ln_dx:      db 0
ln_dy:      db 0
ln_sx:      db 0
ln_sy:      db 0
ln_err:     dw 0
db_x0:      dw 0

; ---------------------------------------------------------------------
draw_map:
        ; nothing blinks: first gone through without drawing (limit 0), only
        ; the sum of the marks is made; when it is the old one all is there
        ; (deep test 2027-01-02, as the TAB chart in BUILD 366)
        xor a
        call .lm
        ld a,200
        call map_redraw.lim
        ld hl,(mp_h)
        ld de,(mp_h0)
        ld (mp_h0),hl
        or a
        sbc hl,de
        ld a,(map_frame)
        dec a
        or h
        or l
        ret z
        ; erase marks drawn last time (restore chart background)
        ld hl,mp_list
        ld a,(mp_cnt)
        or a
        jr z,.ee
        ld b,a
.el:    push bc
        ld b,(hl)               ; y
        inc hl
        ld a,(hl)               ; x0 - 64
        inc hl
        ld c,(hl)               ; size
        inc hl
        push hl
        ; bytes: x0>>2 .. (x0+size-1)>>2
        ld e,a
        dec c
        add a,c
        rra
        srl a
        inc c
        srl e
        srl e
        sub e
        inc a
        ld d,a
        ld a,16
        add a,e
        ld e,a
        call restore_rect
        pop hl
        pop bc
        djnz .el
.ee:    xor a
        ld (mp_cnt),a
        ld a,(map_frame)
        or a
        jr nz,.fr
        inc a
        ld (map_frame),a
        ld b,0
        ld c,96
        ld e,MAP_X0/4
        ld d,(320-MAP_X0)/4
        call restore_rect
.fr:    jr .dr
.lm:    call map_redraw.lim     ; view2.asm (code2)
        ld h,a
        ld l,a
        ld (mp_h),hl
.dr:    ; origin & shift
        ld a,(map_scale)
        ld e,a
        ld d,0
        ld hl,map_shifts
        add hl,de
        ld a,(hl)
        ld (mp_shift),a
        ld a,e
        cp 2
        jr z,.whole
        ld hl,(sub_x)
        ld (mp_ox),hl
        ld hl,(sub_y)
        ld (mp_oy),hl
        jr .org
.whole: ld hl,32000
        ld de,32000
        call dr_sub
        ld (mp_ox),hl
        ld (mp_oy),de
        ; area border (64 km = 64 px)
        ld b,16
        call .ln
        ld b,79
        call .ln
.org:   ; port
        ld hl,PORT_X
        ld de,PORT_Y
        call dr_sub
        ld a,C_BLACK
        ld c,2
        call map_plot
        ; ships
        ld ix,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        call map_see            ; weapons.asm (code2)
        jr z,.sn
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ld a,C_STEEL
        ld c,1
        jr z,.sp
        ld c,3
        ld a,TF_ALLY
        call ty_flag
        ld a,C_STEEL            ; friendly: grey-green
        jr nz,.sp
        ld a,(ix+SH_TYPE)
        cp T_HOSP
        jr z,.hosp
        call is_target
        jr z,.nt
        push hl
        push de
        ld a,C_BLACK            ; mission target: black frame
        ld c,5
        call map_plot
        pop de
        pop hl
.nt:    ld a,TF_ESCORT
        call ty_flag
        ld a,C_RED              ; enemy: red, warships bigger
        ld c,3
        jr nz,.sp
        ld c,2
.sp:    call map_plot
.sn:    pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .sl
        jr .torps
.hosp:  ; hospital ship: red cross (a red 5x5 square with cream corners)
        ld a,C_RED
        ld c,5
        call map_plot
        call map_cross
        jr .sn
.torps: call map_torps            ; code2 weapons.asm: torpedoes, the plane
        jp map_needles          ; convrep.asm: the sub, heading + view direction
.ln:    ld de,MAP_CX-32
        ld hl,MAP_CX+32
        ld a,C_BLACK
        jp hline

; cabin chart ray: B = dots (3 px apart, from the sub's mark)
; (convrep.asm map_ray stores A into mr_a1 / mr_a2 and C into mr_c first)
mr_loop:
.l:     push bc
        ld a,b
        add a,a
        add a,b
        ld l,a
        ld h,0
        ld (mp_len),hl
mr_a1:  ld a,0
        call sin_a
        ld hl,(mp_len)
        call mulsin
        ld de,(mp_px)           ; (the sub's: map_needles)
        add hl,de
        ld (mp_tx),hl
mr_a2:  ld a,0
        call cos_a
        neg
        ld hl,(mp_len)
        call mulsin
        ld de,(mp_py)
        add hl,de
        ld b,l
        ld de,(mp_tx)
mr_c:   ld a,0
        call map_pset
        pop bc
        djnz mr_loop
        ret

map_shifts: db 5,7,10

; HL = world x, DE = world y, A = colour, C = size (1..3)
map_plot:
        ld (mp_col),a
        ld a,c
        ld (mp_size),a
        push de
        ld de,(mp_ox)
        call mp_shift_hl
        ld de,MAP_CX
        add hl,de
        ld (mp_px),hl
        pop hl
        ld de,(mp_oy)
        call mp_shift_hl
        ld de,MAP_CY
        add hl,de
        ld (mp_py),hl
        ; clip: x 226..316, y 2..92
        ld hl,(mp_px)
        ld de,226
        or a
        sbc hl,de
        ret c
        ld de,316-226
        or a
        sbc hl,de
        ret nc
        ld hl,(mp_py)
        ld a,h
        or a
        ret nz
        ld a,l
        cp 2
        ret c
        cp 93
        ret nc
        ; draw size x size box centred
        ld a,(mp_size)
        srl a
        ld c,a
        ld a,l
        sub c
        ld b,a
        ld hl,(mp_px)
        ld e,c
        ld d,0
        or a
        sbc hl,de
        ex de,hl
        ld a,(mp_size)
        ld c,a
        call mp_record
        ld l,a
        ld h,0
        add hl,de
        ld a,(mp_col)
        jp fill_box

; after map_plot of a 5x5 box: cut its corners in cream -> a cross (skipped if clipped)
map_cross:
        ld hl,(mp_px)
        ld de,228
        or a
        sbc hl,de
        ret c
        ld de,314-228
        or a
        sbc hl,de
        ret nc
        ld hl,(mp_py)
        ld a,h
        or a
        ret nz
        ld a,l
        cp 4
        ret c
        cp 91
        ret nc
        sub 2
        ld b,a
        call .pair
        ld a,(mp_py)
        inc a
        ld b,a
.pair:  ld hl,(mp_px)
        dec hl
        dec hl
        call .c
        ld hl,(mp_px)
        inc hl
.c:     push bc
        ld d,h
        ld e,l
        inc hl
        inc hl
        ld c,2
        ld a,C_CREAM
        call fill_box
        pop bc
        ret

; remember mark B=y, DE=x0, C=size for erasing (keeps A, regs)
mp_record:
        push af
        push hl
        ld hl,(mp_h)
        add hl,hl
        ld a,(mp_col)
        adc a,l
        xor b
        ld l,a
        ld a,h
        xor e
        add a,c
        ld h,a
        ld (mp_h),hl
        ld a,(hline_lim+1)      ; nothing is drawn now
        or a
        jr z,.x
        ld a,(mp_cnt)
        cp MP_MAX
        jr nc,.f
        ld l,a
        inc a
        ld (mp_cnt),a
        ld a,l
        add a,a
        add a,l
        ld l,a
        ld h,0
        push de
        ld de,mp_list
        add hl,de
        pop de
        ld (hl),b
        inc hl
        ld a,e
        sub 64
        ld (hl),a
        inc hl
        ld (hl),c
.x:     pop hl
        pop af
        ret
.f:     xor a                   ; too many to remember: next time the whole
        ld (map_frame),a        ; chart is restored
        jr .x
mp_shift_hl:                    ; (HL - DE) >> mp_shift
        call dsub
        ld a,(mp_shift)
        ld b,a
.s:     sra h
        rr l
        djnz .s
        ret

; DE = x, B = y (clipped)
map_pset:
        ld (mp_col),a
        push de
        ld hl,225
        or a
        sbc hl,de
        pop de
        ret nc
        push de
        ld hl,316
        or a
        sbc hl,de
        pop de
        ret c
        ld a,b
        cp 2
        ret c
        cp 93
        ret nc
        ld c,1
        call mp_record
        ld a,(mp_col)
        jp pset

; cabin chart: the plane's red 3 x 1 bar around the last map_plot point
; (called from code2 weapons.asm map_torps)
map_bar3:
        ld a,(mp_py)
        ld b,a                  ; map_pset keeps B
        ld de,(mp_px)
        dec de
        call .p
        inc de
        inc de
.p:     ld a,C_RED
        push de
        call map_pset
        pop de
        ret

; ---------------------------------------------------------------------
; full redraw (after the screen was rebuilt)
status_bar:
        call stat_inval
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld hl,WIN+(NICK_STAT&0x3FFF)
        ld de,WIN+(NICK_STAT&0x3FFF)+1
        ld bc,10*ROWB-1
        ld (hl),0
        ldir
; redraw only the characters that changed (panel_step, every 16th loop)
status_bar_c:
        ld hl,stat_sh
        ld (lbl_ptr),hl
        ld a,1
        ld (lbl_on),a
        call .draw
        xor a
        ld (lbl_on),a
        ret
.draw:  ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        xor a
        ld (txt_bg),a
        ld a,2
        ld (txt_fg),a
        ld c,0
        call .at
        ld de,s_name
        call pstr
        ld a,1
        ld (txt_fg),a
        ld c,9
        call .at
        ld de,s_daypre
        call pstr
        ld a,(clk_day)
        inc a
        ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,s_day
        call pstr
        ld c,17
        call .at
        call pr_clk
        ; our place on the chart in whole km, seen in every view (Balázs 2026-12-31:
        ; "A hajó koordinátái látszódjanak")
        ld c,23
        call .at
        xor a
        call own_co
        ld a,' '
        call pchar
        ld a,1
        call own_co
        ld c,31
        call .at
        ld de,s_sunk
        call pstr
        ld a,3
        ld (txt_fg),a
        ld hl,(score_t)
        ld de,100
        call mul_hl_de
        ld b,5
        jp pnum
.at:    call at_status
        ld hl,(txt_ptr)
        ld de,ROWB
        add hl,de
        ld (txt_ptr),hl
        ret
; "23:09"
pr_clk: ld a,(clk_hour)
        call .n
        ld a,':'
        call pchar
        ld a,(clk_min)
.n:     ld l,a
        ld h,0
        ld b,2
        jp pnum0
; our reckoned place, km from the chart's south-west corner.  A = 0: "K24" (east),
; 1: "É31" (north); bit 7: tenths too, "K24,3"
own_co: push af
        ld hl,(sub_x)
        ld de,(sub_y)
        call dr_add
        pop af
        push af
        ld bc,s_ne
        rrca
        jr nc,.e
        inc bc
        ld hl,64000
        sbc hl,de               ; (1 m off: carry)
.e:     ld a,(bc)
        push hl
        call pchar
        pop hl
        ld de,100
        call div16
        ld de,10
        call div16              ; A = the rest (DE < 256)
        pop de                  ; D = flags
        ld e,a
        push de
        ld b,2
        call pnum0
        pop de
        bit 7,d
        ret z
        push de
        ld a,(lang)
        or a
        ld a,','
        jr z,.c
        ld a,'.'
.c:     call pchar
        pop de
        ld a,e
        add a,'0'
        jp pchar

; forget the status line shadow (first B = 40 columns, or 8 from stat_inval8)
stat_inval:
        ld b,40
stat_inv_b:
        ld hl,stat_sh
.l:     ld (hl),0xFF
        inc hl
        djnz .l
        ret

; ---------------------------------------------------------------------
; DE = message, A = colour (1 yellow, 2 red, 3 cyan)
post_msg:
        ; the same fixed message again while it is still shown: keep it longer
        ld c,a
        ld hl,(msg_timer)
        ld a,h
        or l
        jr z,.new
        ld a,(pm_col)
        cp c
        jr nz,.new
        ld hl,(pm_last)
        or a
        sbc hl,de
        jr nz,.new
        ld hl,-str_block
        add hl,de
        push de
        ld de,STR_LEN           ; only strings of the string block (fixed text)
        or a
        sbc hl,de
        pop de
        jr nc,.new
        ld hl,300
        ld (msg_timer),hl
        xor a                   ; shown again: no new radio log entry
        ld (rl_cap+1),a
        ; leave the text cursor after it, as a fresh post would: callers may
        ; append (a number, a name) in the same colour
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld hl,WIN+(NICK_MSG&0x3FFF)+ROWB
.ln:    ld a,(de)
        or a
        jr z,.e
        inc de
        inc hl
        inc hl
        jr .ln
.e:     ld (txt_ptr),hl
        ld a,c
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ret
.new:   ld (pm_last),de
        ld a,c
        ld (pm_col),a
        call rl_post            ; radio message: new radio log entry
        push de
        call msg_clr
        ld c,0
        call at_msg
        ld hl,(txt_ptr)
        ld de,ROWB
        add hl,de
        ld (txt_ptr),hl
        ld a,(pm_col)
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        pop de
        call pstr
        ld hl,300
        ld (msg_timer),hl
        ret

msg_tick:
        ld hl,(msg_timer)
        ld a,h
        or l
        ret z
        ld de,16
        or a
        sbc hl,de
        jr nc,.s
        ld hl,0
.s:     ld (msg_timer),hl
        ld a,h
        or l
        ret nz
msg_clr:                        ; blank the message row (post_msg too)
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld hl,WIN+(NICK_MSG&0x3FFF)
        ld de,WIN+(NICK_MSG&0x3FFF)+1
        ld bc,10*ROWB-1
        ld (hl),0
        ldir
        ret

; ---------------------------------------------------------------------
engine_sound:
        ld a,(sub_spd+1)
        bit 7,a
        jr z,.p
        neg
.p:     ld b,a                  ; kn
        ld a,(engine)
        or a
        jr z,.el
        ; diesel: loud low rumble, thumping with the revolutions
        ld a,b
        srl a
        neg
        add a,13
        cp 4
        jr nc,.pk
        ld a,4
.pk:    ld (engine_pulse),a
        ld a,b
        add a,a
        add a,14
        ld (engine_vol),a
        ld a,b
        add a,a
        add a,a
        ld c,a
        ld a,220
        sub c
        jr .fq
.el:    xor a
        ld (engine_pulse),a
        ld a,b
        add a,a
        ld (engine_vol),a
        ld a,b
        add a,a
        add a,a
        ld c,a
        ld a,90
        sub c
.fq:    ld l,a
        ld h,0
        ld (engine_frq),hl
        jp prop_go              ; screws of a ship near us (allies.asm)

db_px:      dw 0
db_y:       db 0
pm_last:    dw 0
pm_col:     db 0
mp_shift:   db 0
mp_ox:      dw 0
mp_oy:      dw 0
mp_px:      dw 0
mp_py:      dw 0
mp_col:     db 0
mp_size:    db 0
mp_len:     dw 0
mp_tx:      dw 0
mp_h:       dw 0                ; sum of the marks, of those on the chart
mp_h0:      dw 0
MP_MAX      equ 37
mp_cnt:     db 0
map_frame:  db 0
mp_list:    ds MP_MAX*3+1
