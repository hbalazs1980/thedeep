; ---------------------------------------------------------------------
; View turning (code3; sim.asm handle_input calls view_turn through yc_hl
; every game loop).  Everything is counted in frames (rud_df = frames
; since the last loop, comes in A), so it does not depend on how fast the pictures come.
; Balázs 2026-12-27: "az 1 fokos fordulás néha nagyon sok, átugorja a
; célpontot": until BUILD 315 a tap of the arrows was 1 degree and a tap of
; Z / X 0.9 .. 2.6 degrees (160 units a loop).
; ---------------------------------------------------------------------

VT_WAIT equ 9                           ; frames of a tap: a single pixel
; periscope, binoculars, gun sights, radar aerial: Z / X.  A tap = one pixel,
; held: after VT_WAIT frames it turns, faster and faster, up to 18 degrees a
; second in 1.2 s (X4: half of that); the radar aerial 768 a loop as before.
; Balázs 2026-12-29: "A loveg es a geppuska forgatasi sebessege legyen gyorsabb":
; the deck gun 34 .. 88 units a frame (9 .. 24 degrees a second; was 6 .. 33),
; the Lewis gun 65 .. 127 (18 .. 35, no waiting; was 64), both rising in 1.26 s.
view_turn:
        ld c,a
        ld b,-1
.z:     KEYDN K_Z
        jr nz,.t
        ld b,1
.x:     KEYDN K_X
        jr nz,.t
        ld (vt_hold),a                  ; A = 0
        ret
.t:     ld a,(ext_view)
        and 2
        ld de,768
        jr nz,.go
        ld hl,vt_hold
        ld a,(hl)
        or a
        jr nz,.h
        inc (hl)
        ld e,42
        ld d,a
        ld a,(zoom)
        or a
        jr z,.go
        ld e,11
        jr .go
.h:     ld a,c
        or a
        ret z
        add a,(hl)
        cp 63
        jr c,.h1
        ld a,63
.h1:    ld (hl),a
        ld hl,(gs_on)           ; (L; H is not used)
        bit 1,l                 ; the Lewis gun: 64 + frames
        set 6,a
        jr nz,.m
        sub 64+VT_WAIT
        ret c
        add a,34                ; the deck gun: 25 + frames
        dec l
        jr z,.m
        sub 34-12
        ld hl,zoom
        bit 0,(hl)
        jr z,.m
        rra                     ; (carry is 0)
.m:     ld e,a
        ld d,0
        ld h,d
        ld l,d
.a:     add hl,de
        dec c
        jr nz,.a
        ex de,hl
.go:    ld hl,(peri_rel)
        bit 7,b
        jr nz,.n
        add hl,de
        jr .s
.n:     sbc hl,de               ; (carry is 0 on every way here)
.s:     ld (peri_rel),hl
        ret
vt_hold:    db 0                        ; frames Z / X is held
