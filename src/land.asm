; =====================================================================
;  Land: coastlines and islands (page 2).  64 x 64 cells of 512 m,
;  2 bits per cell (0 sea, 1 low land, 2 hills, 3 mountains), see tools/land.py
; =====================================================================

; HL = x, DE = y (m) -> A = land class (0 sea); outside the area: sea.
; Preserves BC, DE, HL.
land_at:
        bit 7,h
        jr nz,.sea
        bit 7,d
        jr nz,.sea
        push hl
        push de
        push bc
        ld a,h
        srl a                   ; cx = x >> 9 (0..63)
        ld c,a
        ld a,d
        srl a                   ; cy
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; cy * 16
        ld a,c
        srl a
        srl a
        ld e,a
        ld d,0
        add hl,de
        ld de,land_map
        add hl,de
        ld a,c
        and 3
        ld b,a
        ld a,(hl)
        jr z,.s0
.sh:    rrca
        rrca
        djnz .sh
.s0:    and 3
        pop bc
        pop de
        pop hl
        ret
.sea:   xor a
        ret

; IX = object (x at +3, y at +6): A = land class under it
land_obj:
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        jr land_at

; ---------------------------------------------------------------------
; ships, the convoy and torpedoes must not run onto land.
; IX = ship after its move: if it is on land, step back along the heading
; and turn 45 degrees towards open water.
ship_land:
        call land_obj
        or a
        ret z
        ; back off ~60 m
        ld a,(ix+SH_HEAD)
        add a,128
        ld hl,60*256
        call move_obj
        ld a,(ix+SH_HEAD)
        add a,32
        ld (ix+SH_HEAD),a
        ld (ix+SH_THEAD),a
        ret

; the convoy centre: steer away from land ahead (1.5 km)
conv_land:
        ld ix,conv_obj
        ld a,(conv_head)
        call sin_a
        ld l,a
        call sext_x12           ; HL = sin * 12
        ld e,(ix+3)
        ld d,(ix+4)
        add hl,de
        push hl
        ld a,(conv_head)
        call cos_a
        ld l,a
        call sext_x12
        ex de,hl
        ld l,(ix+6)
        ld h,(ix+7)
        or a
        sbc hl,de               ; y grows southwards: north = -y
        ex de,hl
        pop hl
        call land_at
        or a
        ret z
        ld a,(conv_head)
        add a,24
        ld (conv_head),a
        ld (cs_base),a
        ret
; L = signed sin/cos (-127..127) -> HL = value * 12 (about 1.5 km at full)
sext_x12:
        ld a,l
        rla
        sbc a,a
        ld h,a
        add hl,hl
        add hl,hl               ; x4
        ld d,h
        ld e,l
        add hl,hl               ; x8
        add hl,de               ; x12
        ret

; the boat ran onto land: back to the last position, stop; damage if fast
aground:
        ld hl,(sv_pos)
        ld (sub_obj+2),hl
        ld hl,(sv_pos+2)
        ld (sub_obj+4),hl
        ld hl,(sv_pos+4)
        ld (sub_obj+6),hl
        ld hl,(sub_spd)
        call abs_hl
        ld a,h
        ld hl,0
        ld (sub_spd),hl
        cp 3
        ret c                   ; slow: just touched the bottom
        ld a,4
        ld c,0
        call add_damage_z
        ld de,m_aground
        ld a,2
        jp post_msg
sv_pos:     ds 6

; ---------------------------------------------------------------------
; horizon silhouettes: islands and mountains above the sea line
; (called from draw_periscope before the ships)
draw_land:
        ld a,(sub_depth+1)
        cp 15
        ret nc                  ; only at periscope depth or on the surface
        ; distances, sizes: recomputed every 8th frame or on a zoom change
        ld a,(zoom)
        ld hl,dl_zoom
        cp (hl)
        ld (hl),a
        ld a,1
        jr nz,.u
        ld a,(frame_cnt)
        and 7
        ld a,1
        jr z,.u
        xor a
.u:     ld (dl_upd),a
        ld hl,dl_cache
        ld (dl_cp),hl
        ld ix,land_feat
        ld b,LAND_NF
.f:     push bc
        call .one
        ld hl,(dl_cp)
        ld de,8
        add hl,de
        ld (dl_cp),hl
        pop bc
        ld de,9
        add ix,de
        djnz .f
        ret
