; =====================================================================
;  extp: overlay in SEG_PN behind the panel bitmap and its clean copy (PN_COPY_END; the
;  end must stay below the chart's ml_dirty).  DAT entry extp, loaded by
;  panel_init: full-screen pages use the whole segment, so it is only there
;  while the patrol view is on (pic_on = 0).  Run through zc_go with
;  A = SEG_PN (page 2 = code2).  No drawing here: page 3 is not the view.
;  2026-12-23, Balázs: "A mélyben lévő tengeralattjáróból nem lehetett
;  hallani a ... közel elmenő hajók motorzúgását?" and "oldalnézetben
;  lehessen látni a hajónk sérüléseit".
; =====================================================================
; ---- outside view: hull rows, damage, bubbles, Lewis gun -> list in dat_buf
; (dy, x0, x1, colour; 0x80 ends it).  The first byte is never 0xA5, so the
; coast cache kept there (coast.asm CD_REC) is seen as invalid.
; ---- depth charges in the outside view (Balázs 2026-12-26: "A mélységi bombák
; legyenek láthatóak oldalnézetben").  ex_build is run until ex_ph is 0 again: the
; charges on our port side, our hull, those to starboard (we look from there), then
; an empty list.  A charge gets a list and a centre column (ex_cx) of its own.
ex_cx   equ render_ext.cx
ex_ph   equ render_ext.ph
ex_build:
        ld hl,ex_ph             ; (view2.asm)
        ld a,(hl)
        inc (hl)
        cp MAX_DC+2
        jp z,ex_hull
        push ix
        ld de,dat_buf
        ld (ex_row.wp+1),de
        sub 2
        jr nc,.nf
        call ex_floor           ; first the bottom, left and right half
        jr .out
.nf:
        cp 2*MAX_DC+1
        jr c,.c
        ld (hl),0
        jr .out
.c:     ld c,0x80               ; port: bearing off the bow 128..255
        cp MAX_DC
        jr c,.p
        sub MAX_DC+1
        ld c,0
.p:     add a,a
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld ix,dcs
        add ix,de
        ld a,(ix+0)
        or a
        call nz,ex_dc
.out:   ld hl,(ex_row.wp+1)
        ld (hl),0x80
        pop ix
        ret
; ---- the bottom (Balázs 2026-12-28: "oldalnézetben (v) látszódjon a tengerfenék, ha
; közel van, vagy ha leértünk").  Its body is the palette's (ext_palette: the bands
; below row ext_fr); here a dark edge down to the next band, low mounds on it and
; ripples below, wider towards us.  They have places on a ring of 256 pixels that goes
; by as we run.  A = 0xFE, 0xFF: the left, the right half
ex_floor:
        ld hl,80
        rra
        jr nc,.l
        ld l,240
.l:     ld (ex_cx+1),hl
        ld a,(ext_odo+1)
        add a,l
        ld (.sc+1),a
        ld a,(ext_fr)
        cp VIEW_H+4
        ret nc
        ld de,0xB050            ; -80 .. 80
        ld c,1
.rm:    call ex_row
        ld b,a
        and 3
        ld a,b
        jr nz,.rm
        ld ixl,37
        ld b,5
.h:     call .nx
        jr nc,.hn
        and 15
        add a,8
        call .wd
        push bc
        ld b,3
        ld a,(ext_fr)
.h1:    dec a
        call ex_row
        dec a
        inc d
        inc d
        inc d
        dec e
        dec e
        dec e
        djnz .h1
        pop bc
.hn:    djnz .h
        ld a,(ext_fr)
        add a,5
.r:     ld ixh,a
        call .nx
        jr nc,.rn
        ld a,(ext_fr)
        ld e,a
        ld a,ixh
        sub e
        rrca
        rrca
        rrca
        and 7
        add a,2
        call .wd
        ld a,ixh
        call ex_row
.rn:    ld a,ixh
        add a,3
        cp VIEW_H
        jr c,.r
        ret
; the next place: D = x from the centre, A = a number, C: near this half
.nx:    ld a,ixl
        ld e,a
        add a,a
        add a,a
        add a,e
        add a,71
        ld ixl,a
.sc:    sub 0
        add a,100
        cp 200
        ret nc
        sub 100
        ld d,a
        ld a,ixl
        rrca
        rrca
        rrca
        scf
        ret
; D .. E = D -+ A
.wd:    ld l,a
        add a,d
        ld e,a
        ld a,d
        sub l
        ld d,a
        ret
ex_dc:  push bc
        call obj_delta
        push de
        push hl
        call approx_dist
        ld a,l
        ld (.ds+4),a
        ld a,h
        or a
        pop hl
        pop de
        jp nz,.x                ; 256 m and more
        call atan2
        pop bc
        ld a,(sub_head+1)
        ld b,a
        ld a,h
        sub b
        ld b,a
        xor c
        rla
        ret c                   ; the other side
        push bc
        ld a,b
        call .ds                ; metres abeam
        call abs_hl
        pop bc
        ld a,l
        cp 75                   ; farther off it cannot hurt us
        ret nc
        ld a,b
        add a,64
        call .ds                ; metres along our hull, 3 px each
        ld e,l
        ld d,h
        add hl,hl
        add hl,de
        ld de,160
        add hl,de
        ld (ex_cx+1),hl
        ld a,(ix+1)             ; 3 rows per metre
        ld hl,sub_depth+1
        sub (hl)
        ld l,a
        sbc a,a
        ld h,a
        ld e,l
        ld d,h
        add hl,hl
        add hl,de
        ld a,(ext_by)
        add a,20
        ld e,a
        ld d,0
        add hl,de
        ld a,h
        or a
        ret nz
        ld a,l
        cp 168
        ret nc
        sub 20                  ; near the picture (rows above it are 200..255)
        ld b,a
        ld a,(ix+5)             ; pictures since it went a step (15 rows) down
        cp 14                   ; (ships.asm dc_one)
        jr nc,.f
        inc (ix+5)
.f:     ld c,a
        ld a,(ix+0)
        dec a
        jr nz,.b
        ld a,b                  ; falling
        add a,c
        ld de,0xFD04            ; the drum: 6 x 4, lit from above
        ld c,3
        call ex_row
        ld c,2
        call ex_row
        call ex_row
        ld c,1
        call ex_row
        sub 8                   ; the bubble it leaves behind
        ld c,3
        ld de,0x0001
        jr ex_row
.x:     pop bc
        ret
.ds:    call sin_a
        ld hl,0
        jp mulsin
; gone off: a white flash that grows, then its bubbles rise for some seconds
.b:     ld e,a                  ; 1: the flash, 2.. : seconds after it
        dec a
        add a,a
        add a,a                 ; they rise
        neg
        add a,b
        ld l,a                  ; centre row
        ld d,16
        ld b,e
        dec b
        jr nz,.r1               ; the first second: radius 2 .. 16
        inc c
        inc c
        ld d,c
.r1:    ld a,d                  ; D radius, E = -r .. r, C row, B 0 = flash
        neg
        ld e,a
        add a,l
        ld c,a
.rl:    push bc
        push de
        call rnd
        ld l,a
        ld a,b
        or a
        ld a,l
        jr z,.fl
        and 31                  ; bubbles: one short span at a random place
        sub 16
        ld d,a
        ld a,l
        rlca
        rlca
        rlca
        and 7
        cp b                    ; fewer and fewer
        jr c,.sk
        srl a
        add a,d
        jr .dr
.fl:    and 1                   ; the flash: a ragged edge
        ld l,a
        ld a,e
        or a
        jp p,.q
        neg
.q:     ld h,a                  ; half width: 1.5 r - |row|, at most r
        ld a,d
        srl a
        add a,d
        sub h
        cp d
        jr c,.w
        ld a,d
.w:     add a,l
        neg
        ld d,a
        neg
.dr:    ld e,a
        ld a,c
        ld c,3
        call ex_row
.sk:    pop de
        pop bc
        inc c
        ld a,e
        inc e
        cp d
        jr nz,.rl
        ret
; row A of the picture, x D .. E from the centre, colour C -> the list; under the
; water only.  A + 1 comes back
ex_row: cp VIEW_H
        jr nc,.n
        ld hl,ext_ys            ; 0xFF: the surface is above the picture
        ld l,(hl)
        inc l
        cp l
        jr c,.n
        ld hl,ext_by
        push af
        sub (hl)
.wp:    ld hl,0
        ld (hl),a
        inc hl
        ld (hl),d
        inc hl
        ld (hl),e
        inc hl
        ld (hl),c
        inc hl
        ld (.wp+1),hl
        pop af
.n:     inc a
        ret
; the hull
ex_hull:
        ld hl,160
        ld (ex_cx+1),hl
        push ix
        ld de,dat_buf
        ld hl,ext_hull
        call ex_cp
        ld ix,xd_tab
        ld hl,sec_cond
        ld b,6
.s:     push bc
        ld a,(hl)
        inc hl
        push hl
        cp 75
        jr nc,.n
        ld bc,2                 ; stage 1
        cp 50
        jr nc,.st
        ld c,4
        cp 25
        jr nc,.st
        ld c,6
.st:    push af
        push ix
        pop hl
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        call ex_cp
        pop af
        cp 50
        call c,ex_rise
.n:     ld bc,8
        add ix,bc
        pop hl
        pop bc
        djnz .s
        ld hl,ext_lew           ; stowed: its first byte is 0xFF
        call ex_cp
        ld a,0x80
        ld (de),a
        pop ix
        ret
ex_cp:  ld a,(hl)               ; packed rows (HROW) -> dy, x0, x1, colour
        inc hl
        cp 0xFF
        ret z
        push af
        and 31
        sub 20
        ld (de),a
        inc de
        ldi
        ldi
        pop af
        rlca
        rlca
        rlca
        and 7
        cp 5
        jr nz,.n5
        push hl                 ; a row of a hole: its torn rim first
        ld h,d
        ld l,e
        dec hl
        ld b,(hl)
        inc (hl)
        inc (hl)
        dec hl
        ld c,(hl)
        dec (hl)
        dec (hl)
        dec hl
        ld a,(hl)
        ex de,hl
        ld (hl),2
        inc hl
        ld (hl),a
        inc hl
        ld (hl),c
        inc hl
        ld (hl),b
        inc hl
        ex de,hl
        pop hl
        xor a
.n5:    ld (de),a
        inc de
        cp 4                    ; a plate gone from the outline: the water line
        jr nz,ex_cp             ; shows there in its row
        push hl
        ld hl,-4
        add hl,de
        ld a,(ext_by)
        add a,(hl)
        ld hl,ext_ys
        cp (hl)
        ld a,3
        jr z,.w
        xor a
.w:     pop hl
        dec de
        ld (de),a
        inc de
        jr ex_cp
; a holed section: bubbles rise under water, thin smoke on the surface
ex_rise:
        ld b,3
.l:     push bc
        ld hl,dat_buf+DAT_BUFSZ-32
        or a
        sbc hl,de
        jr c,.q                 ; the list is full
        call rnd
        ld b,a                  ; B: random height, C: random place
        call rnd
        and 7
        ld c,a
        ld a,(sub_depth+1)
        cp 6
        jr c,.sm
        ld a,b
        and 63                  ; bubbles: up to 63 rows, not above the water
        neg
        add a,(ix+1)
        ld b,a
        ld hl,ext_by
        add a,(hl)
        ld l,a
        ld a,(ext_ys)
        inc a
        jr z,.dr
        cp l
        jr nc,.q
.dr:    ld h,3                  ; white, 2 px
        ld a,(ix+0)
        add a,c
        ld c,a
        ld l,2
        jr .put
.sm:    ld a,b                  ; smoke: up to 31 rows, drifts aft, wider higher up
        and 31
        ld l,a
        neg
        add a,(ix+1)
        ld b,a
        ld a,(ix+0)
        add a,c
        srl l
        sub l
        ld c,a
        srl l
        inc l
        inc l
        ld h,2
.put:   call .row               ; two rows of L px from x C, colour H
        inc b
        call .row
.q:     pop bc
        djnz .l
        ret
.row:   ld a,b
        ld (de),a
        inc de
        ld a,c
        ld (de),a
        inc de
        add a,l
        ld (de),a
        inc de
        ld a,h
        ld (de),a
        inc de
        ret

; radar: land class every RAD_STEP m along the view bearing -> rad_pf
; (scl_tab is free scratch while the radar is shown)
rad_prof:
        ld hl,(sub_head)        ; antenna bearing = view bearing
        ld de,(peri_rel)
        add hl,de
        ld (view_brg),hl
        ld hl,sub_obj
        ld de,rad_obj
        ld bc,8
        ldir
        ld ix,rad_obj
        ld iy,rad_pf
        ld b,RAD_NP
.l:     push bc
        ld b,RAD_STEP/125       ; move_obj takes a signed 8.8 distance
.m:     push bc
        ld a,(view_brg+1)
        ld hl,125*256
        call move_obj
        pop bc
        djnz .m
        call land_obj
        ld (iy+0),a
        inc iy
        pop bc
        djnz .l
        ld hl,air_st            ; the patrol plane (code2 vars) for code3
        ld de,rad_air
        ldi
        ldi
        ld a,(air_brg)
        ld (de),a
        inc de
        ld bc,3
        ldir
        ret

; ---- outside view: true scale, the sprite is ~2.8 px per metre, so the boat sinks
; 3 rows per metre (offset 3*depth-8, 0 near the surface: the keel row is then
; about at the real keel depth, the tower top at d-7.4 m); after EXT_SINK rows the
; camera follows it down.  From 25 m above the bottom she is held higher in the
; picture, so that the bottom comes into it at about 15 m
ext_geo:
        ld hl,ext_fd            ; the bottom changes by cells of the map: 1 m a picture
        ld a,(ext_ys_old)       ; (0xFE: the view has just been opened)
        cp 0xFE
        ld a,(floor_d)
        jr z,.sn
        cp (hl)
        jr z,.sn
        ld a,(hl)
        inc a
        jr nc,.sn
        sub 2
.sn:    ld (hl),a
        ld hl,sub_depth+1
        ld c,(hl)
        sub c
        jr nc,.c
        xor a
.c:     ld b,a                  ; metres under the keel
        cp 25
        jr c,.k
        ld a,25
.k:     add a,a
        add a,a
        add a,EXT_Y0+EXT_SINK-100
        cp 62
        jr nc,.cp
        ld a,62
.cp:    ld (.cap+1),a
        ld l,c
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; 3 * depth
        ld de,-8
        add hl,de
        jr c,.p
        ld hl,0
.p:     ld a,h
        or a
        jr nz,.big
        ld a,l
        cp EXT_SINK
        jr c,.sk
.big:   ld a,EXT_SINK
.sk:    add a,EXT_Y0
.cap:   cp 0
        jr c,.by
        ld a,(.cap+1)
.by:    ld (ext_by),a           ; boat centre row
        ex de,hl                ; DE = offset
        ld l,a
        ld h,0
        or a
        sbc hl,de               ; surface row = boat row - offset
        ld a,l
        jr nc,.ys
        ld a,0xFF               ; surface above the picture
.ys:    ld (ext_ys),a
        ld a,b                  ; the bottom's row
        cp 40
        ld a,0xFF
        jr nc,.fr
        ld a,(ext_by)
        add a,4
        add a,b
        add a,b
        add a,b
.fr:    ld hl,ext_fr
        ld b,(hl)
        ld (hl),a
        cp b
        ld hl,ext_ys_old
        ld b,(hl)
        ld (hl),c
        jr nz,ext_palette
        ld a,c
        cp b
        jr nz,ext_palette
        ld a,(need_pal)
        or a
        ret z
        jr ext_palette
ext_fd: db 0                    ; the bottom as shown (m)
ext_fr: db 0xFF                 ; its row
; band palette: sky above the surface row, water below, darker with depth
ext_palette:
        ld ix,ext_pal
        ld b,0                  ; band
.lp:    ld a,b
        add a,a
        add a,a                 ; y
        ld c,a
        ld a,(ext_fr)           ; below its edge: the bottom, darker with depth
        cp c
        jr nc,.nf
        ld a,(ext_fd)
        rlca
        rlca
        rlca
        and 7
        ld hl,ext_sand
        add a,l
        ld l,a
        jr nc,$+3
        inc h
        ld a,(hl)
        jr .set
.nf:    ld a,(ext_ys)
        cp 0xFF
        jr z,.water
        cp c
        jr c,.water
        jr z,.water
        ; sky: colour of the top band of the time-of-day palette
        push bc
        ld a,(tod_idx)
        call pal_row
        ld de,4
        add hl,de
        ld a,(hl)
        pop bc
        jr .set
.water: ; depth of this band = depth + y - boat row
        push bc
        ld hl,ext_by
        ld a,(sub_depth+1)
        add a,c
        jr c,.dp
        sub (hl)
        jr nc,.d0
        xor a
        jr .d0
.dp:    sub (hl)
.d0:    rrca
        rrca
        rrca
        rrca
        and 15                  ; level 0..15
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

; ---- screw noise of the nearest ship (engine_sound calls it every loop)
PROP_RNG    equ 1500            ; m
prop_scan:
        push ix
        ld de,PROP_RNG
        ld hl,0
        ld a,(sub_depth+1)
        cp 6
        jr c,.none
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        cp T_ALLYSUB            ; submarines creep on their motors
        jr z,.n
        cp T_ESUB               ; a schooner has no screws
        jr nc,.n
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld a,(ix+SH_SPD+1)
        or a
        jr z,.n                 ; stopped
        ld c,(ix+SH_DIST)
        ld b,(ix+SH_DIST+1)
        ld a,c
        sub e
        ld a,b
        sbc a,d
        jr nc,.n
        ld e,c
        ld d,b
        push ix
        pop hl
.n:     ld bc,SH_SIZE
        add ix,bc
        pop bc
        djnz .l
        ld a,h
        or l
        jr nz,.y
.none:  ld hl,0                 ; silence
        ld (prop_vl),hl
        pop ix
        ret
.y:     push hl
        pop ix
        ld a,(ix+SH_TYPE)       ; merchants: a deep slow thud, warships: a fast swish
        ld hl,PROP_FM
        ld c,200
        cp T_FREIGHTER
        jr z,.k
        cp T_TANKER
        jr z,.k
        cp T_HOSP
        jr z,.k
        ld hl,PROP_FE
        ld c,150
.k:     ld (prop_frq),hl
        ld b,(ix+SH_SPD+1)      ; frames a beat = C / knots (50 / (kn/4) or 50 / (kn/3))
        ld a,c
        ld c,0
.dv:    inc c
        sub b
        jr nc,.dv
        ld a,c
        cp 4
        jr nc,.ok
        ld a,4
.ok:    ld (prop_per),a
        ex de,hl                ; volume 56 right above us .. 10 at 1500 m
        add hl,hl
        add hl,hl
        add hl,hl               ; H = distance / 32
        ld a,56
        sub h
        ld e,a
        ld d,a
        push de
        call pan_of_ship        ; like the ASDIC pings
        pop de
        ld a,b
        cp PAN_L
        jr nz,.nl
        srl d
        srl d
.nl:    cp PAN_R
        jr nz,.nr
        srl e
        srl e
.nr:    ld (prop_vl),de
        pop ix
        ret
PROP_FM     equ 300             ; noise clock: deep
PROP_FE     equ 110

; hull profile: dy, x0, x1 (signed bytes, centre 160), colour; dy + 20 and the colour
; share a byte, 0xFF ends a table
        MACRO HROW dy, x0, x1, c
            db (c)*32+(dy)+20, x0, x1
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
        HROW -12, 30, 35, 1         ; 12-pounder: sights, breech + barrel
        HROW -11, 29, 46, 1
        HROW -10, 29, 37, 1
        HROW -9, 31, 35, 1          ; pedestal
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
        db 0xFF
        INCLUDE "gen/extdmg.inc"
        ASSERT 4*(36+XD_MAX+5)+1 <= DAT_BUFSZ-32    ; the rest is for ex_rise, which stops when it is full

; ---- a torpedo left while the director was set (mex.asm mx_draw; C = byte
; bearing of its gate): keep the estimate and the truth, i.e. the nearest
; enemy within 20 degrees, for the torpedo analysis
td_rec3:
        ld b,MAX_SHIPS
        ld ix,ships
        ld iy,0
        ld e,15
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        cp T_ALLYSUB
        jr c,.t
        cp T_HOSP
        jr c,.n
.t:     ld a,(ix+SH_SEEN)
        dec a
        jr nz,.n
        ld a,(ix+SH_BRG+1)
        sub c
        jp p,.p
        neg
.p:     cp e
        jr nc,.n
        ld e,a
        push ix
        pop iy
.n:     push de
        ld de,SH_SIZE
        add ix,de
        pop de
        djnz .l
        ld a,iyh
        or iyl
        ret z
        ld hl,td_r
        ld (hl),1
        inc hl
        ld a,(td_an)
        ld (hl),a
        inc hl
        ld a,(td_rg)
        ld (hl),a
        inc hl
        ld a,(td_sp)
        ld (hl),a
        inc hl
        ld a,(iy+SH_BRG+1)      ; angle: 128 - (course - bearing)
        sub (iy+SH_HEAD)
        add a,128
        ld (hl),a
        inc hl
        push hl
        ld l,(iy+SH_DIST)
        ld h,(iy+SH_DIST+1)
        ld de,50
        add hl,de
        ld de,100
        call div16
        ld a,l
        pop hl
        ld (hl),a
        inc hl
        ld a,(iy+SH_SPD)
        rla
        ld a,(iy+SH_SPD+1)
        adc a,0
        ld (hl),a
        ret

; ---- IX = ship -> HL = her bearing at this moment (convrep.asm sb_brg)
sb_get3:
        push iy
        push ix
        pop hl
        ld de,-ships
        add hl,de
        ld iy,sb_t
        ld de,-SH_SIZE
        ld bc,5
.l:     add hl,de
        jr nc,.f
        add iy,bc
        jr .l
.f:     ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld a,(clk_sec)
        cp (iy+0)
        jr z,.s
        ld (iy+0),a             ; a new game second: how far it has turned
        ld e,(iy+1)
        ld d,(iy+2)
        ld (iy+1),l
        ld (iy+2),h
        push hl
        call sb_dif
        ld (iy+3),l
        ld (iy+4),h
        pop hl
.s:     ex de,hl
        ld l,(iy+3)
        ld h,(iy+4)
        pop iy
        jp sb_fr
sb_t:   ds 5*MAX_SHIPS,0xFF     ; second, bearing, change

; ---- a ship over us in the outside view (train.asm ext_ships): IX = ship ->
; her side profile in dat_buf (ex_build fills it with our hull afterwards)
ex_shp: ld de,dat_buf
        ld a,(ix+SH_TYPE)
        cp T_SCHOON
        jr nz,.n
        ld a,(ty_tab+(T_SCHOON-1)*8+TY_SIZE)
        cp SC_SIZE              ; fishing boat, lifeboat: as the others
        ld a,T_SCHOON
        jr nz,.s
        ld hl,ext_sch
        ld bc,EXT_SHN
        ldir
        ret
; every other type: her own drawing, the one of the bridge view and of the
; manual (Balázs 2026-12-26: "a játékban előforduló rajza legyen látható az
; oldalnézetben. Legyen az szkuner, teherhajó, romboló vagy bármi").  The
; 128 x 32 picture (spr_table, code3 = page 2 here), the
; hull under the water added; x and widths in the list are half pixels
.n:     cp T_ESUB
        jr nz,.s
        ld a,(ix+SH_LOST)       ; an Italian submarine under water: nothing up there
        or a
        ld a,0x80
        ld (de),a
        ret nz
        ld a,T_ESUB
.s:     dec a
        add a,a
        ld c,a
        ld b,0
        ld hl,ex_wt             ; (train.asm)
        add hl,bc
        ld a,(hl)
        ld (.wb),a
        inc hl
        ld a,(hl)
        ld (.dr+1),a
        ld hl,spr_table
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push hl                 ; the row table: rows are shared (gen.py _pack_rows), so
                                ; they must not be read one after the other (BUILD 320)
        ld a,(.wb)
        ld l,a
        ld h,b
        add hl,hl
        push hl                 ; 2 * length: one step of the picture, 8.8 half pixels
        add hl,hl
        ld (.rs+1),hl           ; a row of the picture: twice that in rows
        srl a                   ; height = length / 4
        ld b,a
        ld e,(ix+SH_SINK)       ; sinking: she goes down as in the bridge view
        ld d,0
        push bc
        call mul16x8
        pop bc
        ld a,h
        ld (.yb+1),a            ; the water line
        sub b
        ld h,a
        ld l,0
        ld (.y0+1),hl
        ld a,(sub_head+1)       ; our bow is to the right: is hers too?
        ld c,a
        ld a,(ix+SH_HEAD)
        sub c
        call cos_a
        pop de                  ; (the picture's bow is to the left)
        ld h,b                  ; column 0 of the picture is +length/2
        rla
        jr c,.lf
        xor a                   ; bow to the right: count down
        sub e
        ld e,a
        sbc a,a
        sub d
        ld d,a
        jr .ta
.lf:    xor a
        sub h
        ld h,a
.ta:    ld l,0                  ; column 0..128 -> half pixels from her middle, in the
        ld bc,scl_tab           ; scale table of the bridge view (it is made anew there)
        ld a,129
.tl:    ex af,af'
        ld a,h
        ld (bc),a
        inc c
        add hl,de
        ex af,af'
        dec a
        jr nz,.tl
        dec a
        ld (scl_key),a          ; 0xFFFF is no length
        ld (scl_key+1),a
        pop hl
        ld de,dat_buf
        ld b,32
.r:     push bc
        push hl
.y0:    ld hl,0                 ; 8.8 row
        ld a,h
        ld (.yr+1),a
.rs:    ld bc,0
        add hl,bc
        ld (.y0+1),hl
        neg
        add a,h
        jr nz,.y1               ; a small boat's rows are less than a line high
        inc a
.y1:    ld (.yn+1),a
        pop hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push hl
        ld h,b
        ld l,c
        ld a,(hl)               ; spans
        inc hl
        or a
        jr z,.nr
.sp:    push af
.yr:    ld a,0
        ld (de),a
        inc de
        inc hl
        inc hl
        ld a,(hl)               ; colour
        dec a
        rrca
        rrca
.yn:    or 0
        ld (de),a
        inc de
        dec hl
        ld a,(hl)               ; x1
        dec hl
        add a,low scl_tab
        ld c,a
        ld b,high scl_tab
        ld a,(bc)
        push af
        ld a,(hl)               ; x0
        add a,low scl_tab
        ld c,a
        ld a,(bc)
        ld b,a
        pop af
        ld c,a
        sub b
        jp p,.o
        ld b,c                  ; turned round
        neg
.o:     jr nz,.w1
        inc a
.w1:    ld c,a
        ld a,b
        ld (de),a
        inc de
        ld a,c
        ld (de),a
        inc de
        inc hl
        inc hl
        inc hl
        pop af
        dec a
        jr nz,.sp
.nr:    pop hl
        pop bc
        djnz .r
        dec de                  ; the hull under the water: as long as the last row
        ld a,(de)
        ld c,a
        dec de
        ld a,(de)
        ld b,a
        inc de
        inc de
        ld h,3                  ; three steps, narrower downwards
.b:
.yb:    ld a,0
        ld (de),a
        inc de
.dr:    ld l,0                  ; rows of one step
        add a,l
        ld (.yb+1),a
        ld a,l
        ld (de),a
        inc de
        ld a,b
        ld (de),a
        inc de
        add a,3
        ld b,a
        ld a,c
        ld (de),a
        inc de
        sub 6
        ld c,a
        dec h
        jr nz,.b
        ld a,0x80
        ld (de),a
        ret
.wb:    db 0                    ; length in half pixels
; the schooner, 35 m = 105 px (Balázs 2026-12-26: "azt oldalnézeti képen egy
; másmilyen rajzzal kellene mutatni"): two masts with gaff sails and a jib
; (rows + 64: colour 2; x, width: half pixels), a round hull of 3 m draught, no screw
ext_sch:
        db -5, 5, -25, 48       ; hull above the water
        db -8, 3, 15, 10        ; bow, higher
        db -7, 2, -26, 8       ; stern rail
        db -9, 2, 24, 10        ; bowsprit
        db 0, 5, -24, 46        ; hull under the water
        db 5, 4, -21, 37        ; the long keel
        db 0, 9, -26, 2         ; rudder
        db -9, 4, -17, 7       ; deck house
        db -60, 55, -7, 1      ; mainmast
        db -54, 49, 9, 1       ; foremast
        db -52, 64+9, -15, 8   ; mainsail, wider downwards
        db -43, 64+9, -18, 11
        db -34, 64+10, -21, 14
        db -24, 64+9, -24, 17
        db -48, 64+9, 2, 7     ; foresail
        db -39, 64+10, 0, 9
        db -29, 64+14, -3, 12
        db -46, 64+8, 10, 2     ; jib
        db -38, 64+8, 10, 6
        db -30, 64+8, 10, 10
        db -22, 64+8, 10, 14
        db 0x80
EXT_SHN equ $-ext_sch

; ---- the bars of the hydrophone (view2.asm hy_upd): a count, then one entry per bar in dat_buf
hy_list:
        ld iy,dat_buf
        ld (iy+0),0
        ld ix,ships
        ld b,MAX_SHIPS
.cl:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.cn
        call es_hid             ; a quiet submerged submarine
        jr nz,.cn
        ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        ld hl,9000
        or a
        sbc hl,de
        jr c,.cn
        ; height = (9000-d)/128
        add hl,hl
        ld a,h
        srl a
        cp 60
        jr c,.hk
        ld a,60
.hk:    ld c,a
        call rnd
        and 3
        add a,c
        ld c,a
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        ld a,c
        jr nz,.nh
        add a,12
.nh:    or a
        jr z,.cn
        ld c,a
        ld a,104
        sub c
        ld (iy+1),a
        ld a,(ix+SH_BRG+1)
        ld hl,sub_head+1
        sub (hl)
        ld (iy+2),a
        ld a,TY_FLAGS
        call ty_get
        ASSERT TF_ESCORT == 1 && TF_ALLY == 2
        ld c,3
        rra
        jr c,.cc
        dec c
        rra
        jr c,.cc
        dec c
.cc:    ld (iy+3),c
        ld de,3
        add iy,de
        ld hl,dat_buf
        inc (hl)
.cn:    pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .cl
        ret
