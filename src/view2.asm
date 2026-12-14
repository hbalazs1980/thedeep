; =====================================================================
;  view shapes (periscope / bridge / binoculars), outside view,
;  full-screen chart with compass rose   (page 2 extension)
; =====================================================================
VS_PERI     equ 0
VS_RECT     equ 1
VS_BINO     equ 2

; choose the eyepiece shape for the current situation
view_shape_check:
        ld b,VS_RECT
        ld a,(ext_view)
        or a
        jr nz,.set
        ld b,VS_PERI
        ld a,(view_mode)
        or a
        jr nz,.set
        ld a,(sub_depth+1)
        cp 2
        jr c,.surf
        xor a
        ld (bino),a
        jr .set
.surf:  ld b,VS_RECT
        ld a,(bino)
        or a
        jr z,.set
        ld b,VS_BINO
.set:   ld a,(cur_shape)
        cp b
        ret z
        ld a,b
        ld (cur_shape),a
; rewrite margins and LD1 of the 128 view entries in both LPTs
set_shape:
        MAPSEG SEG_VB
        ld c,0x80
        call .one
        MAPSEG SEG_VA
        ld c,0
        call .one
        ld a,2
        ld (force_full),a
        ld a,1
        ld (need_pal),a
        ret
.one:   ld ix,WIN+(LPT_E_VIEW&0x3FFF)+2
        ld hl,0                 ; y*80
        ld iy,lpt_vplm
        ld a,(cur_shape)
        cp VS_BINO
        jr nz,.t
        ld iy,bino_lm
.t:     ld b,LPT_NVIEW
.lp:    ld a,(cur_shape)
        cp VS_RECT
        ld a,LPT_LM0
        jr z,.r
        ld a,(iy+0)
.r:     ld (ix+0),a
        ld d,a
        ld a,2*LPT_LM0+40
        sub d
        ld (ix+1),a
        ld a,d
        sub LPT_LM0
        add a,a
        add a,l
        ld (ix+2),a
        ld a,h
        adc a,0
        or c
        ld (ix+3),a
        ld de,80
        add hl,de
        ld de,16
        add ix,de
        inc iy
        djnz .lp
        ret

; drawn over the periscope / bridge picture
view_overlay:
        ld a,(cur_shape)
        cp VS_RECT
        jr z,bridge_front
        cp VS_BINO
        ret nz
        ; binoculars: dark notch between the two eyepieces
        ld a,(pal_buf+3)
        or a
        jr z,.pk
        ld hl,pal_buf+3
        ld b,4
        call .blk
        ld hl,pal_buf+28*4+3
        ld b,4
        call .blk
        ld a,1
        ld (pal_req),a
.pk:    ld hl,bino_notch
        ld b,0
.nl:    ld a,(hl)
        or a
        jr z,.nn
        push hl
        push bc
        add a,a
        add a,a
        add a,a                 ; half width in pixels
        ld e,a
        ld d,0
        ld hl,160
        push hl
        add hl,de
        ex (sp),hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
        ld a,3
        call hline
        pop bc
        pop hl
.nn:    inc hl
        inc b
        ld a,b
        cp VIEW_H
        jr c,.nl
        ret
.blk:   ld (hl),0
        inc hl
        inc hl
        inc hl
        inc hl
        djnz .blk
        ret

; bridge: the front of the bridge screen at the bottom of the picture
bridge_front:
        ld a,(ext_view)
        or a
        ret nz
        ld b,121
        ld c,7
        ld a,0xF0               ; colour 1 (darkest)
        call vfill_rows
        ld b,120
        ld c,1
        ld a,0x0F               ; colour 2 rim
        jp vfill_rows

; ---------------------------------------------------------------------
; outside view: the boat from the side, surface line by depth
render_ext:
        call view_shape_check
        call map_back
        ; surface row = 64 - depth
        ld a,(sub_depth+1)
        cp 65
        ld b,0xFF
        jr nc,.ys
        ld b,a
        ld a,64
        sub b
        ld b,a
.ys:    ld a,b
        ld (ext_ys),a
        ld hl,ext_ys_old
        cp (hl)
        jr nz,.np
        ld a,(need_pal)
        or a
        jr z,.pok
.np:    ld a,(ext_ys)
        ld (hl),a
        call ext_palette
