; =====================================================================
;  Land: coastlines and islands (page 2).  64 x 64 cells of 512 m,
;  2 bits per cell (0 sea, 1 low land, 2 hills, 3 mountains), see tools/land.py
; =====================================================================

; HL = x, DE = y (m) -> A = land class (0 sea); outside the area: sea.
; Preserves BC, DE, HL.
land_at:                        ; cells of 1024 m (64 km area)
        ld a,h
        cp 0xFA                 ; >= 64000: outside (or wrapped below 0)
        jr nc,.sea
        ld a,d
        cp 0xFA
        jr nc,.sea
        push hl
        push de
        push bc
        ld a,h
        rrca
        rrca
        and 63                  ; cx = x >> 10 (0..62)
        ld c,a
        ld a,d
        rrca
        rrca
        and 63                  ; cy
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
        call obj_xy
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
; (2026-12-19 test run: the telegraph stayed at full and the time warp on, so
; at X8 she hit again and again and was lost within a second; and A was
; overwritten before "cp 3", so even a slow touch cost 4 %)
aground:
        ld hl,sv_pos
        ld de,sub_obj+2
        ld bc,6
        ldir                    ; BC = 0
        ld hl,(sub_spd)
        call abs_hl
        ld a,h
        ld (sub_spd),bc
        push af                 ; speed (kn), for the damage below
        xor a
        ld (time_scale),a       ; time warp off, engines stopped
        inc a
        ld (telegraph),a
        ld a,10                 ; H page: aground hint for 10 game minutes
        ld (gr_hint),a
        ld de,m_aground         ; always say so, also when it only touched
        ld a,2                  ; (Balázs heard the grinding, saw nothing)
        call post_msg
        pop af
        cp 3
        ret c                   ; slow: no damage
        ld a,4
        ld c,0
        jp add_damage_z
sv_pos:     ds 6
gr_old:     db 0
; gr_hint: vars.asm (page 0/1: the H page overlay reads it)

; ---------------------------------------------------------------------
; horizon silhouettes: islands and mountains above the sea line
; (called from draw_periscope before the ships)
draw_land:
        ld a,(sub_depth+1)
        cp 15
        ret nc                  ; only at periscope depth or on the surface
        ; distances, sizes: recomputed every 8th picture or on a zoom change
        ld a,(zoom)
        ld hl,dl_zoom
        cp (hl)
        ld (hl),a
        ld a,1
        jr nz,.u
        ld hl,dl_cnt            ; (it was frame_cnt: a steady 4-frame loop could
        inc (hl)                ; miss frame 0 of 8 for ever, the coast stood still)
        ld a,(hl)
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
        ld hl,coast_draw        ; the near coast on top (coast.asm, code3)
        jp yc_hl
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
        call dsub
        push hl
        ld l,(ix+2)
        ld h,(ix+3)
        ld de,(sub_y)
        call dsub
        pop de
        push de
        push hl
        call approx_dist
        ld (dl_d),hl
        pop hl
        pop de
        call atan2
        ld (dl_brg),hl
        ; visible?  four times the visual range (land is high and large); on a
        ; clear night 16 km, as far as the town lights: the lights must not
        ; stand over bare water (Balázs 2026-12-23)
        call is_night
        jr nc,.day
        ld a,(fog)
        dec a
        ld hl,16000
        jr nz,.lim
.day:   ld hl,(cur_vis)
        add hl,hl
        jr c,.vok
        add hl,hl
        jr c,.vok
.lim:   ld de,(dl_d)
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
        call div16              ; kept at X1 scale (x4 when drawn zoomed)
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
.cx:    ; centre x of the feature in dl_brg / dl_w -> dl_xc, carry: off the view
        ld hl,(dl_brg)
        call brg_px
        ; off screen?  |rel| > 160 + w
        push hl
        call abs_hl
        ex de,hl
        ld hl,(dl_w)
        call .zm
        ld bc,170
        add hl,bc               ; limit = w + 170
        or a
        sbc hl,de               ; limit - |rel|
        pop hl
        ret c
        ld de,160
        add hl,de
        ld (dl_xc),hl
        or a
        ret
.draw:  call .cx
        ret c
        ld hl,(dl_w)
        ld h,l
        ld l,0
        ld (dl_hw),hl           ; half width 8.8
        ld b,HORIZON-1
        ld a,(dl_h)
        ld c,a
.row:   push bc
        ld a,(dl_hw+1)
        ld l,a
        ld h,0
        call .zm                ; half width in pixels
        ex de,hl
        ld hl,(dl_xc)
        push hl
        or a
        sbc hl,de
        ex (sp),hl              ; x0 on the stack
        add hl,de
        inc hl                  ; x1
        pop de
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
dl_cnt:     db 0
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
        cp 1
        jr nz,.ng
        call is_night
        ld a,51
        ret c
        dec a
        ret
.ng:    cp 2                    ; overcast / rain: the grey sky of the gale
        jr nc,.ov
        ld a,(sea_state)
        cp 3
        jr nz,.nt
.ov:    call is_night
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

; HL = bearing -> pixels right of the view's middle
brg_px: ld de,(view_brg)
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
        ret

