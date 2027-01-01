; lesson 13: dead reckoning, reconnaissance
        INCLUDE "lescom.asm"
L_OV    equ 3
l_no:   ld a,12
        ret
l_steps: db 0,7
l_sw:   db 1,1, 0,16,0,0
l_init: ld a,3                  ; three merchants
        ld (mis_rec+MR_NM),a
        ld hl,64*256            ; far from any coast
        ld (sub_x),hl
        ld hl,176*256
        ld (sub_y),hl
        ld hl,1900              ; 2.5 km out
        ld (dr_x),hl
        ld hl,-1600
        ld (dr_y),hl
        ld hl,0xFFFF
        ld (conv_wait),hl
        ret
l_sec:  ld a,(L_MV)             ; sailed 12 km away, or sunk: put ahead again
        or a
        jr z,.m
        ld a,(tut_step)
        cp 5
        jr nc,.m
        ld a,(ships+SH_TYPE)
        or a
        jr z,.nx
        ld a,(ships+SH_DIST+1)
        cp 12*1024/256
        jr c,.m
.nx:    xor a
        ld (L_MV),a
        ld hl,1
        ld (conv_wait),hl
.m:     ld bc,-2200             ; from the left, going our way
        ld de,-4600
        ld a,40
        call mv
        jr nz,.k
        ld a,4
        ld (ships+SH_DIST+1),a
.k:     ld a,(tut_step)
        cp 4
        ret nz
        ld ix,ships             ; a merchant within 6 km?
        ld b,3
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        cp 6000/256
        jr c,.y
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        ret
.y:     ld hl,L_H               ; seconds, minutes
        inc (hl)
        ld a,(hl)
        cp 60
        ret c
        ld (hl),0
        ld hl,L_C
        inc (hl)
        ret
l_cond: dw c_flag, c_fix, c_look, c_rep, c_5, c_down, c_info
l_in:   db 2 : dw i_conv
        db 0xFF
i_conv: ld hl,1
        ld (conv_wait),hl
        ret
c_fix:  ld a,(dr_n)
        ld c,3
        jp c_ge
c_rep:  ld a,(rep_on)
        or a
        ret
c_5:    ld a,(L_C)
        ld c,5
        jp c_ge
c_down: ld a,(sub_depth+1)
        ld c,15
        call c_ge
        ret z
        ld a,(dr_n)
        or a
        jp nz,no
        jp yes
        INCLUDE "gen/tl_rec.inc"
