; lesson 16: the bow rises after a torpedo shot
        INCLUDE "lescom.asm"
        INCLUDE "lestgt.asm"
L_OV    equ 6
l_no:   ld a,15
        ret
l_steps: db 0,4
l_sw:   db 1,1, 0,0,32,0
l_init: ld a,12
        call at_dep
        ld a,8
        ld (mis_rec+MR_CSPD),a
        ret
l_sec:  jp mv_tgt
l_cond: dw c_two, c_back, c_hold, c_info
l_in:   db 0xFF
c_two:  ld a,(trim_t)           ; two torpedoes: 16 seconds of a light bow
        ld c,9
        jp c_ge
c_back: ld a,(trim_t)
        or a
        jp nz,no
        ld a,(sub_depth+1)
        ld c,11
        jp c_ge
c_hold: ld a,(sub_depth+1)      ; 10..14 m for ten seconds
        sub 10
        cp 5
        jr nc,.z
        ld a,(clk_sec)
        ld hl,L_H
        cp (hl)
        ld (hl),a
        jp z,no
        ld hl,L_C
        inc (hl)
        ld a,(hl)
        ld c,10
        jp c_ge
.z:     xor a
        ld (L_C),a
        ret
        INCLUDE "gen/tl_bow.inc"
