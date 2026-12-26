; =====================================================================
;  upper view: periscope / bridge or hydrophone (when submerged)
; =====================================================================

render_view:
        ld a,(ext_view)
        or a
        jp nz,render_ext
        ; view bearing
        ld hl,(sub_head)
        ld de,(peri_rel)
        add hl,de
        ld (view_brg),hl
        call can_see
        ld a,0
        jr nz,.m
        inc a
.m:     ld b,a
        ld a,(view_mode)
        cp b
        ld a,b
        ld (view_mode),a
        jr z,.same
        ld a,1
        ld (need_pal),a
        ld a,2
        ld (force_full),a
.same:  call view_shape_check
        ld a,(cur_shape)        ; bridge (no binoculars, no gun sight): X1
        dec a                   ; (VS_RECT; Balázs: the periscope's X4 stayed
        jr nz,.zk               ; on after surfacing)
        ld hl,gs_on
        or (hl)
        jr nz,.zk
        ld (zoom),a
.zk:
        ; flash effect
        ld a,(flash_t)
        or a
        jr z,.nofl
        dec a
        ld (flash_t),a
        jr nz,.fl
        ld a,1
        ld (need_pal),a
        jr .nofl
.fl:    and 1
        ld a,(flash_col)
        jr z,.fl2
        ld a,COL_WHITE
.fl2:   call flash_view_palette
        jr .palok
.nofl:  ld a,(view_mode)
        or a
        jr nz,.uwp
        ; periscope palette by time of day
        call view_tod
        ld b,a
        ld a,(need_pal)
        or a
        jr nz,.setp
        ld a,(pal_idx)
        cp b
        jr z,.palok
.setp:  ld a,b
        ld (pal_idx),a
        xor a
        ld (need_pal),a
        ld (uw_level),a
        dec a
        ld (uw_level),a
        ld l,b
        ld h,0
        ld de,PAL_STRIDE
        call mul_hl_de
        ld de,pal_tod
        add hl,de
        push hl
        ld de,NB_VIEW
        add hl,de
        ex de,hl
        pop hl
        call set_view_palette
        jr .palok
.uwp:   ld a,(sub_depth+1)
        srl a
        srl a
        srl a
        srl a
        ld b,a
        ld a,(need_pal)
        or a
        jr nz,.setu
        ld a,(uw_level)
        cp b
        jr z,.palok
.setu:  ld a,b
        ld (uw_level),a
        xor a
        ld (need_pal),a
        dec a
        ld (pal_idx),a
        ld l,b
        ld h,0
        ld de,NB_VIEW
        call mul_hl_de
        ld de,pal_uw
        add hl,de
        ld de,uw_shared
        call set_view_palette
.palok:
        call map_back
        call rain_erase         ; land.asm: rain streaks of this buffer off
        ; what to clear
        ld a,(need_pal)
        or a
        jr nz,.full
        ld a,(flash_t)
        or a
        jr nz,.part
        ld a,(view_mode)
        or a
        jr z,.pm
        ld a,(force_full)
        or a
        jr z,.hyc
        jr .ff
.pm:    ld a,(title_mode)
        or a
        jr nz,.full
        ld a,(force_full)
        or a
        jr z,.part
.ff:    dec a
        ld (force_full),a