.one:   ld a,(dl_upd)
        or a
        call nz,.calc
        ld hl,(dl_cp)
        ld a,(hl)
        or a
        ret z                   ; out of sight
        inc hl
        ld de,dl_brg
        ld bc,7
        ldir                    ; dl_brg, dl_w, dl_h, dl_step
        jp .draw
.inv:   ld hl,(dl_cp)
        ld (hl),0
        ret
.calc:  ; delta from our boat
        ld l,(ix+0)
        ld h,(ix+1)
        ld de,(sub_x)
        or a
        sbc hl,de
        push hl
        ld l,(ix+2)
        ld h,(ix+3)
        ld de,(sub_y)
        or a
        sbc hl,de
        pop de
        push de
        push hl
        call approx_dist
        ld (dl_d),hl
        pop hl
        pop de
        call atan2
        ld (dl_brg),hl
        ; visible?  four times the visual range (land is high and large)
        ld hl,(cur_vis)
        add hl,hl
        jr c,.vok
        add hl,hl
        jr c,.vok
        ld de,(dl_d)
        or a
        sbc hl,de
        jr c,.inv
.vok:   ; d / 64 (at least 4: closer than 256 m we are on the beach)
        ld hl,(dl_d)
        ld b,6
.d6:    srl h
        rr l
        djnz .d6
        ld a,h
        or a
        jr nz,.dk
        ld a,l
        cp 4
        jr nc,.dk
        ld l,4
.dk:    ld (dl_d),hl
        ; half width = K_w / d, height = K_h / d (pixels, x4 zoomed)
        ld l,(ix+4)
        ld h,(ix+5)
        ld de,(dl_d)
        call div16
        call .zm
        ld de,170
        call .clamp
        ld (dl_w),hl
        ld l,(ix+6)
        ld h,(ix+7)
        ld de,(dl_d)
        call div16
        call .zm
        ld de,HORIZON-4
        call .clamp
        ld a,l
        or a
        jr nz,.h1
        inc a                   ; at least one line
.h1:    ld (dl_h),a
        ; narrowing per line (8.8): w * shape / h
        ld a,(ix+8)
        ld e,a
        ld d,0
        ld a,(dl_w)
        call mul16x8            ; HL = w * shape
        ld a,(dl_h)
        ld e,a
        ld d,0
        call div16
        ld (dl_step),hl
        ld hl,(dl_cp)
        ld (hl),1
        inc hl
        ex de,hl
        ld hl,dl_brg
        ld bc,7
        ldir
        ret
.draw:  ; centre x
        ld hl,(dl_brg)
        ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.sh
        ld b,3
.sh:    sra h
        rr l
        djnz .sh
        ; off screen?  |rel| > 160 + w
        push hl
        call abs_hl
        ex de,hl
        ld hl,(dl_w)
        ld bc,170
        add hl,bc               ; limit = w + 170
        or a
        sbc hl,de               ; limit - |rel|
        pop hl
        ret c
        ret z
        ld de,160
        add hl,de
        ld (dl_xc),hl
        ld hl,(dl_w)
        ld h,l
        ld l,0
        ld (dl_hw),hl           ; half width 8.8
        ld b,HORIZON-1
        ld a,(dl_h)
        ld c,a
.row:   push bc
        ld a,(dl_hw+1)
        ld e,a
        ld d,0
        ld hl,(dl_xc)
        or a
        sbc hl,de
        ex de,hl                ; x0
        ld a,(dl_hw+1)
        ld l,a
        ld h,0
        add hl,hl
        inc hl
        add hl,de               ; x1
        ld a,2
        call hline
        ld hl,(dl_hw)
        ld de,(dl_step)
        or a
        sbc hl,de
        jr nc,.nw
        ld hl,0
.nw:    ld (dl_hw),hl
        pop bc
        dec b
        dec c
        jr nz,.row
        ret
.zm:    ld a,(zoom)
        or a
        ret z
        add hl,hl
        add hl,hl
        ret
.clamp: or a
        sbc hl,de
        add hl,de
        ret c
        ex de,hl
        ret

dl_d:       dw 0
dl_brg:     dw 0                ; dl_brg .. dl_step: copied to/from dl_cache
dl_w:       dw 0
dl_h:       db 0
dl_step:    dw 0
dl_xc:      dw 0
dl_upd:     db 0
dl_zoom:    db 0xFF
dl_cp:      dw 0
dl_cache:   ds 8*LAND_NF,0      ; per feature: visible, brg, w, h, step
dl_hw:      dw 0

