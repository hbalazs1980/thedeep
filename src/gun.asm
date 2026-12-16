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

gd_lf:  db 0