.full:  call lbl_clr
        ld a,0xFF               ; (the radar uses the table's room)
        ld (scl_key+1),a
        call sky_inval
        ld a,VIEW_H
        ld (band_hi),a
        call vclear
        xor a
        ld (band_lo),a
        jr .cl
.hyc:   inc a                   ; hydrophone: only what changes
        ld (hy_ok),a
        jr .cl
.part:  ld a,(loop_cnt)         ; (two loops in a row: both buffers; frame_cnt
        and 30                  ; could miss it for ever in a steady rhythm)
        call z,lbl_inval        ; now and then repaint the labels anyway
        ; band drawn last time into this buffer (rows 10, 11: bearing marks)
        ld a,(back_buf)
        add a,a
        ld e,a
        ld d,0
        ld hl,band_tab
        add hl,de
        ld a,(hl)               ; lo
        inc hl
        ld c,(hl)               ; hi
        cp 20
        call c,lbl_clr          ; something was drawn over the label row:
        jr nc,.lo               ; clear it all (rows 12-19), labels see-through
        cp 10
        jr c,.lo1
        ld a,10
        jr .lo1
.lo:    push af
        push bc
        ld bc,0x0A02
        call vclear_rows
        pop bc
        pop af
.lo1:   ld (band_lo),a
        ld b,a
        ld a,c
        cp 20
        jr nc,.hi
        ld a,19
.hi:    ld (band_hi),a          ; (draw_reticle)
        sub b
        jr c,.cl
        inc a
        ld c,a
        call vclear_rows
.cl:    ld a,255
        ld (hl_ymin),a
        xor a
        ld (hl_ymax),a
        ld a,(view_mode)
        or a
        jr nz,.hy
        call draw_periscope
        call view_overlay
        call rain_draw
        jr .ov
.hy:    call draw_hydro
        xor a
        ld (hy_ok),a
.ov:    ld a,(title_mode)
        or a
        call nz,draw_title_overlay
        ; remember the band for this buffer
        ld a,(back_buf)
        add a,a
        ld e,a
        ld d,0
        ld hl,band_tab
        add hl,de
        ld a,(hl_ymin)
        ld (hl),a
        inc hl
        ld a,(hl_ymax)
        ld (hl),a
        ld a,(view_mode)
        or a
        jr z,.hp
        ld hl,0                 ; hydrophone: no crosses
        ld (hp_new),hl
        ld (hp_new+2),hl
.hp:    ld hl,fire_pal          ; hosp_pal + fire colours (code3 fire.asm)
        call yc_hl
        jp swap_view

band_tab:   db 0,VIEW_H-1,0,VIEW_H-1
band_lo:    db 0                ; first row cleared (draw_reticle), 0 also: sky drawn
band_hi:    db 0                ; last row cleared in this picture

; ---------------------------------------------------------------------
; Red crosses of the hospital ship.  The view has only 4 colours and 1..3 are
; shared by all bands, but each 4-line band has its own palette entry: in the
; bands of the cross rows colour 2 becomes red.  hp_new: bands wanted this
; frame (bit mask, 32 bands), hp_cur: bands now red in pal_buf.
hosp_mark:                      ; rs_y = y0, rs_h = H (sprite rows 0..31)
        ld c,22
        ld b,30
        call .rng
        ld c,0
        ld b,4
.rng:   ; screen rows y0 + r*H/32 for r = C..B -> set the band bits
        ld a,c
        call .row
        push af
        ld a,b
        call .row
        ld d,a
        pop af
        ld e,a                  ; E = first row, D = last row (signed, clipped below)
        ld a,e
        bit 7,a
        jr z,.r0
        xor a
.r0:    ld e,a
        ld a,d
        bit 7,a
        ret nz
        cp VIEW_H
        jr c,.r1
        ld a,VIEW_H-1
.r1:    ld d,a
        ld a,e
        cp VIEW_H
        ret nc
.bl:    ld a,e
        cp d
        jr z,.b1
        ret nc
.b1:    push de
        srl a
        srl a                   ; band
        ld c,a
        and 7
        ld b,a
        ld a,1
        jr z,.b3
.b2:    add a,a
        djnz .b2
.b3:    ld e,a
        ld a,c
        rrca
        rrca
        rrca
        and 3
        ld hl,hp_new
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        or e
        ld (hl),a
        pop de
        ld a,e
        add a,4
        and 0xFC                ; next band start
        ld e,a
        jr .bl
.row:   ; A = sprite row -> A = y0 + A*H/32
        push bc
        ld e,a
        ld d,0
        ld a,(rs_h)
        call mul16x8            ; HL = r*H
        ld b,5
.rs:    srl h
        rr l
        djnz .rs
        ld a,(rs_y)
        add a,l
        pop bc
        ret

; flash / water column of the ship at IX (land.asm ship_lights) -> HL = x0.  Merchants: where our
; shell struck, from the aim bearing (torpedoes: fire.asm imp_x); warships: their gun, at the forward part.
flash_x:
        ld a,(ix+SH_TYPE)
        cp T_DESTROYER
        jr nc,.gun
        ld hl,(sh_tb)
        ld de,(view_brg)
        or a
        sbc hl,de
        ld a,(zoom)             ; X1: >> 5, X4: >> 3
        add a,a
        ld b,a
        ld a,5
        sub b
        ld b,a
.sh:    sra h
        rr l
        djnz .sh
        ld de,158
        jr .x
.gun:   ld hl,(rs_l)
        srl h
        rr l
        srl h
        rr l
        ld a,(rs_mir)
        or a
        jr z,.fl
        ld de,(rs_l)
        ex de,hl
        or a
        sbc hl,de               ; bow to the right
.fl:    ld de,(rs_left)
.x:     add hl,de
        ret

hp_new:     ds 4
hp_cur:     ds 4

; 8192 / h for the ship row step (h = 0..90)
tbl_rcp:    dw 0
rcp_n = 1
        DUP 90
        dw 8192/rcp_n
rcp_n = rcp_n+1
        EDUP
force_full: db 2

uw_shared:  db HYD_C1, HYD_C2, HYD_C3

; HL = HL * DE (16 bit)
mul_hl_de:
        ld b,h
        ld c,l
        ld hl,0
        ld a,16
.l:     add hl,hl
        sla c
        rl b
        jr nc,.n
        add hl,de
.n:     dec a
        jr nz,.l
        ret

; ---------------------------------------------------------------------
draw_periscope:
        ld hl,0
        ld (hp_new),hl
        ld (hp_new+2),hl
        call draw_sky
        call draw_land
        call night_lights
        ; collect visible ships
        xor a
        ld (vis_n),a
        ld ix,ships
        ld b,MAX_SHIPS
        ld c,0
.col:   ld a,(ix+SH_TYPE)
        or a
        jr z,.n0
        push bc
        ; in visual range?
        ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        call ship_vis
        or a
        sbc hl,de
        jr c,.nx
        ; in field of view?
        ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld de,(view_brg)
        or a
        sbc hl,de
        call abs_hl
        ld de,0x1A00
        ld a,(zoom)
        or a
        jr z,.fz
        ld de,0x0700
.fz:    or a
        sbc hl,de
        jr nc,.nx
        ; add
        ld hl,vis_n
        ld e,(hl)
        inc (hl)
        ld d,0
        ld hl,vis_list
        add hl,de
        pop bc
        push bc
        ld (hl),c
.nx:    pop bc
.n0:    ld de,SH_SIZE
        add ix,de
        inc c
        djnz .col
        ; sort far -> near (bubble)
        ld a,(vis_n)
        cp 2
        jr c,.draw
        ld b,a
.pass:  push bc
        xor a
        ld (vs_sw),a
        ld a,(vis_n)
        dec a
        ld b,a
        ld hl,vis_list
.cmp:   push bc
        push hl
        ld a,(hl)
        call ship_ptr
        ld e,(iy+SH_DIST)
        ld d,(iy+SH_DIST+1)
        pop hl
        push hl
        inc hl
        ld a,(hl)
        call ship_ptr
        ld l,(iy+SH_DIST)
        ld h,(iy+SH_DIST+1)
        or a
        sbc hl,de               ; next - cur
        pop hl
        jr c,.nsw
        jr z,.nsw
        ; next farther -> swap
        ld a,(hl)
        inc hl
        ld c,(hl)
        ld (hl),a
        dec hl
        ld (hl),c
        ld a,1
        ld (vs_sw),a
.nsw:   inc hl
        pop bc
        djnz .cmp
        pop bc
        ld a,(vs_sw)            ; in order already
        or a
        jr z,.draw
        djnz .pass
.draw:  ld a,(vis_n)
        or a
        jr z,.ret
        ld b,a
        ld hl,vis_list
.dl:    push bc
        push hl
        ld a,(hl)
        call ship_ptr
        push iy
        pop ix
        call render_ship
        pop hl
        pop bc
        inc hl
        djnz .dl
.ret:   call draw_torp_wakes
        call draw_plane
        ld a,(title_mode)
        or a
        ret nz
        jp draw_reticle

; A = ship index -> IY
ship_ptr:                       ; x SH_SIZE (34 = 32 + 2)
        ld l,a
        ld h,0
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,de
        ld de,ships
        add hl,de
        push hl
        pop iy
        ret

; ---------------------------------------------------------------------
; IX = ship
render_ship:
        ld (rs_ship),ix
        ld a,(ix+SH_TYPE)
        ld (rs_type),a
        ; H = K / dist
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,120
        or a
        sbc hl,de
        add hl,de
        jr nc,.dok
        ld hl,120
.dok:   push hl
        ; K = 812 * size (13000 for a destroyer-sized ship), x4 when zoomed
        ld a,TY_SIZE
        call ty_get
        ld de,812
        call mul16x8
        ld a,(zoom)
        or a
        jr z,.k
        add hl,hl
        add hl,hl
.k:     pop de
        call div16
        ld a,h
        or a
        jr nz,.hmax
        ld a,l
        cp 90
        jr c,.hok
.hmax:  ld a,90
.hok:   or a
        jr nz,.h1
        inc a
.h1:    ld (rs_h),a
        ; centre x = 160 + rel >> shift
        call sb_brg             ; (convrep.asm)
        ld de,(view_brg)
        or a
        sbc hl,de
        ld a,(zoom)             ; X1: >> 5, X4: >> 3
        add a,a
        ld b,a
        ld a,5
        sub b
        ld b,a
.sh:    sra h
        rr l
        djnz .sh
        ld de,160
        add hl,de
        ld (rs_xc),hl
        ; aspect
        ld a,(ix+SH_BRG+1)
        ld b,a
        ld a,(ix+SH_HEAD)
        sub b
        call sin_a
        ld b,0
        or a
        jp p,.ap
        neg
        jr .am
.ap:    jr z,.am
        inc b                   ; bow to the right -> mirror
.am:    ld c,a
        ld a,b
        ld (rs_mir),a
        ld a,c
        cp 36
        jr nc,.lf
        ld a,36
.lf:    ; L = H * lf >> 5
        ld e,a
        ld d,0
        ld a,(rs_h)
        call mul16x8            ; C:HL
        ld b,5
.l5:    srl h
        rr l
        djnz .l5
        ld a,h
        or a
        jr z,.lok
        ld hl,255
.lok:   ld a,l
        cp 2
        jr nc,.lok2
        ld l,2
.lok2:  ld (rs_l),hl
        ; left = xc - L/2
        srl h
        rr l
        ex de,hl
        ld hl,(rs_xc)
        or a
        sbc hl,de
        ld (rs_left),hl
        ; waterline
        ld a,(rs_h)
        srl a
        srl a
        srl a
        add a,HORIZON+1
        cp VIEW_H
        jr c,.wl
        ld a,VIEW_H
.wl:    ld (rs_wl),a
        ; sink offset
        ld a,(ix+SH_SINK)
        or a
        jr z,.ns                ; afloat: 0
        ld e,a
        ld d,0
        ld a,(rs_h)
        call mul16x8
        ld a,h
.ns:    ld (rs_off),a
        ; tiny?
        ld a,(rs_h)
        cp 3
        jr nc,.big
        ld a,(rs_wl)
        dec a
        ld b,a
        ld de,(rs_left)
        ld hl,(rs_l)
        add hl,de
        ld a,1
        jp hline
.big:   ; row step = 8192 / H (table)
        ld a,(rs_h)
        ld l,a
        ld h,0
        add hl,hl
        ld de,tbl_rcp
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (rs_rowstep),hl
        ; scale table: entry i = i * 2L / 256, 129 entries (unrolled x8)
        ld hl,(rs_l)
        add hl,hl
        ld b,h
        ld c,l                  ; step
        call fast_chk           ; H = shift of the first entry (fast.asm)
        call sc_go              ; a picture kept ready? (sprc.asm)
        call nc,rs_draw
.done:  call map_x              ; back to the in-game code
        jp ship_lights

; BC = 2 * length, HL = 256 * shift: the scale table, then row by row
rs_draw:
        ld a,h                  ; the last ship's table may still fit
        add a,a
        or b
        ld d,a
        ld e,c
        push hl
        ld hl,(scl_key)
        or a
        sbc hl,de
        pop hl
        jr z,.same
        ld (scl_key),de
        ld a,b                  ; entry 128, then down to 0 with the stack
        rra
        ld a,c
        rra
        ld d,a
        ld a,l                  ; (L = 0)
        rra
        ld e,a
        add hl,de
        ld a,h
        ld (scl_tab+128),a
        xor a
        sub c
        ld c,a
        sbc a,a
        sub b
        ld b,a
        ld (.sp+1),sp
        ld sp,scl_tab+128
        ld a,16
.st:
        DUP 4
        add hl,bc
        ld d,h
        add hl,bc
        ld e,h
        push de
        EDUP
        dec a
        jr nz,.st
.sp:    ld sp,0
.same:
        ; sprite
        ld a,(rs_type)
        cp 6                    ; cruiser: Dido class from 1943 (mission 20 on)
        jr nz,.nd
        ld a,(mis_no)
        cp 24                   ; (mission 25 on)
        ld a,6
        jr c,.nd
        ld a,11                 ; spr_table: types 1..10, then the Dido sprite
.nd:    dec a
        add a,a
        ld l,a
        ld h,0
        call map_y              ; ship sprites live in code3 (seg_y)
        ld de,spr_table
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (rs_spr),hl
        ; y0 = wl - H + off
        ld a,(rs_wl)
        ld hl,rs_h
        sub (hl)
        ld hl,rs_off
        add a,(hl)
        ld (rs_y),a             ; may wrap negative (signed)
        ld a,(rs_type)
        cp T_HOSP
        call z,hosp_mark
        ld hl,0
        ld (rs_racc),hl
        ld hl,rs_off            ; rows down to the waterline
        ld a,(rs_h)
        sub (hl)
        ld (rs_dy),a
        ld a,0xFF
        ld (rs_last),a
        ; byte range of the ship (clipped) for row duplication
        ld hl,(rs_left)
        bit 7,h
        jr z,.cl0
        ld hl,0
.cl0:   ld de,320
        or a
        sbc hl,de
        ret nc                  ; completely right of the view
        add hl,de
        srl h
        rr l
        srl h
        rr l
        ld a,l
        ld (rs_b0),a
        ld hl,(rs_left)
        ld de,(rs_l)
        add hl,de
        bit 7,h
        ret nz                  ; completely left
        ld de,320
        or a
        sbc hl,de
        jr c,.cl1
        ld hl,319
        jr .cl2
.cl1:   add hl,de
.cl2:   srl h
        rr l
        srl h
        rr l
        ld a,(rs_b0)
        ld b,a
        ld a,l
        sub b
        ret c
        inc a
        ld (rs_bn),a
.row:   ld a,(rs_y)
        rla
        jr c,.skip              ; negative
        ld a,(rs_racc+1)
        ld hl,rs_last
        cp (hl)
        ld (hl),a
        jr nz,.new
        call dup_ship_row
        jr .skip
.new:   call draw_ship_row
.skip:
.ra:    ld hl,0
.rp:    ld de,0
        add hl,de
        ld (rs_racc),hl
        ld hl,rs_y
        inc (hl)
        ld hl,rs_dy
        dec (hl)
        jr nz,.row
        ret

rs_racc     equ rs_draw.ra+1
rs_rowstep  equ rs_draw.rp+1

; copy the ship's byte range from the row above (same source row)
dup_ship_row:
        ld a,(rs_y)
        or a
        ret z
        ld hl,hl_ymax
        cp (hl)
        jr c,.t
        ld (hl),a
.t:     ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)               ; DE = this row
        dec hl
        dec hl
        ld a,(hl)
        dec hl
        ld l,(hl)
        ld h,a                  ; HL = row above
        ld a,(rs_b0)
        ld c,a
        ld b,0
        add hl,bc
        ex de,hl
        add hl,bc
        ex de,hl
        ld a,(rs_bn)
        ld c,a
        ldir
        ret