; HL = x, DE = y (m) -> carry if off the view, else HL = screen x, (nl_d) = dist
nl_proj:
        ld bc,(sub_x)
        call dsub_bc
        ex de,hl
        ld bc,(sub_y)
        call dsub_bc ; DE = dx, HL = dy
        push de
        push hl
        call approx_dist
        ld (nl_d),hl
        pop hl
        pop de
        call atan2
        call brg_px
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
        call nl_star
.nfl:   call is_night
        ret nc
        ; lighthouses
        ld ix,light_tab
        ld b,LIGHT_N
.ll:    push bc
        call .one
        pop bc
        ld de,3
        add ix,de
        djnz .ll
        ; towns: a few lights leaking through the blackout, on the silhouettes
        ; that draw_land has just drawn (none where no land is in sight)
        ld hl,dl_cache
        ld b,LAND_NF
.tl:    push bc
        push hl
        ld a,(hl)
        or a
        call nz,.town
        pop hl
        ld de,8
        add hl,de
        pop bc
        djnz .tl
        ; an air raid over Malta: flak bursts above the island
        ld a,(clk_min)
        and 16
        ret nz
        ld hl,(sub_x)
        ld de,24000
        or a
        sbc hl,de
        ret nc
        ; one burst every 0.64 s: it stays where it is, a flash and then a spark
        ; (a new random place in every picture looked like a jumping dot)
        ld a,(frame_cnt)
        ld c,a
        and 31
        cp 16
        ret nc
        ld (nl_w),a
        xor c
        ld hl,clk_min
        add a,(hl)
        ld l,a
        ld h,high tbl_sin       ; bytes of the tables (whole pages) as fixed random numbers
        ld c,(hl)
        inc h
        ld b,(hl)
        push bc
        ld hl,3000
        ld de,60000
        call nl_proj
        pop bc
        ret c
        ld a,c
        and 63
        sub 32
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de
        ld a,b
        and 15
        add a,HORIZON-27
        ld b,a
        ld a,(nl_w)
        cp 9
        jp nc,nl_dot
        jp nl_star
.town:  ld a,l
        ld (nl_seed),a
        inc hl
        ld de,dl_brg
        ld bc,7
        ldir
        call draw_land.cx
        ret c
        ; 4 lights at fixed pseudo-random spots, each one goes out at times
        ; in the inner half of the silhouette, at its foot: always on the land
        ld c,4
.tp:    push bc
        ld a,(nl_seed)
        ld b,a
        add a,a
        add a,a
        add a,b
        add a,37
        ld (nl_seed),a          ; seed*5+37
        ld e,a
        ld a,(dl_w)
        ld d,a
        call mul8x8_de          ; HL = seed * w
        srl h
        ld l,h
        ld h,0
        call draw_land.zm
        ld a,(nl_seed)
        rra
        jr c,.tpp
        ex de,hl
        ld hl,0
        or a
        sbc hl,de               ; left of the centre
.tpp:   ld de,(dl_xc)
        add hl,de
        ex de,hl
        ld hl,clk_sec           ; steady; now and then one goes out for a second
        ld a,(nl_seed)
        ld b,a
        add a,(hl)
        and 15
        jr z,.tpn
        ld a,b
        and 1
        add a,HORIZON-2
        ld b,a
        ld hl,1
        add hl,de
        ld a,3
        call hline
.tpn:   pop bc
        dec c
        jr nz,.tp
        ret
.one:   ; light_tab: x, y (256 m), period (s) << 2 | flashes - 1
        ld a,(sub_x+1)          ; more than 22 km east or west: out of sight
        sub (ix+0)
        jr nc,.dx
        neg
.dx:    cp 86
        ret nc
        ; lit?  Malta and Gozo: for us, when we are near the island
        ld a,(ix+1)
        cp 0xC0
        jr c,.axis
        bit 7,(ix+0)
        jr nz,.axis
        ld a,(sub_x+1)
        cp 51                   ; 13 km
        ret nc
        ld a,(sub_y+1)
        cp 191                  ; 49 km
        ret c
        jr .lit
.axis:  ld hl,(conv_wait)       ; theirs: while their convoy is at sea
        ld a,h
        or l
        ret nz
.lit:   ld h,(ix+0)
        ld d,(ix+1)
        ld e,a                  ; (within 256 m: any low byte)
        ld l,e
        call nl_proj
        ret c
        ld de,(nl_d)
        push hl
        ld hl,22000
        or a
        sbc hl,de
        pop hl
        ret c
        ; its headland: a light never stands over bare water, also where the
        ; coast itself is too far to be drawn
        push hl
        ex de,hl
        ld b,HORIZON-4
.hr:    push bc
        push de
        ld a,b
        sub HORIZON-5
        add a,a
        add a,a
        ld l,a
        ld h,0
        push hl
        add hl,de
        ex (sp),hl
        ex de,hl
        or a
        sbc hl,de
        ex de,hl                ; DE = x - w
        pop hl                  ; HL = x + w
        ld a,2
        call hline
        pop de
        pop bc
        inc b
        ld a,b
        cp HORIZON
        jr nz,.hr
        pop hl
        ; its own rhythm: n flashes of a second, a second apart, in a period
        ld a,(ix+2)
        ld c,a
        and 3
        add a,a
        inc a
        ld b,a                  ; 2n - 1
        srl c
        srl c
        ld a,(clk_sec)
        add a,(ix+0)            ; not all in step