; =====================================================================
;  Night: wartime blackout.  Ships show only a dim shaded stern light,
;  gun flashes, fires and star shells; lighthouses are lit only for
;  their own side's traffic; air raids light up the sky over Malta.
; =====================================================================
SH_FLASH equ 33                 ; frames of muzzle flash still to show

; carry set at night (20:30 .. 05:00)
is_night:
        ld a,(tod_idx)
        cp 10
        ret c
        cp 41
        ccf
        ret

; palette index for the view: a burning star shell lights up the night
view_tod:
        ld a,(fl_t)
        or a
        jr z,.n
        call is_night
        jr nc,.n
        ld a,(fl_t)
        cp 12
        ld a,48                 ; bright
        ret nc
        ld a,49                 ; fading
        ret
.n:     ld a,(fog)
        or a
        jr z,.ng
        call is_night
        ld a,51
        ret c
        dec a
        ret
.ng:    ld a,(sea_state)
        cp 3
        jr nz,.nt
        call is_night
        jr c,.nt
        ld a,52
        ret
.nt:    ld a,(tod_idx)
        ret

; once per game second: escorts fire star shells at a boat they hunt
night_tick:
        ld a,(fl_t)
        or a
        jr z,.nofl
        dec a
        ld (fl_t),a
        jp z,clock_tod          ; burnt out: normal visibility again
        ret
.nofl:  call is_night
        ret nc
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(clk_sec)
        and 7
        ret nz
        ld ix,ships
        ld b,MAX_SHIPS
.sl:    ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.sn
        ld a,TF_ESCORT
        call ty_flag
        jr z,.sn
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,6000
        or a
        sbc hl,de
        jr c,.fire
.sn:    ld de,SH_SIZE
        add ix,de
        djnz .sl
        ret
.fire:  call rnd
        cp 90
        ret nc
        ld (ix+SH_FLASH),6
        ; the shell bursts above us, a few hundred metres off
        call rnd
        sub 128
        ld l,a
        rla
        sbc a,a
        ld h,a
        add hl,hl
        add hl,hl               ; +-512 m
        ld de,(sub_x)
        add hl,de
        ld (fl_x),hl
        call rnd
        sub 128
        ld l,a
        rla
        sbc a,a
        ld h,a
        add hl,hl
        add hl,hl
        ld de,(sub_y)
        add hl,de
        ld (fl_y),hl
        ld a,FL_LIFE
        ld (fl_t),a
        call fl_vis
        ld de,m_flare
        ld a,2
        jp post_msg
FL_LIFE equ 30
; while a star shell burns everything near it is lit
fl_vis:
        ld a,(fl_t)
        or a
        ret z
        ld hl,(cur_vis)
        ld de,5000
        or a
        sbc hl,de
        ret nc
        ld (cur_vis),de
        ret

; HL = x, DE = y (m) -> carry if off the view, else HL = screen x, (nl_d) = dist
nl_proj:
        ld bc,(sub_x)
        or a
        sbc hl,bc
        ex de,hl
        ld bc,(sub_y)
        or a
        sbc hl,bc               ; DE = dx, HL = dy
        push de
        push hl
        call approx_dist
        ld (nl_d),hl
        pop hl
        pop de
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.sh
        ld b,3
.sh:    sra h
        rr l
        djnz .sh
        push hl
        call abs_hl
        ld de,158
        or a
        sbc hl,de
        pop hl
        ccf
        ret c
        ld de,160
        add hl,de
        or a
        ret

; B = y, HL = x: a small light (2 px, 4 px zoomed)
nl_dot:
        ex de,hl
        ld hl,2
        ld a,(zoom)
        or a
        jr z,.w
        ld l,4
.w:     add hl,de
        ld a,3
        jp hline

; after the land silhouettes: lighthouses, raids over Malta, star shell
night_lights:
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ; star shell (also at dusk / dawn)
        ld a,(fl_t)
        or a
        jr z,.nfl
        ld hl,(fl_x)
        ld de,(fl_y)
        call nl_proj
        jr c,.nfl
        push hl
        ld a,(fl_t)
        ld c,a
        srl a
        add a,c                 ; 1.5 px per second of its fall
        ld c,a
        ld a,HORIZON-6
        sub c
        jr nc,.fy
        xor a
