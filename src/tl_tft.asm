; lesson 18: torpedo faults
        INCLUDE "lescom.asm"
        INCLUDE "lestgt.asm"
L_OV    equ 8
l_no:   ld a,17
        ret
l_steps: db 0,6
l_sw:   db 1,1, 0,0,0,0
l_init: ld a,12
        call at_dep
        ret
l_sec:  jp mv_tgt
l_cond: dw c_f1, c_flag, c_f1, c_dud, sunk, c_info
l_in:   db 0xFF
; lesson 18: our first torpedo strays, the second is a dud (every one until she
; has been hit by a dud); + the bow does not rise
c_f1:   call fault
        ld a,(tp_fired)
        or a
        ret
c_dud:  call fault
        ld hl,th_rec+1          ; a dud struck her?
        ld de,TH_SZ
        ld b,TH_MAX
.l:     ld a,(hl)
        and 0xF0
        cp TO_DUD<<4
        jp z,yes
        add hl,de
        djnz .l
        jp no
fault:  ld ix,torps
        ld b,MAX_TORP
.l:     ld a,(ix+0)
        or a
        jr z,.n
        ld a,(tut_step)
        cp 1
        jr nc,.d
        set 1,(ix+11)
        jr .n
.d:     bit 1,(ix+11)           ; (the stray one goes on)
        jr nz,.n
        set 0,(ix+11)
.n:     ld de,TP_SIZE
        add ix,de
        djnz .l
        ret
        INCLUDE "gen/tl_tft.inc"