.pok:   ld a,VIEW_H
        call vclear
        ld a,255
        ld (hl_ymin),a
        xor a
        ld (hl_ymax),a
        ; wave line
        ld a,(ext_ys)
        cp VIEW_H
        jr nc,.nw
        ld b,a
        ld de,0
        ld hl,320
        ld a,3
        call hline
.nw:    ; hull
        ld hl,ext_hull
.hl:    ld a,(hl)
        cp 0x80
        jr z,.hd
        add a,64
        ld b,a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld a,(hl)
        inc hl
        push hl
        ld h,a
        ld l,c
        ex (sp),hl
        ld a,(hl)
        inc hl
        ex (sp),hl
        call hline
        pop hl
        jr .hl
.hd:    ; periscope raised
        ld a,(peri_up)
        or a
        jr z,.np2
        ld b,64-28
        ld c,12
        ld de,162
        ld hl,164
        ld a,1
        call fill_box
.np2:   ; bubbles: wake behind the stern, air when blowing
        ld a,(sub_spd+1)
        or a
        jr z,.nb
        ld b,6
.bl:    push bc
        call rnd
        and 15
        ld e,a
        ld d,0
        ld hl,62
        add hl,de
        ex de,hl
        call rnd
        and 15
        add a,58
        ld b,a
        ld a,3
        call pset
        pop bc
        djnz .bl
.nb:    ld a,(bl_blow)
        or a
        jr z,.lab
        ld b,8
.ab:    push bc
        call rnd
        and 63
        ld e,a
        ld d,0
        ld hl,130
        add hl,de
        ex de,hl
        call rnd
        and 31
        add a,24
        ld b,a
        ld a,3
        call pset
        pop bc
        djnz .ab
.lab:   ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,4
        ld c,2
        call at_rowcol
        ld de,s_vext
        call pstr
        ld a,' '
        call pchar
        ld a,(sub_depth+1)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld a,'M'
        call pchar
        jp swap_view

; band palette: sky above the surface row, water below, darker with depth
ext_palette:
        ld ix,ext_pal
        ld b,0                  ; band
.lp:    ld a,b
        add a,a
        add a,a                 ; y
        ld c,a
        ld a,(ext_ys)
        cp 0xFF
        jr z,.water
        cp c
        jr c,.water
        jr z,.water
        ; sky: colour of the top band of the time-of-day palette
        push bc
        ld a,(tod_idx)
        ld l,a
        ld h,0
        ld de,PAL_STRIDE
        call mul_hl_de
        ld de,pal_tod+4
        add hl,de
        ld a,(hl)
        pop bc
        jr .set
.water: ; depth of this band = depth + y - 64
        push bc
        ld a,(sub_depth+1)
        add a,c
        jr c,.dp
        sub 64
        jr nc,.d0
        xor a
        jr .d0
.dp:    sub 64
.d0:    srl a
        srl a
        srl a
        srl a                   ; level 0..15
        ld l,a
        ld h,0
        ld de,ext_water
        add hl,de
        ld a,(hl)
        pop bc
.set:   ld (ix+0),a
        inc ix
        inc b
        ld a,b
        cp NB_VIEW
        jr c,.lp
        ld hl,ext_pal
        ld de,ext_shared
        call set_view_palette
        xor a
        ld (need_pal),a
        ret

; hull profile: dy, x0 (word), x1 (word), colour   (x relative to 0, centre 160)
        MACRO HROW dy, x0, x1, c
            db dy
            dw 160+x0, 160+x1
            db c
        ENDM
ext_hull:
        HROW -16, -10, 12, 1        ; bridge / conning tower
        HROW -15, -12, 14, 1
        HROW -14, -12, 14, 1
        HROW -13, -12, 15, 1
        HROW -12, -12, 16, 1
        HROW -11, -13, 17, 1
        HROW -10, -14, 18, 1
        HROW -9, -16, 20, 1
        HROW -10, 30, 46, 1         ; 12-pounder gun barrel
        HROW -9, 30, 34, 1
        HROW -8, -66, 70, 2         ; casing
        HROW -7, -70, 74, 2
        HROW -6, -72, 78, 1
        HROW -5, -74, 80, 1
        HROW -4, -76, 80, 1
        HROW -3, -76, 80, 1
        HROW -2, -76, 79, 1
        HROW -1, -76, 78, 1
        HROW 0, -75, 76, 1
        HROW 1, -74, 72, 1
        HROW 2, -72, 68, 1
        HROW 3, -68, 62, 1
        HROW 4, -60, 52, 1
        HROW -4, -84, -78, 1        ; rudder / screws
        HROW -3, -84, -78, 1
        HROW -2, -83, -78, 1
        HROW -1, -83, -78, 1
        HROW 0, -82, -78, 1
        HROW 1, -82, -78, 1
        HROW 2, -82, -78, 1
        HROW -3, 70, 78, 2          ; bow planes
        db 0x80

