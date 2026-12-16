; deck gun / Lewis drawing (moved from gun.asm to code2 2026-12-16; gun_tick
; stays in code3, the Lewis timer gd_mt lives in page 0/1)
gun_draw:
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
        inc hl
        ld a,(hl)
        inc hl
        ld c,(hl)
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

; 12-pdr from behind: muzzle (barrel pointing away), breech and cradle,
; trunnions, pedestal on the casing
gd_gun: db 103,-2,3, 104,-2,3, 105,-2,3, 106,-3,4, 107,-3,4
        db 108,-7,8, 109,-7,8, 110,-7,8, 111,-9,10
        db 112,-4,5, 113,-4,5, 114,-4,5, 115,-5,6, 116,-5,6
        db 117,-6,7, 118,-8,9, 119,-8,9, 0
; Lewis gun on its pillar: muzzle up and forward, pan magazine on top
gd_lew: db 100,10,17, 101,8,15, 102,6,13, 103,-5,7, 104,-6,11
        db 105,-5,7, 106,-2,7, 107,-4,5, 108,-6,0
        db 109,0,2, 110,0,2, 111,0,2, 112,0,2, 113,0,2, 114,0,2
        db 115,0,2, 116,0,2, 117,-1,3, 118,-1,3, 119,-2,4, 0
gd_gx:  dw 0
gd_old: ds 6
