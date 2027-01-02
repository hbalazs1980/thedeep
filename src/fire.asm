; ---------------------------------------------------------------------
; Fire and smoke on a damaged or sinking ship (code3; land.asm calls
; ship_fire through yc_hl after each ship is drawn, view.asm calls
; fire_pal through yc_hl once per frame).
;  Flames: 3 flickering 1-pixel tongues per fire point, colour 3.  The view
;  has only 4 colours, so fire_pal turns colour 3 orange/red in the 4-line
;  bands the flames touched, but only in bands 12, 13, 15, 16 (rows 48..55,
;  60..67): clear of the reticle (rows 20..45, 70..109) and of the horizon
;  ticks (row 56).  Flames outside these bands stay white-hot.
;  Smoke: grey (colour 2) puffs that rise from the flames, widen and drift
;  downwind; gaps between the puffs move upwards with the frame counter.
; IX = ship; rs_left, rs_l, rs_h, rs_wl describe the drawn sprite.
; ---------------------------------------------------------------------
ship_fire:
        ld a,(ix+SH_FLASH)      ; the torpedo's water column still stands: no
        cp 26                   ; its first four pictures: the flash of the
        jp nc,boom              ; explosion at the hull
        cp 7                    ; flames yet (they would colour it); in its
        jr c,.a                 ; last picture the clouds already turn grey
        ret nz
        ld a,2
        ld (sf_any),a
        ret
.a:
        ld a,(ix+SH_TYPE)       ; a merchant hit again: the older fire too
        cp T_DESTROYER          ; (SH_DROPS = the older impact, set_ping)
        jr nc,sf_one
        ld a,(ix+SH_DROPS)
        or a
        jr z,sf_one
        ld c,(ix+SH_PING)
        push bc
        ld (ix+SH_PING),a
        call sf_one
        pop bc
        ld (ix+SH_PING),c
sf_one:
        ld c,(ix+SH_SINK)
        ld a,c                  ; flames go out once a third of the hull is
        cp 80                   ; under, at every zoom alike (Balázs: X4
        sbc a,a                 ; showed only smoke, the bridge still fire)
        ld (sf_on),a
        ld a,c
        or a
        ld b,3                  ; sinking: three fires
        jr nz,.go
        ld a,(ix+SH_GUN)
        or a
        ret z
        ld b,2                  ; damaged: two
        ; where the fires burn: merchants around the torpedo's impact point
        ; (SH_PING = fraction of the hull, imp_x), others at a fixed place
.go:    call imp_k
        jr nz,.esc
        call imp_f
        srl a
        ld c,a
        srl a
        add a,c                 ; 3/4 f, fires at + 12 .. 52 (sf_k)
        jr .sd
.esc:   ld a,ixl
        and 31
        add a,64
.sd:    ld (sf_seed),a
        ; flame height H/4 + 1
        ld a,(rs_h)
        srl a
        srl a
        inc a
        ld (sf_fh),a
        push af
        ld a,(rs_h)             ; tongue width 1 + H/12
        ld c,0
.dw:    inc c
        sub 12
        jr nc,.dw
        ld a,c
        ld (sf_tw),a
        pop af
        ; flame base: on deck, H/4 + 2 above the waterline
        ld c,a
        ld a,(rs_wl)
        dec a
        sub c
        jr nc,.w0
        xor a
.w0:    ld hl,rs_off            ; sinking: the deck goes down with the hull
        add a,(hl)
        ld (sf_wl),a
        ld a,(rs_wl)            ; rows from sf_wat down are under water:
        dec a                   ; flames are cut there, and once they are
        ld (sf_wat),a           ; all under, only smoke rises (Balázs)
        ld hl,sf_on
        and (hl)
        ld (sf_cut),a           ; flames cut here (0: none)
.pt:    push bc
        ; x = left + L * k / 256, k = sf_k[b] + seed (fixed for this ship)
        ld hl,sf_k
        ld e,b
        ld d,0
        add hl,de
        ld a,(sf_seed)
        add a,(hl)
        ld e,a
        ld a,(rs_l)
        call mul16x8
        ld l,h
        ld h,0
        ld de,(rs_left)
        add hl,de
        ld (sf_x),hl
        call sf_tong
        ; smoke from the top of the flames
        ld hl,sf_fh             ; (2 1/2 fh up: it must not cut them flat)
        ld a,(hl)
        srl a
        add a,(hl)
        add a,(hl)
        ld c,a
        ld a,(sf_wl)
        sub c
        jp c,.nx
        ld c,a                  ; flames under water: smoke from the water
        ld a,(sf_wat)
        dec a
        cp c
        jr c,.s0
        ld a,c