.fy:    ld b,a
        pop hl
        push hl
        push bc
        dec hl
        call nl_dot
        pop bc
        pop hl
        push hl
        push bc
        inc b
        call nl_dot
        pop bc
        pop hl
        inc b
        inc b
        dec hl
        call nl_dot
.nfl:   call is_night
        ret nc
        ; lighthouses
        ld ix,light_tab
        ld b,LIGHT_N
.ll:    push bc
        call .one
        pop bc
        ld de,7
        add ix,de
        djnz .ll
        ; towns: a few lights leaking through the blackout
        ld ix,land_feat
        ld b,LAND_NF
.tl:    push bc
        call .town
        pop bc
        ld de,9
        add ix,de
        djnz .tl
        ; an air raid over Malta: flak bursts above the island
        ld a,(clk_min)
        and 16
        ret nz
        ld hl,(sub_x)
        ld de,12000
        or a
        sbc hl,de
        ret nc
        call rnd
        cp 50
        ret nc
        ld hl,1500
        ld de,30000
        call nl_proj
        ret c
        push hl
        call rnd
        and 63
        sub 32
        ld e,a
        rla
        sbc a,a
        ld d,a
        pop hl
        add hl,de
        call rnd
        and 15
        ld c,a
        ld a,HORIZON-12
        sub c
        ld b,a
        jp nl_dot
.town:  ld l,(ix+0)
        ld h,(ix+1)
        ld e,(ix+2)
        ld d,(ix+3)
        call nl_proj
        ret c
        ld (nl_x),hl
        ld hl,(nl_d)
        ld de,16000
        or a
        sbc hl,de
        ret nc
        ; spread: half the silhouette width = K_w / (d / 64)
        ld hl,(nl_d)
        ld b,6
.td:    srl h
        rr l
        djnz .td
        ld a,h
        or l
        jr nz,.tdk
        inc l
.tdk:   ex de,hl
        ld l,(ix+4)
        ld h,(ix+5)
        call div16
        ld a,h
        or a
        jr z,.tw
        ld l,150
.tw:    ld a,l
        cp 4
        ret c
        ld (nl_w),a
        ; 6 lights at fixed pseudo-random spots, each one flickers
        ld c,6
        ld a,(ix+0)
        ld (nl_seed),a
.tp:    push bc
        ld a,(nl_seed)
        ld b,a
        add a,a
        add a,a
        add a,b
        add a,37
        ld (nl_seed),a          ; seed*5+37
        ld e,a
        ld a,(nl_w)
        ld d,a
        call mul8x8_de          ; HL = seed * w
        ld l,h
        ld h,0
        ld a,(nl_seed)
        rra
        jr c,.tpp
        ex de,hl
        ld hl,0
        or a
        sbc hl,de               ; left of the centre
.tpp:   ld de,(nl_x)
        add hl,de
        push hl
        call rnd
        cp 230
        pop hl
        jr nc,.tpn              ; flicker
        ld a,(nl_seed)
        and 1
        ld b,a
        ld a,HORIZON-2
        sub b
        ld b,a
        ex de,hl
        ld hl,1
        add hl,de
        ld a,3
        call hline
.tpn:   pop bc
        dec c
        jr nz,.tp
        ret
.one:   ; lit?
        ld a,(ix+6)
        or a
        jr nz,.axis
        ; ours: lit for us when we are coming home (within 9 km of the harbour)
        ld hl,(sub_x)
        ld de,PORT_X
        or a
        sbc hl,de
        ex de,hl
        ld hl,(sub_y)
        ld bc,PORT_Y
        or a
        sbc hl,bc
        call approx_dist
        ld de,9000
        or a
        sbc hl,de
        ret nc
        jr .lit
.axis:  ld hl,(conv_wait)   ; theirs: while their convoy is at sea
        ld a,h
        or l
        ret nz
.lit:   ; flash
        ld a,(frame_cnt)
        add a,(ix+5)
        and (ix+4)
        cp 7
        ret nc
        ld l,(ix+0)
        ld h,(ix+1)
        ld e,(ix+2)
        ld d,(ix+3)
        call nl_proj
        ret c
        ld de,(nl_d)
        push hl
        ld hl,22000
        or a
        sbc hl,de
        pop hl
        ret c
        ld b,HORIZON-5
        push hl
        call nl_dot
        pop hl
        dec hl
        ld b,HORIZON-4
        push hl
        call nl_dot
        pop hl
        inc hl
        inc hl
        ld b,HORIZON-4
        push hl
        call nl_dot
        pop hl
        dec hl
        ld b,HORIZON-3
        jp nl_dot

