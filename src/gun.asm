; ---------------------------------------------------------------------
; deck gun and Lewis gun seen from the bridge (code3, called first thing
; from aim_draw).  The 12-pdr stood on the casing forward of the bridge,
; always there: it shows above the bridge front when the view looks ahead
; (it turns out of the picture with Z/X).  The Lewis gun was only shipped
; on its bridge mounting for action: it shows (front right of the bridge)
; while a J burst is heard and for about 15 seconds after.  Only the bare
; bridge (no binoculars, no X4); the drawing does not widen the cleared
; row band (hl_ymin/hl_ymax kept), its own old box is wiped on a change.
; ---------------------------------------------------------------------
GN_Y    equ 100                 ; top row of the drawings (to 119)
GN_LX   equ 112                 ; Lewis: ~20 degrees right of the bow

; every game loop (from radar.asm rad_keys, any view): the Lewis timer,
; and the outside view's Lewis rows on or off (code2 ext_lew via page 3)
gun_tick:
        push af
        ld a,(sub_depth+1)      ; dived: the gun went below with the crew
        cp 6
        jr c,.sf
        ld hl,0
        ld (gd_mt),hl
.sf:
        ; a burst on the voice of FX_MG -> Lewis on for 750 frames
        ld hl,(voices+2*V_SIZE+V_PTR)
        ld de,sc_mg
        or a
        sbc hl,de
        jr c,.tn
        ld de,sc_plane-1-sc_mg
        sbc hl,de
        jr nc,.tn
        ld hl,750
        ld (gd_mt),hl
.tn:    ld a,(frame_cnt)
        ld hl,gd_lf
        ld c,(hl)
        ld (hl),a
        sub c
        ld e,a
        ld d,0
        ld hl,(gd_mt)
        or a
        sbc hl,de
        jr nc,.tt
        ld hl,0
.tt:     ld (gd_mt),hl
        ld a,h
        or l
        ld a,0x80
        jr z,.w
        ld a,-20
.w:     ld b,a
        di
        ld a,(seg_x)
        out (0xB3),a
        ld a,b
        ld (ext_lew+0x4000),a
        ld hl,pa_st             ; the plane (air.asm) for code2's charts
        ld de,air_st+0x4000     ; and radar
        ld bc,6
        ldir
        ld a,(cur_p3)
        out (0xB3),a
        ei
        pop af
        ret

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
gd_mt:  dw 0
gd_lf:  db 0
gd_gx:  dw 0
gd_old: ds 6