.s0:    ld (sf_y),a
        ld a,(hl)
        add a,a
        add a,a
        add a,6
        ld c,a                  ; height 4 fh + 6
        srl a
        srl a
        neg
        add a,c
        ld (sf_fade),a          ; from 3/4 of the height on: thin
        ld a,(frame_cnt)
        srl a
        ld (sf_ph),a
        ld b,0                  ; r = 0 ..
.sm:    ld a,(sf_y)
        sub b
        cp 20
        jr c,.nx                ; the rows of the bearing stay readable
        push bc
        ld (sf_row),a
        ; top quarter: every other row only (the plume thins out)
        ld a,(sf_fade)
        dec a
        cp b
        jr nc,.nf
        bit 0,b
        jr nz,.sk
.nf:    ; j = (r - phase) & 7: billows rising with the frame counter
        ld a,(sf_ph)
        ld e,a
        ld a,b
        sub e
        and 7
        ld hl,sf_bulge
        ld e,a
        ld d,0
        add hl,de
        ; half width = (1 + bulge) * tw + r/4, at most 20 (wider when zoomed)
        ld a,(hl)
        inc a
        ld e,a
        ld a,(sf_tw)
        ld d,a
        xor a
.bw:    add a,e
        dec d
        jr nz,.bw
        ld e,a
        ld a,b
        srl a
        srl a
        add a,e
        cp 20
        jr c,.w1
        ld a,20
.w1:    ld e,a
        ; centre = x + r/3 (drift) + (r & 1)
        ld a,b
        ld d,0
        ld c,-1
.d3:    inc c
        sub 3
        jr nc,.d3
        ld a,b
        and 1
        add a,c
        ld hl,(sf_x)
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        push hl
        call rnd
        and 1
        add a,e
        ld e,a                  ; ragged edges
        or a
        sbc hl,de               ; x0 = centre - w
        ex (sp),hl
        call rnd
        and 1
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        add hl,de               ; x1 = centre + w + 0..1
        pop de
        ld a,(sf_row)
        ld b,a
        ld a,2
        call hline
.sk:    pop bc
        inc b
        ld a,b
        cp c
        jr c,.sm
.nx:    pop bc
        dec b
        jp nz,.pt
        ret

; The flash of a torpedo hit (Balázs 2026-12-27: "legyen"), in front of the
; foot of the water column, A = SH_FLASH 29 .. 26: the same pointed tongues,
; but from the waterline at the impact, as high as the ship (at most 60 rows);
; the first picture half that size
boom:   cp 29
        ld a,(rs_h)
        jr nz,.b
        srl a
.b:     srl a
        inc a
        inc a
        inc a                   ; far away still a spark
        cp 20                   ; (a near ship: not a wall of fire)
        jr c,.c
        ld a,20
.c:     ld (sf_fh),a
        srl a
        srl a
        inc a
        ld (sf_tw),a
        ld a,(rs_wl)
        ld (sf_wl),a
        ld (sf_cut),a
        ld a,3
        ld (sf_mx),a
        call imp_x.fr
; five tongues, each tw = 1 + H/12 pixels wide (wider when zoomed), from
; HL - 2 tw; heights fh * (1,2,3,2,1) / 2 + flicker
sf_tong:
        ld a,(sf_tw)
        add a,a                 ; (no carry)
        ld e,a
        ld d,0
        sbc hl,de
        ld b,5
.tg:    push bc
        push hl
        ld de,-320              ; beside the picture: no band burns
        add hl,de
        jp c,.tn
        ld hl,sf_th
        ld e,b
        ld d,0
        add hl,de
        ld d,(hl)
        ld a,(sf_fh)
        ld e,a
        call rnd                ; ragged: the taller the more
        and e
        ld c,a
        xor a
.mu:    add a,e
        dec d
        jr nz,.mu
        srl a
        add a,c
        ld c,a
        ld a,(sf_wl)
        sub c
        jr nc,.y1
        add a,c
        ld c,a
        xor a