; draw source row (racc>>8) at y = rs_y
draw_ship_row:
        ld a,(rs_racc+1)
        cp 32
        ret nc
        add a,a
        ld e,a
        ld d,0
        ld hl,(rs_spr)
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)               ; span count
        or a
        jr nz,.on
        dec a                   ; empty: nothing to repeat either (dup_ship_row
        ld (rs_last),a          ; copied the row above, also the label row's
        ret                     ; letters, under a tall mast: BUILD 306)
.on:    ld b,a
        ld a,(rs_fast)
        or a
        ld a,b
        jp nz,fast_row
        inc hl
.sp:    push bc
        ld a,(hl)
        ld (rs_x0),a
        inc hl
        ld a,(hl)
        ld (rs_x1),a
        inc hl
        ld a,(hl)
        ld (rs_c),a
        inc hl
        push hl
        ; scaled
        ld a,(rs_x0)
        call scl_get
        ld (rs_sx0),a
        ld a,(rs_x1)
        call scl_get
        ld (rs_sx1),a
        ld a,(rs_mir)
        or a
        jr z,.nm
        ; mirrored: X0 = L - sx1, X1 = L - sx0
        ld a,(rs_l)
        ld hl,rs_sx1
        sub (hl)
        ld c,a
        ld a,(rs_l)
        ld hl,rs_sx0
        sub (hl)
        ld (rs_sx1),a
        ld a,c
        ld (rs_sx0),a