; render_ship ends here: gun flash, fires, the shaded stern light
ship_lights:
        ld ix,(rs_ship)
        ld a,(ix+SH_FLASH)
        or a
        jr z,.nf
        dec a
        ld (ix+SH_FLASH),a
        ; flash at the forward part of the ship, deck height
        ld hl,(rs_l)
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
        add hl,de
        ex de,hl
        ld hl,5
        add hl,de
        ld a,(rs_h)
        srl a
        ld c,a
        ld a,(rs_wl)
        sub c
        ld b,a
        ld c,3
        ld a,3
        call fill_box
.nf:    ld a,(rs_h)
        cp 3
        ret c                   ; too far for any detail
        ; fire on a damaged or sinking ship
        ld a,(ix+SH_SINK)
        or (ix+SH_GUN)
        jr z,.nofire
        ld b,3
.fr:    push bc
        call rnd
        ld e,a
        ld d,0
        ld a,(rs_l)
        call mul16x8            ; rnd * L / 256
        ld l,h
        ld h,0
        ld de,(rs_left)
        add hl,de
        ld (nl_x),hl
        ; flame: height H/4 + flicker, smoke above it twice as tall
        ld a,(rs_h)
        srl a
        srl a
        ld c,a
        call rnd
        and 3
        add a,c
        inc a
        ld (nl_w),a
        ld c,a
        ld a,(rs_wl)
        sub 2
        sub c
        jr nc,.fy
        xor a
.fy:    ld b,a
        ld de,(nl_x)
        ld hl,2
        add hl,de
        ld a,3
        call fill_box
        ; smoke
        ld a,(nl_w)
        add a,a
        ld c,a
        ld a,(rs_wl)
        sub 2
        ld hl,nl_w
        sub (hl)
        sub c
        jr nc,.sy
        add a,c
        ld c,a
        xor a
.sy:    ld b,a
        ld a,c
        or a
        jr z,.fn
        ld de,(nl_x)
        dec de
        ld hl,4
        add hl,de
        ld a,2
        call fill_box
.fn:    pop bc
        djnz .fr
.nofire:
        call is_night
        ret nc
        ; merchants: shaded stern light for station keeping, seen within 3 km
        ld a,(ix+SH_TYPE)
        cp T_DESTROYER
        ret nc
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,3000
        or a
        sbc hl,de
        ret nc
        ld hl,(rs_left)
        ld a,(rs_mir)
        or a
        jr nz,.sl               ; bow to the right: stern on the left
        ld de,(rs_l)
        add hl,de
        dec hl
        dec hl
.sl:    ld a,(rs_h)
        srl a
        srl a
        ld c,a
        ld a,(rs_wl)
        sub c
        dec a
        ld b,a
        ex de,hl
        ld hl,1
        add hl,de
        ld a,3
        jp hline

; IX = ship: NZ if it is a target of the mission (what you must sink or find)
is_target:
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.no
        ld a,TF_ALLY
        call ty_flag
        jr nz,.no
        ld a,(mis_rec+MR_TYPE)
        cp MT_TANK
        jr z,.tk
        cp MT_DEST
        jr z,.dd
        cp MT_RUN
        jr z,.no
        cp MT_LAND
        jr nc,.no               ; run, landing, rescue: no targets
        ; tonnage, reconnaissance, fleet: the merchants of the convoy
        ld a,TF_ESCORT
        call ty_flag
        jr nz,.no
.yes:   or 1
        ret
.tk:    ld a,(ix+SH_TYPE)
        cp T_TANKER
        jr z,.yes
.no:    xor a
        ret
.dd:    ld a,TF_ESCORT
        call ty_flag
        jr nz,.yes
        xor a
        ret

fl_t:       db 0
fl_x:       dw 0
fl_y:       dw 0
nl_d:       dw 0
nl_x:       dw 0
nl_w:       db 0
nl_seed:    db 0
; D * E -> HL
mul8x8_de:
        ld hl,0
        ld a,d
        ld d,0
        ld b,8
.m:     add hl,hl
        rla
        jr nc,.n
        add hl,de
