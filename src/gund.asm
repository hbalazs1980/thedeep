; deck gun / Lewis drawing (moved from gun.asm to code2 2026-12-16; gun_tick
; stays in code3, the Lewis timer gd_mt lives in page 0/1)
gun_draw:
        call sh_draw            ; the shell in flight / its splash (shell.asm)
        ld a,(title_mode)
        or a
        ret nz
        ld a,(cur_shape)
        cp VS_RECT
        ret nz
        ld a,(zoom)
        or a
        ret nz
        ld hl,(gd_mt)
        ld a,h
        or l
        jr z,.f0
        ld a,1
.f0:    ld c,a                  ; C = Lewis shown
        ld hl,gd_fl             ; muzzle flash frames (fire_gun): bit 1
        ld a,(hl)
        or a
        jr z,.f1
        dec (hl)
        set 1,c
.f1:
        ld hl,(hl_ymin)
        push hl
        ld hl,(peri_rel)        ; gun x = 160 - peri_rel / 32
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ld b,5
.s:     sra h
        rr l
        djnz .s
        ld de,160
        add hl,de
        ld (gd_gx),hl
        ex de,hl                ; DE = gun x
        ld a,(peri_rel+1)       ; barrel lean = (160 - gun x) / 8, -6..6
        add a,6
        cp 13
        jr c,.k0
        rlca
        sbc a,a
        cpl
        and 12
.k0:    sub 6
        ld (gd_sk),a
        ld ix,gd_old            ; per view buffer: old x, old Lewis flag
        ld a,(back_buf)
        or a
        jr z,.b0
        ld ix,gd_old+3
.b0:    ld l,(ix+0)
        ld h,(ix+1)
        ld a,(ix+2)
        ld (ix+0),e
        ld (ix+1),d
        ld (ix+2),c
        push bc
        cp c
        jr nz,.er
        push hl
        or a
        sbc hl,de
        pop hl
        jr z,.ne
.er:    ld de,-10               ; wipe the old box
        add hl,de
        ex de,hl
        ld hl,20
        or a
        jr z,.e1
        ld hl,GN_LX+30
.e1:    add hl,de
        ld bc,GN_Y*256+20
        xor a
        call fill_box
.ne:    ld hl,gd_gun
        call .shape
        pop bc
        bit 1,c                 ; muzzle flash above the muzzle (in the wiped box)
        jr z,.nfl
        push bc
        ld a,(gd_sk)            ; over the leaning muzzle
        sub 4
        call .sx
        ex de,hl
        ld hl,10
        add hl,de
        ld bc,GN_Y*256+4
        ld a,3
        call fill_box
        pop bc
.nfl:   res 1,c
        dec c
        jr nz,.out
        ld hl,(gd_gx)
        ld de,GN_LX
        add hl,de
        ld (gd_gx),hl
        ld hl,gd_lew
        call .shape
.out:   pop hl
        ld (hl_ymin),hl
        ret
.shape: ld a,(hl)               ; db y, x0, x1 (from the gun x), 0 = end
        or a
        ret z
        ld b,a
        sub 108                 ; rows above 108 (the barrel) lean towards
        ld e,0                  ; the centre: (108 - y) * gd_sk / 4
        jr nc,.n0
        push bc
        neg
        ld b,a
        ld a,(gd_sk)
        ld c,a
        xor a
.ml:    add a,c
        djnz .ml
        sra a
        sra a
        ld e,a
        pop bc
.n0:    inc hl
        ld a,(hl)
        add a,e
        ld d,a
        inc hl
        ld a,(hl)
        add a,e
        ld c,a
        ld a,d
        inc hl
        push hl
        push bc
        call .sx
        pop bc
        push hl
        ld a,c
        call .sx
        pop de
        ld a,1
        call hline
        pop hl
        jr .shape
.sx:    ld l,a                  ; HL = gun x + signed A
        add a,a
        sbc a,a
        ld h,a
        ld de,(gd_gx)
        add hl,de
        ret

; Lewis gun on its pillar: muzzle up and forward, pan magazine on top
gd_lew: db 100,10,17, 101,8,15, 102,6,13, 103,-5,7, 104,-6,11
        db 105,-5,7, 106,-2,7, 107,-4,5, 108,-6,0
        db 109,0,2, 110,0,2, 111,0,2, 112,0,2, 113,0,2, 114,0,2
        db 115,0,2, 116,0,2, 117,-1,3, 118,-1,3, 119,-2,4, 0
gd_gx:  dw 0
gd_fl:  db 0
gd_sk:  db 0                    ; muzzle flash frames left
gd_old: ds 6

; ---- panel lamps, rudder box, time scale, chart scale, gun rounds (from panel.asm)
ps_ts:  ld b,11
        ld c,26
        call at_panel
        ld a,(time_scale)
        add a,a
        ld e,a
        ld d,0
        ld hl,ts_chars
        add hl,de
        ld a,(hl)
        push hl
        call pchar
        pop hl
        inc hl
        ld a,(hl)
        call pchar
        ; map scale under the chart
        ld b,12
        ld c,31
        call at_panel
        ld a,(map_scale)
        ld e,a
        ld d,0
        ld hl,ms_km
        add hl,de
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum
        ld de,s_km              ; " KM"
        call pstr
        ; deck gun rounds under the chart table (Balázs 2026-12-16)
        ; (panel row 13 = SEG_VA row NICK_PROW, beside the ECHO lamp)
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld b,(NICK_PROW&0x3FFF)/640
        ld c,29
        call at_panel
        ld de,d_gun
        call pstr
        ld a,(gun_ammo)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ret