.nm:    ld a,(rs_sx0)
        ld e,a
        ld d,0
        ld hl,(rs_left)
        add hl,de
        ex de,hl                ; DE = X0
        ld a,(rs_sx1)
        ld hl,rs_sx0
        cp (hl)
        jr nz,.w
        inc a
.w:     ld c,a
        ld b,0
        ld hl,(rs_left)
        add hl,bc               ; HL = X1
        ld a,(rs_y)
        ld b,a
        ld a,(rs_c)
        call hline
        pop hl
        pop bc
        djnz .sp
        ret

scl_get:
        ld l,a
        ld h,0
        ld de,scl_tab
        add hl,de
        ld a,(hl)
        ret

; torpedo wakes: short white streaks below the horizon
draw_torp_wakes:
        ld ix,torps
        ld b,MAX_TORP
.lp:    push bc
        ld a,(ix+0)
        or a
        jr z,.nx
        call obj_delta
        push de
        push hl
        call approx_dist
        ld (tw_d),hl
        pop hl
        pop de
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de
        push hl
        call abs_hl
        ld de,0x1400
        or a
        sbc hl,de
        pop hl
        jr nc,.nx
        ld b,5
        ld a,(zoom)
        or a
        jr z,.s
        ld b,3
.s:     sra h
        rr l
        djnz .s
        ld de,160
        add hl,de
        push hl
        ; y = horizon + 600/dist
        ld hl,(tw_d)
        ld de,40
        or a
        sbc hl,de
        add hl,de
        jr nc,.dk
        ld hl,40
