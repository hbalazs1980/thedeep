; the plane in the periscope / bridge picture (moved from code2 weapons.asm;
; pa_* is gun_tick's copy of code2's air_st .. air_dist)
dp3:
        ld a,(pa_st)
        or a
        ret z
        ld hl,(pa_dist)
        ld de,(cur_vis)
        or a
        sbc hl,de
        ret nc
        ; relative bearing (16 bit)
        ld a,(pa_brg)
        ld h,a
        ld l,0
        ld de,(view_brg)
        or a
        sbc hl,de
        ; x = 160 + rel/42 (x1) or rel/10 (x4)
        push hl
        call abs_hl
        ld de,42
        ld a,(zoom)
        or a
        jr z,.z
        ld de,10
.z:     call div16
        ld de,170
        push hl
        or a
        sbc hl,de
        pop hl
        pop de
        ret nc                  ; outside the picture
        bit 7,d
        jr z,.r
        call neg_hl
.r:     ld de,160
        add hl,de
        ld (pl_x),hl
        ; height above the horizon: grows as it comes closer
        ld hl,(pa_dist)
        ld de,250
        call div16
        ld a,l
        cp 40
        jr c,.y
        ld a,40
.y:     ld b,a
        ld a,(pa_alt)
        cp 60
        jr nc,.al
        ; falling: below the normal height
        ld c,a
        ld a,60
        sub c
        srl a
        add a,b
        ld b,a
.al:    ld a,HORIZON-4
        sub 40
        add a,b
        ld b,a
        ; a dark silhouette as wide as the plane looks from here (26.6 m
        ; span: 8664/d pixels at X1, x4 zoomed), at least 5 pixels
        push bc
        ld hl,(pa_dist)
        ld b,3
.d8:    srl h
        rr l
        djnz .d8
        inc hl
        ex de,hl                ; DE = d/8 + 1
        ld hl,541               ; half span = 4332/d (0 far off: a dot)
        ld a,(zoom)
        or a
        jr z,.zs
        ld hl,2166
.zs:    call div16
        ld a,h
        or a
        ld a,l
        jr z,.s3                ; up to 255: very close it fills the view
        ld a,255
.s3:    pop bc
        call .hw                ; wings
        inc b
        srl a
        call .hw                ; fuselage, engines, floats
        dec b
        dec b
        srl a                   ; tail fin
.hw:    push af                 ; row B, x = pl_x +- A, colour 1
        push bc
        ld e,a
        ld d,0
        ld hl,(pl_x)
        push hl
        or a
        sbc hl,de
        ex (sp),hl
        add hl,de
        inc hl
        pop de
        ld a,1
        call hline
        pop bc
        pop af
        ret
pl_x:   dw 0
pa_st:  db 0
pa_seen: db 0
pa_brg: db 0
pa_alt: db 0
pa_dist: dw 0