.pm:    sub c
        jr nc,.pm
        add a,c
        cp b
        ret nc
        rra
        ret c
        ld b,HORIZON-5
; B = top row, HL = x: a bright light, 3 rows
nl_star:
        call .d
        inc b
        dec hl
        call .d
        inc hl
        inc hl
        call .d
        inc b
        dec hl
.d:     push hl
        push bc
        call nl_dot
        pop bc
        pop hl
        ret

; render_ship ends here: gun flash, fires, the shaded stern light
ship_lights:
        ld ix,(rs_ship)
        ld a,(ix+SH_FLASH)
        or a
        jr z,.nf
        dec a
        ld (ix+SH_FLASH),a
        ld hl,imp_x             ; HL = x0 of the column (fire.asm)
        call yc_hl
        ex de,hl
        ld hl,5
        add hl,de
        ; a column up from the waterline, as high as the frames left
        ; (gun flash 6, torpedo hit 30: the water column falls back),
        ; at most 4x the ship's height
        ld a,(rs_h)
        add a,a
        add a,a
        ld c,a
        ld a,(ix+SH_FLASH)
        inc a
        cp c
        jr nc,.cap
        ld c,a
.cap:   ld a,(rs_wl)
        sub c
        ld b,a
        ld a,3
        call fill_box
.nf:    ld a,(rs_h)
        cp 3
        ret c                   ; too far for any detail
        ; fire and smoke on a damaged or sinking ship (code3 fire.asm)
        ld hl,ship_fire
        call yc_hl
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

fl_t:       db 0
fl_x:       dw 0
fl_y:       dw 0
nl_d:       dw 0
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
        call dpnum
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
mine_hit:                       ; (and by our own, spmine.asm)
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
        srl a
        ld d,a
        ld a,(sub_y+1)
        srl a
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
; wx_init: brfc overlay (brfl.asm wx_entry), stub in logst.asm (code2 room 2026-12-16)

; clock_tod: fog cuts visibility to 2.5 km, a gale to three quarters
wx_vis:
        ld a,(fog)
        cp 3
        jr z,.q                 ; rain: three quarters
        dec a
        jr nz,.g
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
.q:     ld hl,(cur_vis)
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
        ld a,(bt_on)            ; silent on the bottom (mex.asm): a quarter
        dec a
        jr nz,.w
        srl h
        rr l
        srl h
        rr l
.w:     ld a,(sea_state)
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
        cp 6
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
        sub b                   ; r = -b/2 .. +b/2 (m/256 s)
        ld hl,hv_last           ; kick r - (last r): the kicks add up to the
        ld c,(hl)               ; last r only, so the boat heaves around its
        ld (hl),a               ; depth (2026-12-23 "igy még merülünk": the
        sub c                   ; random kicks walked it metres off, at sea 3
        ld e,a                  ; from 15 m to 8 m in a minute)
        rla
        sbc a,a
        ld d,a
        ld hl,(sub_vz)
        add hl,de
        ld (sub_vz),hl
        ret

; ambient sonar (SETTINGS: SONAR PING, son_on): now and then, at X1 and
; deeper than 10 m, a distant ping and its echo through the hull
son_tick:
        ld a,(son_on)
        or a
        ret z
        ld a,(time_scale)
        or a
        ret nz
        ld a,(sub_depth+1)
        cp 14
        ret c
        call rnd
        cp 12                   ; about every 21 game s (~10 s at X1)
        ret nc
        call rnd
        and 1
        inc a                   ; PAN_L / PAN_R
        ld b,a
        ld a,FX_SONAR
        jp snd_amb

; storm sounds: breaking seas (louder the shallower), gale howl on the surface
wx_sound:
        ld a,(sub_depth+1)
        cp 24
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
        cp 7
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
        add a,a
        ret z
        ld e,a
        ld d,0
        ld hl,wx_ftab-2
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr

; rain (fog = 3): RAIN_N short streaks XORed into the view each frame. The old
; ones of this buffer are XORed away first (before anything is cleared), so
; whatever is under them comes back exactly.  rain_buf: per buffer a count and
; x lo, x hi, y per streak.
rain_erase:
        call rain_ptr
        ld a,(need_pal)         ; full redraw follows: just forget them
        ld b,a                  ; (this buffer's only: the second picture of a
        ld a,(force_full)       ; full redraw forgot the first one's new streaks
        or b                    ; too, they stood in the sky after the rain)
        jr z,.e
        ld (hl),0
        ret
.e:     ld b,(hl)
        ld (hl),a
        inc b
.l:     dec b
        ret z
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)
        push bc
        push hl
        call rain_streak
        pop hl
        pop bc
        jr .l
rain_draw:
        ld a,(fog)
        cp 3
        ret nz
        ld a,(title_mode)
        or a
        ret nz
        call rain_ptr
        ld (hl),RAIN_N
        ld b,RAIN_N