.n:     djnz .m
        ret
rs_ship:    dw 0

        INCLUDE "gen/land.inc"

; ---------------------------------------------------------------------
; minefields (tools/land.py MINES): once a game second from sim_tick.
; Above the mines' depth each second risks a hit: chance 7*knots/65536,
; about one in three for 2 km of minefield whatever the speed.
mine_tick:
        ld a,(game_mode)
        cp GM_TUT
        ret z
        call mine_at
        ld hl,mine_in
        or a
        jr nz,.in
        ld (hl),a
        ret
.in:    ld c,a
        ld a,(hl)
        or a
        jr nz,.was
        ld (hl),1
        push bc
        ld de,m_minein
        ld a,2
        call post_msg
        pop bc
        push bc
        ld l,c
        ld h,0
        call pnum_a
        ld de,m_minem
        call pstr
        pop bc
.was:   ld a,(sub_depth+1)
        cp c
        jr c,.danger
        call rnd                ; below the mines: a cable now and then
        cp 2
        ret nc
        ld a,FX_RASP
        ld b,PAN_C
        call snd_play
        ld a,FX_SQUEAL
        ld b,PAN_C
        call snd_play
        ld de,m_cable
        ld a,1
        jp post_msg
.danger:
        ld a,(sub_spd+1)
        bit 7,a
        jr z,.p
        neg
.p:     or a
        ret z
        ld l,a
        ld h,0
        ld de,7
        call mul_hl_de
        ex de,hl
        call rnd
        ld h,a
        call rnd
        ld l,a
        or a
        sbc hl,de
        ret nc
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        ld a,COL_RED
        ld (flash_col),a
        ld a,8
        ld (flash_t),a
        ld a,1
        ld (shake),a
        ld a,30
        call add_damage
        ld de,m_mine
        ld a,2
        jp post_msg

; -> A = mine depth (m) of the active minefield the boat is in, 0 = none
mine_at:
        ld a,(sub_x+1)
        srl a
        ld d,a
        ld a,(sub_y+1)
        srl a
        ld e,a
        ld hl,mine_tab
        ld b,MINE_N
.l:     ld a,d
        cp (hl)
        jr c,.n0
        inc hl
        ld a,e
        cp (hl)
        jr c,.n1
        inc hl
        ld a,(hl)
        cp d
        jr c,.n2
        inc hl
        ld a,(hl)
        cp e
        jr c,.n3
        inc hl
        ld c,(hl)
        inc hl
        call mine_on
        jr c,.n5
        ld a,c
        ret
.n0:    inc hl
.n1:    inc hl
.n2:    inc hl
.n3:    inc hl
        inc hl
.n5:    inc hl
        djnz .l
        xor a
        ret

; HL -> field's first mission: carry if the field is not laid yet
mine_on:
        ld a,(game_mode)
        cp GM_CAREER
        jr z,.c
        or a
        ret
.c:     ld a,(mis_no)
        cp (hl)
        ret

mine_in:    db 0

; ---------------------------------------------------------------------
; weather: sea_state 0 calm .. 3 gale, fog.  Drawn at mission start.
wx_init:
        xor a
        ld (sea_state),a
        ld (fog),a
        ld a,(game_mode)
        cp GM_TUT
        ret z
        cp GM_CAREER
        jr nz,.r
        ld a,(mis_no)           ; the first live patrol is always calm
        or a
        ret z
.r:     call rnd
        ld b,0
        cp 100
        jr c,.s
        inc b
        cp 180
        jr c,.s
        inc b
        cp 230
        jr c,.s
        inc b
.s:     ld a,b
        ld (sea_state),a
        cp 2
        ret nc                  ; no fog in a blow
        call rnd
        cp 26
        ret nc
        ld a,1
        ld (fog),a
        ret

; clock_tod: fog cuts visibility to 2.5 km, a gale to three quarters
wx_vis:
        ld a,(fog)
        or a
        jr z,.g
        ld hl,(cur_vis)
        ld de,2500
        or a
        sbc hl,de
        ret c
        ld (cur_vis),de
        ret
.g:     ld a,(sea_state)
        cp 3
        ret nz
        ld hl,(cur_vis)
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        or a
        sbc hl,de
        ld (cur_vis),hl
        ret