.dk:    ex de,hl
        ld hl,2400
        call div16
        ld a,l
        add a,HORIZON+1
        cp VIEW_H-1
        jr c,.yk
        ld a,VIEW_H-1
.yk:    ld b,a
        pop de
        ld hl,6
        add hl,de
        ld a,3
        call hline
.nx:    pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .lp
        ret

; ---------------------------------------------------------------------
draw_reticle:
        ; the reticle is redrawn in place every frame: keep it out of the
        ; band of rows to clear (only ships, land and effects count)
        ld hl,(hl_ymin)
        push hl
        call .draw
        pop hl
        ld (hl_ymin),hl
        ret
.draw:  ; vertical line (pixels 159,160: byte 39 pixel 3, byte 40 pixel 0)
        ld hl,WIN+20*ROWB+39    ; rows 20-45: still there unless something was
        ld b,26/2               ; cleared or drawn above row 46
        ld a,(hl_ymin)
        cp 46
        jr c,.up
        ld a,(band_lo)
        cp 46
.up:    call c,vbar
        ; the lower bar is still there unless rows were cleared or drawn there
        ld a,(hl_ymax)          ; (the gun sight's box overwrites it)
        ld hl,band_hi
        or (hl)
        ld hl,gs_on
        or (hl)
        cp 64                   ; both rows < 64: only its end, where the
        ld hl,WIN+(HORIZON+44)*ROWB+39  ; guns on the bridge wipe their old box
        ld b,10/2
        jr c,.nlb
        ld hl,WIN+(HORIZON+14)*ROWB+39
        ld b,40/2
.nlb:   call vbar
        ; horizon ticks: x 120..149 and 170..199 of row HORIZON, bytes at once
        ld hl,WIN+HORIZON*ROWB+30
        ld a,0xFF
        DUP 7
        ld (hl),a
        inc l                   ; (the row does not cross a page)
        EDUP
        ld a,(hl)
        or 0xCC
        ld (hl),a
        ld l,low (WIN+HORIZON*ROWB+42)
        ld a,(hl)
        or 0x33
        ld (hl),a
        ld a,0xFF
        DUP 7
        inc l
        ld (hl),a
        EDUP
        ; bearing scale marks every 1024 units
        ld a,(zoom)
        or a
        ld b,5
        ld de,32
        jr z,.z
        ld b,3
        ld de,128
.z:     ld (rt_step),de
        ld hl,(view_brg)
        ld a,h
        and 3
        ld h,a                  ; view & 1023
.s:     srl h
        rr l
        djnz .s
        ex de,hl
        ld hl,160
        or a
        sbc hl,de               ; x of first mark (<=160)
.back:  ld de,(rt_step)
        or a
        sbc hl,de
        jr nc,.back
        add hl,de
        call rt_marks
        ; labels (code2 lbl_draw: changed characters only, or see-through
        ; over land when the label row was cleared this frame)
        jp lbl_q                ; fast.asm: only when there is anything new

; bearing marks: 2 pixels of colour 3 at x = L and every (rt_step), rows 10 and 11
; (both rows lie in one page: only L moves)
rt_marks:
        ld a,(rt_step)
        rrca
        rrca
        ld b,a
        ld a,ROWB
        sub b
        ld b,a                  ; B = ROWB - bytes from mark to mark
        ld a,l
        and 3
        srl l
        srl l
        set 5,l                 ; + low (WIN+10*ROWB) = 0x20: the byte is below 32
        ld h,high (WIN+10*ROWB)
        ld c,0xCC
        or a
        jr z,.l
        cp 2
        ld c,0x66
        jr c,.l
        ld c,0x33
        jr z,.l
        ld c,0x11               ; across two bytes
        push hl
        call .l
        pop hl
        inc l
        ld c,0x88
.l:     ld a,(hl)
        or c
        ld (hl),a
        ld a,l
        add a,ROWB
        ld l,a
        ld a,(hl)
        or c
        ld (hl),a
        ld a,l
        sub b
        ld l,a
        cp low (WIN+11*ROWB)
        jr c,.l
        ret
        ASSERT low (WIN+10*ROWB) == 0x20

; the label row is cleared this frame: draw the labels see-through (keeps A, F)
lbl_clr:
        push af
        ld a,1
        ld (lbl_tr),a
        pop af
; forget what the label row of the back buffer shows (keeps A)
lbl_inval:
        push af
        push hl
        push bc
        ld a,2
        ld (pl_n),a             ; port_lbl: write it again
        ld (lb_n),a
        ld a,(back_buf)
        ld hl,lbl_sh
        or a
        jr z,.b0
        ld hl,lbl_sh+40
.b0:    ld b,40
.l:     ld (hl),0xFF
        inc hl
        djnz .l
        pop bc
        pop hl
        pop af
        ret

; ---------------------------------------------------------------------
; HL = address of byte 39 in first row, B = rows: colour 3 at x 159..160
vbar:   ld de,ROWB-1
        ld c,0x11
.l:     DUP 2                   ; (inc l: byte 39 of a row is never at 0xFF)
        ld a,(hl)
        or c
        ld (hl),a
        inc l
        ld a,(hl)
        or 0x88
        ld (hl),a
        add hl,de
        EDUP
        djnz .l
        ret

rt_step:    dw 0
tw_d:       dw 0
rs_y:       db 0
rs_x0:      db 0
rs_x1:      db 0
rs_c:       db 0
rs_sx0:     db 0
rs_sx1:     db 0
rs_last:    db 0
rs_b0:      db 0
rs_bn:      db 0
title_mode: db 0