ext_shared: db EXT_C1, EXT_C2, EXT_C3
ext_ys:     db 0
ext_ys_old: db 0xFE
ext_pal:    ds NB_VIEW

; ---------------------------------------------------------------------
; full-screen chart (TAB).  Game keeps running, view and panel are off.
MAP_PX      equ 2

map_open:
        call swap_wait
        xor a
        call scr_open
        ld hl,scr_pal
        ld b,24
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
        ; compass rose
        ld a,0
.cr:    push af
        ld b,44
        call rose_pt
        ld a,1
        call pset
        pop af
        push af
        and 31
        jr nz,.nt
        pop af
        push af
        ld b,40
        call rose_pt
        ld a,1
        call pset
        pop af
        push af
        ld b,36
        call rose_pt
        ld a,3
        call pset
.nt:    pop af
        add a,2
        jr nz,.cr
        ld hl,rose_txt
.rt:    ld a,(hl)
        cp 0xFF
        jr z,.rtd
        ld b,a
        inc hl
        ld c,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld a,2
        call scr_text
        pop hl
        jr .rt
.rtd:   ld de,s_maph
        ld b,24
        ld a,2
        call scr_ctext
        ld a,1
        ld (map_on),a
        xor a
        ld (map_t),a
        ld (rose_old),a
        jp map_draw

rose_txt:   db 0,32 : dw s_rn
            db 12,32 : dw s_rs
            db 6,25 : dw s_rw
            db 6,38 : dw s_re
            db 0xFF

; point on the compass circle: A = angle, B = radius -> DE = x, B = y
ROSE_CX     equ 260
ROSE_CY     equ 52
rose_pt:
        ld (rp_a),a
        ld a,b
        ld (rp_r),a
        ld a,(rp_a)
        call sin_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ld de,ROSE_CX
        add hl,de
        push hl
        ld a,(rp_a)
        call cos_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ex de,hl
        ld hl,ROSE_CY
        or a
        sbc hl,de
        ld b,l
        pop de
        ret
; L = signed sine, A = radius -> HL = sine*radius/128 (signed)
smul8:
        ld h,0
        bit 7,l
        jr z,.p
        ld h,0xFF
.p:     ld e,a
        ld d,0
        push hl
        pop bc
        ld hl,0
        ld a,8
.m:     add hl,hl
        sla e
        jr nc,.n
        add hl,bc
.n:     dec a
        jr nz,.m
        ; HL = sine*radius, /128 (arithmetic)
        add hl,hl
        ld l,h
        ld a,h
        rla
        sbc a,a
        ld h,a
        ret
rp_a:   db 0
rp_r:   db 0

map_close:
        xor a
        ld (map_on),a
        ld a,1
        ld (tut_flag),a
        jp scr_close

; per frame while the chart is open
map_step:
        call engine_sound
        ; redraw once a second (the chart is cleared and drawn in place)
        ld a,(map_t)
        ld b,a
        ld a,(frame_cnt)
        sub b
        cp 50
        ret c
map_draw:
        ld a,(frame_cnt)
        ld (map_t),a
        MAPSEG SEG_PN
        ; clear the chart square (rows 0..191, bytes 0..48)
        ld b,0
.cl:    push bc
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld h,d
        ld l,e
        inc de
        ld (hl),0
        ld bc,48
        ldir
        pop bc
        inc b
        ld a,b
        cp 192
        jr c,.cl
        ; frame + grid crosses every 4 km (24 px)
        ld b,0
        ld de,0
        ld hl,196
        ld a,1
        call hline
        ld b,191
        ld de,0
        ld hl,196
        ld a,1
        call hline
        ld c,0
