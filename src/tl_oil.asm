; lesson 17: the oil trail of a damaged boat
        INCLUDE "lescom.asm"
L_OV    equ 7
l_no:   ld a,16
        ret
l_steps: db 0,5
l_sw:   db 1,1, 8,0,0,0
l_init: ld hl,0xFFFF
        ld (conv_wait),hl
        ld a,44                 ; the engine room
        ld (sec_cond+3),a
        ld hl,dmg_recalc
        jp xc_hl
l_sec:  ld a,(tut_step)
        dec a
        ret nz
        ld a,(ext_view)         ; four seconds of the outside view
        dec a
        ret nz
        ld a,(sub_depth+1)
        cp 15
        ret c
        ld hl,L_C
        inc (hl)
        ret
l_cond: dw c_flag, c_ext, c_rp, c_dry, c_info
l_in:   db 0xFF
c_ext:  ld a,(L_C)
        ld c,8
        jp c_ge
c_rp:   ld a,(oil_on)           ; (repaired already)
        or a
        jp z,yes
        ld a,(rp_on)
        or a
        ret
c_dry:  ld a,(oil_on)
        or a
        jp z,yes
        ld a,(rp_on)            ; 6 again stopped the work: back to the step
        or a                    ; that asks for it
        jp nz,no
        ld hl,tut_step
        dec (hl)
        ld (tut_t),a
        jp no
        INCLUDE "gen/tl_oil.inc"