; HL = asdic range -> rough sea: x3/4, gale: x1/2
wx_sonar:
        ld a,(sea_state)
        cp 2
        ret c
        ld d,h
        ld e,l
        srl d
        rr e
        cp 3
        jr z,.half
        srl d
        rr e
        or a
        sbc hl,de
        ret
.half:  ex de,hl
        ret

; once a game second near the surface: the sea heaves the boat about
wx_heave:
        ld a,(sea_state)
        cp 2
        ret c
        call wx_sound
        ld a,(sub_depth+1)
        cp 2
        ret c
        cp 25
        ret nc
        ld a,(sea_state)
        cp 3
        ld b,0x3F
        jr nz,.m
        ld b,0x7F
.m:     call rnd
        and b
        srl b
        sub b                   ; -b/2 .. +b/2 (m/256 s)
        ld e,a
        ld d,0
        bit 7,a
        jr z,.p
        dec d
.p:     ld hl,(sub_vz)
        add hl,de
        ld (sub_vz),hl
        ret

; storm sounds: breaking seas (louder the shallower), gale howl on the surface
wx_sound:
        ld a,(sub_depth+1)
        cp 20
        ret nc
        call rnd
        and 3
        ld b,a                  ; pan 0..2 (3 = centre too)
        cp 3
        jr c,.pn
        ld b,PAN_C
.pn:    call rnd
        ld c,a
        ld a,(sea_state)
        cp 3
        ld a,c
        jr z,.g
        cp 64                   ; rough: a sea every 4 s or so
        jr nc,.w
.s:     ld a,FX_WAVE
        call snd_amb
.w:     ld a,(sea_state)
        cp 3
        ret nz
        ld a,(sub_depth+1)
        cp 3
        ret nc                  ; the wind only on the surface
        call rnd
        cp 80
        ret nc
        ld a,FX_WIND
        ld b,PAN_C
        jp snd_amb
.g:     cp 140                  ; gale: every other second
        jr c,.s
        jr .w

; H page / minute 1: "WEATHER: ROUGH SEA, FOG"
wx_msg:
        ld de,h_wx
        ld a,1
        call post_msg
wx_text:
        ld a,(sea_state)
        add a,a
        ld l,a
        ld h,0
        ld de,wx_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        call pstr
        ld a,(fog)
        or a
        ret z
        ld de,w_fog
        jp pstr
wx_tab: dw w_0, w_1, w_2, w_3

; =====================================================================
;  hospital ship: protected by the Geneva Convention, fully lit at night,
;  sails alone straight across the area (slot 15). Sinking it = court martial.
; =====================================================================
HOSP_SLOT   equ MAX_SHIPS-1

; IX = ship -> HL = its visual range (preserves BC, DE, IX)
ship_vis:
        ld hl,(cur_vis)
        ld a,(ix+SH_TYPE)
        cp T_HOSP
        ret nz
        ld a,(fog)
        or a
        ret nz
        call is_night
        ret nc
        ld hl,7000              ; lit up: seen from far at night
        ret

; new game: sometimes a hospital ship crosses the area
hosp_init:
        ld a,(game_mode)
        cp GM_TUT
        ret z
        ld c,128                ; free patrol / random mission: 50%
        cp GM_CAREER
        jr nz,.ch
        ld a,(mis_no)
        cp 3
        ret c                   ; not in the first career patrols
        ld c,100                ; career: ~40%
.ch:    call rnd
        cp c
        ret nc
        ld ix,ships+HOSP_SLOT*SH_SIZE
        ld a,(ix+SH_TYPE)
        or a
        ret nz
        ld a,T_HOSP
        ld (ix+SH_TYPE),a
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_HP),2
        ld (ix+SH_TONS),0       ; no tonnage credit for it
        ld (ix+SH_SPD),0
        ld (ix+SH_SPD+1),12
        xor a
        ld (ix+2),a
        ld (ix+5),a
        ; across the middle: y = 12000..20160
        call rnd
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,12000
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        call rnd
        rrca
        ld hl,600
        ld a,64                 ; west -> east (Tripoli -> Messina)
        jr nc,.d
        ld hl,32100
        ld a,192
.d:     ld (ix+SH_HEAD),a
        ld (ix+3),l
        ld (ix+4),h
        call rnd
        and 31
        ld (ix+SH_PING),a
        ret

; IX = hospital ship: steady course and speed
hosp_tick:
        ld hl,0x0C00
        call speed_toward
        jp ship_move
