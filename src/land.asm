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
        call add_damage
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
        ld ix,land_feat
        ld b,LAND_NF
.f:     push bc
        call .one
        pop bc
        ld de,9
        add ix,de
        djnz .f
        ret
.one:   ; delta from our boat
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
        ret c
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
        ; centre x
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
dl_brg:     dw 0
dl_w:       dw 0
dl_h:       db 0
dl_xc:      dw 0
dl_step:    dw 0
dl_hw:      dw 0

        INCLUDE "gen/land.inc"
