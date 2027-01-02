; the second half of twfa.asm, over key_load and alloc_segments
; this buffer's box -> carry: none; else B = first row, C = rows, DE = address,
; A = bytes.  What lies over the wakes must be drawn again (band_hi)
tw_nx:  ld hl,(tw_bp)
        ld b,(hl)
        inc hl
        ld a,(hl)
        inc hl
        cp b
        ret c
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,band_hi
        cp (hl)
        jr c,.k
        ld (hl),a
.k:     sub b
        inc a
        ld c,a
        ld l,b
        ld h,0
        add hl,hl
        push de
        ld de,view_rowaddr
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        pop de
        ld a,d
        sub e
        inc a
        ld d,0
        add hl,de
        ex de,hl
        or a
        ret
; the box round the wake (page 3 = SEG_VA)
tw_box: ld hl,(tw_y)            ; L, H = first, last row
        ld a,(tw_ye)
        ld h,a
        cp l
        jr nc,.b0
        ld h,l
        ld l,a
.b0:    ld a,h
        inc h
        ld (tw_tb),hl
        sub HORIZON-5
        srl a
        ld hl,tw_ln.w2+1
        add a,(hl)
        srl a
        srl a
        inc a
        ld c,a                  ; C = half its width at most (bytes)
        ld hl,(tw_xe)
        call .cb
        ld b,a
        ld hl,(tw_x)
        call .cb
        cp b
        jr nc,.b1
        ld e,a
        ld a,b
        ld b,e
.b1:    add a,c                 ; A = right, B = left end
        call .cl
        or 1
        ld h,a
        ld a,b
        sub c
        call .cl
        and 0xFE
        ld l,a
        ld (tw_tb+2),hl
        ld hl,tw_tb
        ld de,(tw_bp)
        jp tw_un
.cb:    ld de,90*32             ; x (13.3) -> byte + 90
        add hl,de
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        ret
.cl:    sub 90                  ; -> 0..79
        jr nc,.c1
        xor a
.c1:    cp 80
        ret c
        ld a,79
        ret
; new wakes are drawn, carry: none.  At night colour 2 (superstructures, a dark
; slate) is pale from the horizon down as long as there is one, or nothing could
; be seen of a torpedo (Balázs 2026-12-29: "jelenleg semmit sem latni a
; torpedobol").  Not in the rain: its streaks are colour 2 too
TW_NCOL equ 0xA7                ; r 4/7, g 5/7, b 3/3: foam in the moonlight
tw_np:  ld de,(flash_t)         ; (the flash owns the palette)
        inc e
        dec e
        ret nz
        ld a,(pv_c2)
        jr c,.s
        ld c,a
        ld a,(gs_on)            ; in a gun sight the gun would shine
        or a
        jr nz,.d
        ld a,(fog)
        cp 3
        ld a,(tod_idx)          ; (is_night)
        jr z,.d
        cp 41
        jr nc,.n
        cp 10
        jr c,.n
.d:     ld a,c
        jr .s
.n:     ld a,TW_NCOL
.s:     ld hl,pal_buf+14*4+2
        cp (hl)
        ret z
        ld de,4
        ld b,16                 ; down to the rim of the bridge screen
.l:     ld (hl),a
        add hl,de
        djnz .l
        ld (pal_req),a          ; (a colour: never 0)
        ret