.l:     push bc
        push hl
        call rnd
        ld e,a
        call rnd
        and 61
        add a,e
        ld e,a
        sbc a,a
        neg                     ; A = carry
        ld d,a                  ; x 0..316
        call rnd
        and 0x7F
        cp VIEW_H-5
        jr c,.y
        sub 100
.y:     pop hl
        inc hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld (hl),a
        push hl
        call rain_streak
        pop hl
        pop bc
        djnz .l
        ret
rain_ptr:                       ; HL = this buffer's list, A = 0
        ld hl,rain_buf
        ld a,(back_buf)
        or a
        ret z
        ld hl,rain_buf+RAIN_SZ
        xor a
        ret
; A = y, DE = x: 4 pixels down to the left, colour 0 <-> 2 (the rows are
; ROWB apart: one address, then +ROWB and one pixel left per step; was 11 %
; of a rainy harbour frame, Balázs 2026-12-22 "a dokkban olyan lassú")
rain_streak:                    ; (x 0..2: the lower pixels wrap to the row above's end)
        ld l,a
        ld h,0
        add hl,hl
        ld bc,view_rowaddr
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,e
        and 3
        ld b,a                  ; pixel 0..3 in its byte
        srl d
        rr e
        srl d
        rr e
        add hl,de
        ld a,0x08               ; the low bit of pixel 0 only: colour 0 <-> 2,
        inc b                   ; grey (both bits gave colour 3, the golden
        jr .t                   ; light at night; Balázs 2026-12-22 "miért arany
.s:     rrca                    ; színű az eső éjjel?")
.t:     djnz .s
        ld c,a
        ld de,ROWB
        ld b,4
.p:     ld a,c                  ; colours 1 and 3 stay: the black bridge rail,
        rlca                    ; gun and hulls (1) turned golden (3) at night
        rlca                    ; (Balázs 2026-12-24); the tested bit does not
        rlca                    ; change, so the second XOR still restores all
        rlca
        and (hl)
        jr nz,.k
        ld a,c
        xor (hl)
        ld (hl),a
.k:     add hl,de
        rlc c                   ; one pixel left (0x08 -> 0x01: the byte before)
        bit 4,c
        jr z,.n
        ld c,1
        dec hl
.n:     djnz .p
        ret

; =====================================================================
;  hospital ship: protected by the Geneva Convention, fully lit at night,
;  sails alone straight across the area (slot 15). Sinking it = court martial.
; =====================================================================
HOSP_SLOT   equ MAX_SHIPS-1

; IX = ship -> HL = its visual range (preserves BC, DE, IX)
ship_vis:
        ld hl,(cur_vis)
        ld a,(ix+SH_TYPE)
        cp T_ESUB               ; enemy submarine: low silhouette, unseen submerged
        jr nz,.nes
        srl h
        rr l
        ld a,(ix+SH_LOST)
        or a
        ret z
        ld hl,0
        ret
.nes:   cp T_HOSP
        ret nz
        ld a,(fog)
        dec a
        ret z
        call is_night
        ret nc
        ld hl,7000              ; lit up: seen from far at night
        ret

; IX = hospital ship: steady course and speed
hosp_tick:
        ld hl,0x0C00
        call speed_toward
        jp ship_move

; =====================================================================
;  sky: clouds, sun, moon and stars in the periscope / bridge picture
;  (draw_periscope calls draw_sky before land and ships).  Menu item
;  SKY GRAPHICS (sky_on) turns it all off.
;  - 16 clouds round the horizon (gen/clouds.inc); how many show depends
;    on the sea state and the mission.  White with a grey underside
;    (colours 3 and 2: golden at dawn and dusk), dark grey in a gale.
;    They drift 2 units a game second.
;  - the sun by day (not in a gale), from ESE at 06:00 through the south
;    to WSW at 19:00, highest at noon (height squeezed into the picture).
;  - at night the moon (18:00-06:00, phase per mission) when cover < 12,
;    stars (gen/clouds.inc STARS) when cover < 8.  No clouds at night.
;  - nothing in fog.  Everything stays in rows 20..HORIZON-1.
;  Speed: the sky is drawn only when it changed for that back buffer (key
;  = cloud and star screen offsets, clock minute and hour, zoom, weather,
;  cover).  Otherwise only the rows the band clear wiped are redrawn.  The
;  sky rows are kept out of the band (hl_ymin/hl_ymax) like the reticle;
;  each buffer keeps its own sky extent to wipe on the next change.
; =====================================================================
SKY_KEY equ 8
draw_sky:
        ld hl,(hl_ymin)
        push hl
        call sky_key
        ld a,(back_buf)
        ld hl,sky_st
        or a
        jr z,.b0
        ld hl,sky_st+SKY_KEY+2
.b0:    ld (sky_ptr),hl
        ld de,sky_new
        ld b,SKY_KEY
.cmp:   ld a,(de)
        cp (hl)
        jr nz,.chg
        inc de
        inc hl
        djnz .cmp
        ; same sky: redraw only the rows the band clear wiped
        ld a,(back_buf)
        add a,a
        ld e,a
        ld d,0
        ld hl,band_tab
        add hl,de
        ld a,(hl)
        inc hl
        ld c,(hl)
        cp 12
        jr nc,.l2
        ld a,12
.l2:    ld (sky_lo),a
        ld a,c
        ld (sky_hi),a
        ld hl,(sky_ptr)         ; band misses this buffer's sky rows: done
        ld de,SKY_KEY
        add hl,de
        ld a,(sky_lo)
        inc hl
        cp (hl)                 ; lo > y1?
        jr z,.draw
        jr nc,.r
        dec hl
        ld a,c
        cp (hl)                 ; hi < y0?
        jr c,.r
        jr .draw
.chg:   ; new sky: wipe this buffer's old sky rows, keep the new key
        ld hl,(sky_ptr)
        ld de,SKY_KEY
        add hl,de
        ld b,(hl)
        inc hl
        ld a,(hl)
        sub b
        jr c,.nw
        inc a
        ld c,a
        call vclear_rows
.nw:    ld hl,cld_bb            ; new sky: forget the cloud bands
        ld b,12
.z:     ld (hl),0xFF
        inc hl
        djnz .z
        ld hl,sky_new
        ld de,(sky_ptr)
        ld bc,SKY_KEY
        ldir
        xor a
        ld (sky_lo),a
        dec a
        ld (sky_hi),a
.draw:  ld a,255
        ld (hl_ymin),a
        xor a
        ld (hl_ymax),a
        call sky_draw
        ld a,(sky_lo)
        or a
        jr nz,.r
        ld hl,(sky_ptr)         ; full redraw: remember the extent
        ld de,SKY_KEY
        add hl,de
        ld a,(hl_ymin)
        ld (hl),a
        inc hl
        ld a,(hl_ymax)
        ld (hl),a
.r:     pop hl
        ld (hl_ymin),hl
        ret

; the back buffer was cleared whole (render_view .full)
sky_inval:
        push af
        push hl
        ld a,(back_buf)
        ld hl,sky_st+SKY_KEY-1
        or a
        jr z,.b
        ld hl,sky_st+2*SKY_KEY+1
.b:     ld (hl),0xFF            ; key: cover byte 0xFF never matches
        inc hl
        ld (hl),255             ; extent empty
        inc hl
        ld (hl),0
        pop hl
        pop af
        ret

; both buffers hold something else (external view): wipe all sky rows next time
sky_inval_all:
        ld hl,sky_st+SKY_KEY-1
        call .one
        ld hl,sky_st+2*SKY_KEY+1
.one:   ld (hl),0xFF
        inc hl
        ld (hl),20
        inc hl
        ld (hl),HORIZON-1
        ret

; HL >>= sky_sh (arithmetic)
sky_shr:
        ld a,(sky_sh)
        ld b,a
.s:     sra h
        rr l
        djnz .s
        ret

sky_key:
        ld a,(zoom)
        or a
        ld a,5
        jr z,.z
        ld a,3
.z:     ld (sky_sh),a
        cp 5
        ld a,0x24               ; X1: 0x1400 + 120 px * 32
        jr z,.z2
        ld a,0x14               ; X4: 0x0500 + 480 px * 8
.z2:    ld (sky_rej),a
        call cld_count
        ld (cld_n),a
        ld b,a
        ld a,(sky_on)
        or a
        ld a,b
        jr nz,.on
        ld a,0xFE               ; off: one last wipe, then nothing
.on:    ld (sky_new+7),a
        ; drift with the game clock
        ld a,(clk_sec)
        ld hl,cld_last
        ld b,(hl)
        ld (hl),a
        sub b
        jr nc,.d1
        add a,60
.d1:    ld e,a
        ld d,0
        ld hl,(cld_drift)
        add hl,de
        add hl,de
        ld (cld_drift),hl
        ld de,(view_brg)
        or a
        sbc hl,de
        call sky_shr
        ld (sky_new),hl
        ld hl,0
        ld de,(view_brg)
        or a
        sbc hl,de
        call sky_shr
        ld (sky_new+2),hl
        ld a,(clk_min)
        ld (sky_new+4),a
        ld a,(clk_hour)
        ld (sky_new+5),a
        ld a,(sea_state)
        add a,a
        ld b,a
        ld a,(fog)
        add a,a
        add a,a
        add a,a
        or b
        ld b,a
        ld a,(zoom)
        or b
        ld (sky_new+6),a
        ret

; how many clouds: cld_cnt[sea*4 + (mission bits & 3)]
cld_count:
        ld a,(fog)              ; overcast / rain: the whole sky
        cp 2
        ld a,16
        ret nc
        ld a,(mis_rec+9)
        ld b,a
        ld a,(mis_rec+10)
        add a,b
        ld b,a
        ld a,(mis_no)
        add a,b
        and 3
        ld b,a
        ld a,(sea_state)
        add a,a
        add a,a
        add a,b
        ld e,a
        ld d,0
        ld hl,cld_cnt
        add hl,de
        ld a,(hl)
        ret

sky_draw:
        ld a,(title_mode)       ; no sun/clouds over the title lettering
        or a
        ret nz
        ld a,(sky_on)
        or a
        ret z
        ld a,(fog)
        dec a
        ret z
        call is_night
        jr c,.night
        ld a,(sea_state)
        cp 3
        jr z,.ns
        ld a,(fog)
        cp 2
        call c,sun_draw
.ns:    jr clouds_draw
.night: ld a,(cld_n)
        cp 8
        call c,stars_draw
        ld a,(cld_n)
        cp 12
        ret nc
        jp moon_draw

clouds_draw:
        ld bc,0x0202            ; gale, overcast, rain: dark grey all over
        ld a,(fog)
        cp 2
        jr nc,.c
        ld a,(sea_state)
        cp 3
        jr z,.c
        ld bc,0x0302            ; body 3, underside 2
.c:     ld (cld_shade),bc       ; cld_shade = C, cld_body = B
        ld a,(cld_n)
        or a
        ret z
        ld b,a
        ld ix,cld_tab
.lp:    push bc
        ld h,(ix+0)
        ld l,0
        ld de,(cld_drift)
        add hl,de
        ld de,(view_brg)
        or a
        sbc hl,de
        ld c,(ix+1)
        ld e,(ix+2)
        ld d,(ix+3)
        call sky_obj
        pop bc
        ld de,4
        add ix,de
        djnz .lp
        ret

; minutes since midnight -> HL
sky_min:
        ld a,(clk_hour)
        ld e,a
        ld d,0
        ld a,60
        call mul16x8
        ld a,(clk_min)
        ld e,a
        ld d,0
        add hl,de
        ret

; sun: up 06:00 (360) .. 19:00 (1140)
sun_draw:
        call sky_min
        ld de,360
        or a
        sbc hl,de
        ret c
        ld de,780
        sbc hl,de
        ret nc
        add hl,de               ; t = 0..779
        ex de,hl
        ld a,84                 ; f = t * 256/780
        call mul16x8
        ld a,h                  ; f 0..255
        ld bc,0x0303
        ld (cld_shade),bc
        ld de,sun_shape
        ld c,72                 ; azimuth 72 (ESE) .. 184 (WSW)
        ld b,112
        jr body_draw

; moon: up 18:00 (1080) .. 06:00, phase from the mission
moon_draw:
        call sky_min
        ld de,1080
        or a
        sbc hl,de
        jr nc,.p
        ld de,1440
        add hl,de
.p:     ld de,720
        or a
        sbc hl,de
        ret nc
        add hl,de
        ex de,hl
        ld a,91                 ; f = t * 256/720
        call mul16x8
        ld a,h
        ld bc,0x0303
        ld (cld_shade),bc
        ld de,moon_shape
        ld c,80
        ld b,96
        call body_draw
        ; phase: dark part = the same disc in sky colour, shifted left
        ld a,(mis_no)
        ld b,a
        ld a,(clk_day)
        add a,b
        and 3
        ret z                   ; full moon
        ld e,a
        ld d,0
        ld hl,moon_cut-1
        add hl,de
        ld a,(hl)
        ld (sky_dx),a
        xor a
        ld (cld_shade),a
        ld (cld_body),a
        ld a,(sky_f)
        ld de,moon_shape
        ld c,80
        ld b,96
        call body_draw
        xor a
        ld (sky_dx),a
        ret
moon_cut:   db -3,-5,-7         ; crescent, half, gibbous

; A = f (0..255 across the sky), C = azimuth hi at f=0, B = azimuth span,
; DE = shape, (sky_dx) = x shift in pixels.  Height: sin(f/2), squeezed
; into the picture: bottom row HORIZON-1 at f=0/255, HORIZON-26 at noon.
body_draw:
        ld (sky_f),a
        push de
        push bc
        ld e,a
        ld d,0
        ld a,b
        call mul16x8            ; HL = f * span
        pop bc
        ld a,c
        add a,h
        ld h,a                  ; azimuth
        ld a,(sky_dx)
        ld e,a
        add a,a
        sbc a,a
        ld d,a
        ex de,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; dx * 32
        add hl,de
        ld de,(view_brg)
        or a
        sbc hl,de
        push hl
        ld a,(sky_f)
        srl a
        call sin_a
        ld e,a
        ld d,0
        ld a,51
        call mul16x8            ; H = height 0..25
        ld a,HORIZON-1
        sub h
        ld c,a
        pop hl
        pop de
        ; fall into sky_obj

; HL = bearing relative to the view, C = bottom row at X1,
; DE = shape (half width, then x0,x1 per row bottom up, 0x80 ends)
sky_obj:
        ld (cld_sp),de
        ld a,(sky_rej)          ; |rel| < half view + widest shape
        ld b,a
        add a,h
        sla b
        cp b
        ret nc
        call sky_shr
        ld de,160
        add hl,de
        ld (cld_xc),hl
        ld de,(cld_sp)
        ld a,(de)
        ld e,a
        ld d,0
        ld a,(zoom)
        or a
        jr z,.hw
        ex de,hl
        add hl,hl
        add hl,hl
        ex de,hl
.hw:    push hl                 ; on screen?  xc+hw > 0 and xc-hw < 320
        add hl,de
        bit 7,h
        pop hl
        ret nz
        or a
        sbc hl,de
        bit 7,h
        jr nz,.on
        ld de,320
        sbc hl,de
        ret nc
.on:    ld a,(zoom)             ; X4: the height above the horizon is 4x as well,
        or a                    ; like the width (a cloud 9+ rows up at X1 leaves
        ld a,c                  ; the picture: the sky band is rows 20..55)
        jr z,.y
        ld a,HORIZON
        sub c
        add a,a
        add a,a                 ; 4 * height of the base
        cp HORIZON-20-11
        ret nc                  ; base (nearly) above the picture: leave it out
        neg
        add a,HORIZON
.y:     ld (cld_y),a            ; the shape is drawn 4x wide and tall at X4
        ld hl,sky_lo            ; all rows above the wiped band: nothing to do
        cp (hl)
        ret c
        ld a,(cld_shade)
        ld (cld_c),a
        ld hl,(cld_sp)
        inc hl
.row:   ld a,(hl)
        cp 0x80
        ret z
        push hl
        call cld_x
        ld (cld_x0),de
        pop hl
        inc hl
        ld a,(hl)
        inc hl
        push hl
        call cld_x
        ld (cld_x1),de
        ld a,(zoom)
        or a
        ld a,1
        jr z,.r
        ld a,4
.r:     ld (cld_rep),a
.rl:    ld a,(cld_y)
        cp 20
        jr c,.done
        call sky_rowok
        jr c,.skip
        ld b,a
        ld a,(cld_c)
        cp 3
        call z,cld_mk
        ld de,(cld_x0)
        ld hl,(cld_x1)
        call hline
.skip:  ld a,(cld_body)
        ld (cld_c),a
        ld hl,cld_y
        dec (hl)
        ld hl,cld_rep
        dec (hl)
        jr nz,.rl
        pop hl
        jr .row
.done:  pop hl
        ret

; A = 3, B = row: a cloud's white body.  Note its 4-row band in cld_bb, so
; fire.asm fire_pal leaves colour 3 of that band alone (the flames there
; stay white-hot instead of turning the cloud orange; Balazs 2026-12-17).
; Keeps B, returns A = 3.
cld_mk: ld a,b
        rrca
        rrca
        and 63
        ld e,a
        ld d,0
        ld hl,cld_bb-5
        add hl,de
        ld (hl),d               ; 0 = cloud (0xFF = none)
        ld a,3
        ret

; A = row: carry if it must not be drawn (outside 20..HORIZON-9 or outside
; sky_lo..sky_hi).  Keeps A.
sky_rowok:
        cp 20
        ret c
        cp HORIZON-8            ; no cloud in rows 48..55: the flame bands 12-13
        ccf                     ; there always glow orange (Balazs 2026-12-17)
        ret c
        push hl
        ld hl,sky_lo
        cp (hl)
        jr c,.x
        inc hl
        push bc
        ld b,a
        ld a,(hl)
        cp b
        ld a,b
        pop bc
.x:     pop hl
        ret

; A = signed offset in pixels (x4 when zoomed) -> DE = cld_xc + offset
cld_x:  ld l,a
        add a,a
        sbc a,a
        ld h,a
        ld a,(zoom)
        or a
        jr z,.n
        add hl,hl
        add hl,hl
.n:     ld de,(cld_xc)
        add hl,de
        ex de,hl
        ret

; stars: single pixels in colour 3
stars_draw:
        ld hl,stars
        ld b,N_STARS
.lp:    push bc
        ld a,(hl)
        inc hl
        ld c,(hl)
        inc hl
        push hl
        ld h,a
        ld l,0
        ld de,(view_brg)
        or a
        sbc hl,de
        ld a,h                  ; |rel| < 0x1600
        add a,0x16
        cp 0x2C
        jr nc,.nx
        call sky_shr
        ld de,160
        add hl,de
        bit 7,h
        jr nz,.nx
        ld de,320
        or a
        sbc hl,de
        jr nc,.nx
        add hl,de
        ld a,(zoom)
        or a
        ld a,c
        jr z,.y
        ld a,HORIZON
        sub c
        add a,a
        add a,a
        ld c,a
        ld a,HORIZON
        sub c
        jr c,.nx
.y:     call sky_rowok
        jr c,.nx
        ld (sky_row),a
        ld b,a
        ex de,hl
        ld a,3
        call pset
        ld a,(sky_row)          ; pset does not track the rows
        ld hl,hl_ymin
        cp (hl)
        jr nc,.t1
        ld (hl),a
.t1:    inc hl
        cp (hl)
        jr c,.nx
        ld (hl),a
.nx:    pop hl
        pop bc
        djnz .lp
        ret

cld_drift:  dw 0
cld_last:   db 0
cld_n:      db 0
cld_xc:     dw 0
cld_x0:     dw 0
cld_x1:     dw 0
cld_sp:     dw 0
cld_y:      db 0
cld_rep:    db 0
cld_c:      db 0
cld_shade:  db 0
cld_body:   db 0
sky_sh:     db 5
sky_rej:    db 0x24
sky_lo:     db 0
sky_hi:     db 0                ; must follow sky_lo
sky_f:      db 0
sky_dx:     db 0
sky_row:    db 0
sky_ptr:    dw sky_st
sky_new:    ds SKY_KEY
sky_st:     ds SKY_KEY
            db 255,0
            ds SKY_KEY
            db 255,0
        INCLUDE "gen/clouds.inc"

; ---------------------------------------------------------------------
; seabed under the boat -> floor_d (m).  Mirrors tools/land.py seabed():
; 20 m per cell of distance to the nearest land (rings out to FLOOR_R),
; open sea 176..191 m, banks (bank_tab) cap it, or 0x80|d sets a minimum.  Only when the cell changes.
FLOOR_R equ 8
floor_tick:
        ld a,(sub_x+1)
        srl a
        srl a
        ld b,a                  ; cx
        ld a,(sub_y+1)
        srl a
        srl a
        ld c,a                  ; cy
        ld hl,(fl_cell)
        ld a,l
        cp b
        jr nz,.new
        ld a,h
        cp c
        ret z
.new:   ld a,l                  ; moved one cell: the distance to land changed by
        sub b                   ; at most 1, so start at the last ring - 1
        call .near
        jr nz,.all
        ld a,h
        sub c
        call .near
        jr nz,.all
        ld a,(fl_rp)
        or a
        jr z,.st
        dec a
        jr .st
.all:   xor a                   ; jumped (start, load): search from the boat out
.st:    ld l,b
        ld h,c
        ld (fl_cell),hl
.ring:  ld (fl_r),a
        neg
        ld (fl_dy),a
.row:   ld a,(fl_dy)
        ld b,a
        ld a,(fl_r)
        cp b
        jr z,.full
        neg
        cp b
        jr z,.full
        call .test              ; dx = -r
        jr nz,.hit
        ld a,(fl_r)
        call .test              ; dx = +r
        jr nz,.hit
        jr .nrow
.full:  ld a,(fl_r)
        neg
.fl:    ld (fl_dx),a
        call .test
        jr nz,.hit
        ld a,(fl_dx)
        ld b,a
        ld a,(fl_r)
        cp b
        jr z,.nrow
        ld a,b
        inc a
        jr .fl
.nrow:  ld a,(fl_dy)
        ld b,a
        ld a,(fl_r)
        cp b
        jr z,.nring
        ld a,b
        inc a
        ld (fl_dy),a
        jr .row
.nring: ld a,(fl_r)
        inc a
        cp FLOOR_R+1
        jr c,.ring
        ld (fl_rp),a
        call .hash              ; open sea
        and 15
        add a,176
        jr .bank
.hit:   ld a,(fl_r)
        ld (fl_rp),a
        or a
        ld a,6
        jr z,.bank
        ld a,(fl_r)
        add a,a
        add a,a
        ld b,a
        add a,a
        add a,a
        add a,b                 ; r * 20
        sub 8
        ld b,a
        call .hash
        and 7
        add a,b
.bank:  ld (floor_d),a
        ld hl,bank_tab
        ld b,BANK_N
.bk:    ld de,(fl_cell)         ; e = cx, d = cy
        ld a,e
        cp (hl)
        jr c,.bn
        inc hl
        ld a,d
        cp (hl)
        dec hl
        jr c,.bn
        inc hl
        inc hl
        ld a,(hl)
        cp e
        dec hl
        dec hl
        jr c,.bn
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        cp d
        dec hl
        dec hl
        dec hl
        jr c,.bn
        push hl
        inc hl
        inc hl
        inc hl
        inc hl
        ld c,(hl)               ; bank depth
        pop hl
        ld a,(floor_d)
        bit 7,c
        jr z,.cap
        res 7,c                 ; 0x80 | minimum: a deep basin
        cp c
        jr nc,.bn
        jr .set
.cap:   cp c
        jr c,.bn
        jr z,.bn
.set:   push hl
        call .hash
        pop hl
        and 7
        add a,c
        ld (floor_d),a
.bn:    ld de,5
        add hl,de
        djnz .bk
        ret
; A = old - new cell coordinate -> Z if -1..1
.near:  inc a
        cp 3
        jr c,.nz
        or 1
        ret
.nz:    xor a
        ret
; A = dx -> NZ if land at (cx + dx, cy + dy); off the map = sea
.test:  ld hl,(fl_cell)
        add a,l
        cp 64
        jr nc,.sea
        add a,a                 ; cell -> 256 m: x 4 (until BUILD 297 x 2, the
        add a,a                 ; scale of the former 32 km area: the seabed did
        ld l,a                  ; not follow the coasts)
        ld a,(fl_dy)
        add a,h
        cp 64
        jr nc,.sea
        add a,a
        add a,a
        ld d,a
        ld e,0
        ld h,l
        ld l,e
        call land_at
        or a
        ret
.sea:   xor a
        ret
; A = (cx*7 xor cy*13) and 255
.hash:  ld hl,(fl_cell)
        ld a,l
        add a,a
        add a,a
        add a,a
        sub l
        ld e,a
        ld a,h
        add a,a
        add a,h
        add a,a
        add a,a
        add a,h                 ; cy * 13
        xor e
        ret