.gy:    ld e,0
.gx:    push bc
        push de
        ld a,c
        add a,MAP_PX
        ld b,a
        ld a,e
        add a,MAP_PX
        ld e,a
        ld d,0
        ld a,1
        call pset
        pop de
        pop bc
        ld a,e
        add a,24
        ld e,a
        cp 192
        jr c,.gx
        ld a,c
        add a,24
        ld c,a
        cp 192
        jr c,.gy
        ; harbour
        ld hl,PORT_X
        ld de,PORT_Y
        call map_xy
        ld a,b
        sub 3
        ld b,a
        ld c,7
        ld hl,7
        add hl,de
        dec de
        dec de
        dec de
        ld a,1
        call fill_box
        ; ships: merchants cream, warships red (only those within 9 km)
        ld ix,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        ld a,TF_ALLY
        call ty_flag            ; friendly units: positions known by radio
        jr nz,.sk
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,9000
        or a
        sbc hl,de
        jr nc,.sn
.sk:    ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        call map_xy
        ld a,TF_ESCORT
        call ty_flag
        ld a,3
        jr nz,.dc
        ld a,TF_ALLY
        call ty_flag
        ld a,2
        jr nz,.dc
        ld a,1
.dc:    push af
        dec b
        ld c,3
        ld hl,3
        add hl,de
        dec de
        pop af
        call fill_box
.sn:    ld de,SH_SIZE
        add ix,de
        pop bc
        djnz .sl
        ; own boat: yellow with a heading line
        ld hl,(sub_x)
        ld de,(sub_y)
        call map_xy
        ld (mp_sx),de
        ld a,b
        ld (mp_sy),a
        ld c,4
        dec b
        dec b
        ld hl,4
        add hl,de
        dec de
        dec de
        ld a,2
        call fill_box
        ld b,4
.hdl:   push bc
        ld a,b
        add a,a
        add a,a
        ld (rp_r),a
        ld a,(sub_head+1)
        call sin_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ld de,(mp_sx)
        add hl,de
        push hl
        ld a,(sub_head+1)
        call cos_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ex de,hl
        ld a,(mp_sy)
        ld l,a
        ld h,0
        or a
        sbc hl,de
        ld b,l
        pop de
        ld a,2
        call pset
        pop bc
        djnz .hdl
        ; compass needle: erase old, draw new
        ld a,(rose_old)
        ld c,0
        call needle
        ld a,(sub_head+1)
        ld (rose_old),a
        ld c,2
        call needle
        ; info: time, warp, speed, depth
        ld b,15
        ld c,27
        call at_panel
        ld a,1
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld a,(clk_hour)
        ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld a,':'
        call pchar
        ld a,(clk_min)
        ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld a,' '
        call pchar
        call ts_print
        ld b,17
        ld c,27
        call at_panel
        ld a,(sub_spd+1)
        bit 7,a
        jr z,.sp
        neg
.sp:    ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,s_kn
        call pstr
        ld b,19
        ld c,27
        call at_panel
        ld a,(sub_depth+1)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld a,' '
        call pchar
        ld a,'M'
        call pchar
        ld b,21
        ld c,27
        call at_panel
        ld a,(sub_head+1)
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,FONT_DEG
        jp pchar

; needle of the compass: A = heading, C = colour
needle:
        ld (nd_h),a
        ld a,c
        ld (nd_c),a
        ld b,32
.l:     push bc
        ld a,(nd_h)
        call rose_pt
        ld a,(nd_c)
        call pset
        pop bc
        dec b
        dec b
        jr nz,.l
        ret
nd_h:   db 0
nd_c:   db 0

; world HL = x, DE = y -> DE = px x, B = px y
map_xy:
        push de
        ld a,h                  ; x / 256
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de               ; *3
        srl h
        rr l                    ; *3/2
        ld de,MAP_PX
        add hl,de
        ex (sp),hl
        ld a,h
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de
        srl h
        rr l
        ld a,l
        add a,MAP_PX
        ld b,a
        pop de
        ret

; time warp as text (X1 .. X32)
ts_print:
        ld a,'X'
        call pchar
        ld a,(time_scale)
        ld e,a
        ld d,0
        ld hl,ts_ticks
        add hl,de
        ld l,(hl)
        ld h,0
        ld b,2
        jp pnum

map_on:     db 0
map_t:      db 0
rose_old:   db 0
mp_sx:      dw 0
mp_sy:      db 0
