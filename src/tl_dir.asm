; lesson 12: the own torpedo director, with the aiming aid off
        INCLUDE "lescom.asm"
        INCLUDE "lestgt.asm"
L_OV    equ 2
l_no:   ld a,11
        ret
l_steps: db 0,8
l_sw:   db 0,1, 0,0,0,0
l_init: ld a,8
        ld (mis_rec+MR_CSPD),a
        ld a,10
        jp at_dep
l_sec:  jp mv_tgt
l_cond: dw c_look, c_f2, c_f3, c_f4, c_f5, c_fire, sunk, c_info
l_in:   db 0xFF
c_f2:   ld c,2
        jr c_f
c_f3:   ld c,3
        jr c_f
c_f4:   ld c,4
        jr c_f
c_f5:   ld c,5
c_f:    ld a,(td_f)
        jp c_ge
c_fire: ld a,(tp_fired)
        or a
        ret
        INCLUDE "gen/tl_dir.inc"