.y1:    ld b,a
        ld a,(sf_cut)           ; cut the tongue at the water
        sub b
        jr c,.tn
        cp c
        jr nc,.y2
        ld c,a
.y2:    ld a,c
        or a
        jr z,.tn
        ; bands of rows b .. b+c-1 burn
        push bc
.mk:    ld a,b
        rrca
        rrca
        and 63
        ld hl,sf_band           ; (the water cuts them above band 17)
        ld e,a                  ; (D = 0 from .mu)
        add hl,de
        ld (hl),1
        ld a,2
        ld (sf_any),a
        inc b
        dec c
        jr nz,.mk
        pop bc
        pop hl                  ; the tongue's middle
        push hl
        ld a,(sf_tw)            ; a pointed tongue: up to three boxes (one on a
        cp 3                    ; far ship, two on a near one at X1, for speed),
        jr c,.k
        ld a,3
.k:     ld d,a
        ld e,0
.lv:    push bc                 ; each wider and lower than the last (Balázs 2026-12-27: "Ez a
        push de                 ; tűz nagyon béna": it was one box)
        push hl
        ld d,0
        push hl
        or a
        sbc hl,de
        ex (sp),hl
        add hl,de
        inc hl
        pop de
        ld a,3
        call fill_box
        pop hl
        pop de
        pop bc
        ld a,c
        srl a
        push af
        add a,b
        ld b,a
        pop af
        sub c
        neg
        ld c,a
        ld a,(sf_tw)
        rrca
        and 15
        add a,e
        ld e,a
        dec d
        jr nz,.lv
.tn:    pop hl
        ld a,(sf_tw)
        ld e,a
        ld d,0
        add hl,de
        pop bc
        dec b
        jp nz,.tg
        ret

; once per frame (instead of hosp_pal): colour 3 flickers yellow/orange/red
; in the burning bands, back to normal where the fire has gone
fire_pal:
        call hosp_pal           ; NZ: the flash owns the palette (Z otherwise)
        ret nz
        ld a,(cld_bb)           ; a torpedo struck (torp_hit) but nothing was drawn,
        xor 3                   ; too far or out of sight: white clouds again
        ld hl,sf_any
        cp (hl)
        jr c,.k
        ld (hl),a
.k:     ld a,(hl)               ; nothing burns, nothing burnt last time
        or a
        ret z
        dec (hl)
        ld ix,sf_bt
        ld b,0
.b:     ld e,(ix+0)
        ld a,e
        or a
        jr z,.e
        ld d,0
        ld hl,sf_band
        add hl,de
        ld c,(hl)               ; burning this frame?
        ld (hl),0
        cp 14                   ; the band of the horizon ticks: only in a flash
        ld a,(sf_mx)
        jr nz,.o
        and c
        ld c,a
.o:     ld a,c                  ; the flame wins over a cloud in its band
        or (ix+13)              ; (Balazs 2026-12-17: "A láng győz")               ; sf_cur
        jr z,.nx                ; not now, not before
        ld (ix+13),c
        ex de,hl
        add hl,hl
        add hl,hl
        ld de,pal_buf+3
        add hl,de               ; colour 3 of the band
        ld a,(pv_c3)
        dec c
        jr nz,.set              ; gone out: normal colour
        ld c,a
        ld a,(hp_cur+3)         ; the hospital ship is white too: no flicker, she
        rla                     ; would be orange (only a little warmer)
        ld a,c
        jr c,.st
        ld a,b                  ; from the tips down: red, orange, yellow,
.mx:    cp 4                    ; pale (not in a flash: 3); every other picture the colour above
        adc a,0
        ld b,a
        ld a,(frame_cnt)        ; (the same for every band: no stripes)
        or 0xFE                 ; -2, -1
        inc a
        add a,b
        ex de,hl
        ld h,high sf_col
        add a,low sf_col
        ld l,a
        ld a,(hl)
        ex de,hl
.st:    and 0xDF                ; (a little less blue)
.set:   ld (hl),a
        ld a,1
        ld (pal_req),a
.nx:    inc ix
        jr .b
.e:     ld a,4
        ld (sf_mx),a
        dec a                   ; clouds and a water column: grey while something burns
        ld hl,sf_any
        sub (hl)
        ld (cld_bb),a
        ret
sf_mx   equ fire_pal.mx+1       ; 4, in a flash 3

; (moved from view.asm: page 0/1 is full) after the ships: make pal_buf follow hp_new (only if it changed)
hosp_pal:
        ld a,(flash_t)
        or a
        ret nz                  ; the flash owns the palette
        ld hl,hp_new
        ld de,hp_cur
        ld b,4
.cmp:   ld a,(de)
        cp (hl)
        jr nz,.chg
        inc hl
        inc de
        djnz .cmp
        ret
.chg:   ld hl,hp_new
        ld de,hp_cur
        ld bc,4
        ldir
        ld ix,pal_buf+2
        ld hl,hp_cur
        ld c,4
.byte:  ld e,(hl)
        ld b,8
.bit:   ld a,(pv_c2)
        rr e
        jr nc,.n
        ld a,ALARM_COL
.n:     ld (ix+0),a
        inc ix
        inc ix
        inc ix
        inc ix
        djnz .bit
        inc hl
        dec c
        jr nz,.byte
        ld a,1
        ld (pal_req),a
        ret


sf_k:       db 0,12,52,32
sf_th:      db 0,1,2,3,2,1
sf_bulge:   db 0,1,2,3,3,2,1,0
sf_bt:      db 5,6,7,8,9,10,11,12,13,14,15,16,0
sf_cur:     ds 12               ; = sf_bt+13: band now coloured
sf_col:     db 0x59,0x4B,0x4B,0x7B,0xDF ; orange-red, orange (twice), yellow, pale yellow
            ASSERT high sf_col == high (sf_col+4)
; only while a fire is drawn: they share the place of the variables of the
; dials' needles (panel.asm)
sf_seed     equ nd_ang
sf_fh       equ nd_ang+1
sf_tw       equ nd_ang+2
sf_wl       equ nd_ang+3
sf_wat      equ nd_ang+4
sf_on       equ nd_ang+5
sf_cut      equ nd_ang+6
sf_x        equ nd_ang+7        ; word
sf_y        equ nd_ang+9
sf_ph       equ nd_ang+10
sf_row      equ nd_ang+11
sf_fade     equ nd_ang+12
            ASSERT db_x0+2-nd_ang >= 13
sf_any:     db 2
sf_band:    ds 17

; ---------------------------------------------------------------------
; HL = x0 of the flash / water column on the ship at IX (land.asm
; ship_lights).  SH_PING = the impact on the hull, 1 = stern .. 255 = bow
; (torpedo: torp.asm hit_frac; shell on a merchant: from the aim bearing on
; the first frame), so the column and the fires stay where it struck and
; follow the hull.  First frame of a torpedo hit (SH_FLASH 30 -> 29): the
; ship burns (SH_GUN + 1).  Warships' own guns: flash_x.
; ---------------------------------------------------------------------
imp_x:
        ld a,(ix+SH_FLASH)
        cp 39                   ; shell hit on a merchant (weapons.asm fire_gun)
        jr nz,.tp
        ld (ix+SH_FLASH),8      ; the usual short flash from now on
        call flash_x            ; screen x of the shot
        ld de,(rs_left)
        or a
        sbc hl,de
        jr nc,.p
        ld hl,0
.p:     inc hl
        inc hl
        ld de,(rs_l)
        call div_frac           ; A = x * 256 / L (255 past the end)
        call imp_m
        ld (ix+SH_PING),a
        jr .fr
.tp:    cp 29
        jr nz,.fr
        inc (ix+SH_GUN)
.fr:    call imp_k
        jp nz,flash_x
        call imp_f
        ld hl,(rs_l)
        call mulfrac            ; HL = L * f / 256
        dec hl                  ; 5 px wide, its middle on the impact
        dec hl
        ld de,(rs_left)
        add hl,de
        ret
; Z if SH_PING is an impact: merchants, or a warship our torpedo struck
imp_k:  ld a,(ix+SH_TYPE)
        cp T_DESTROYER
        sbc a,a
        inc a
        ret z
        ld a,(ix+SH_DROPS)
        inc a
        ret
; A = the impact as a fraction of the hull from its left end in the picture,
; 128 (middle) if never hit
imp_f:  ld a,(ix+SH_PING)
        or a
        jr nz,imp_m
        ld a,128
; fraction from the stern <-> from the left end (0 -> 1)
imp_m:  ld c,a
        ld a,(rs_mir)
        or a
        ld a,c
        jr nz,.r                ; bow to the right
        cpl
.r:     or a
        ret nz
        inc a
        ret
