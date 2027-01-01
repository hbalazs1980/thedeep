; lesson 11: shaking off a hunting destroyer
        INCLUDE "lescom.asm"
L_OV    equ 1
l_no:   ld a,10
        ret
l_steps: db 0,7
l_sw:   db 1,1, 0,0,0,0
l_init: ld hl,256               ; no merchant, one escort (MR_NM, MR_NE)
        ld (mis_rec+MR_NM),hl
        ld hl,EX                ; 95 m of water
        ld (sub_x),hl
        ld hl,EY
        ld (sub_y),hl
        ld a,30
        call at_dep
        ld a,3                  ; half ahead
        ld (telegraph),a
        ret
EX      equ 40*256
EY      equ 200*256
l_sec:  ld hl,tut_step          ; sunk before we found it: another one
        ld a,(ships+SH_TYPE)
        or (hl)
        jr nz,.m
        ld a,(L_MV)
        or a
        jr z,.m
        xor a
        ld (L_MV),a
        ld hl,1
        ld (conv_wait),hl
.m:     ld bc,900               ; the destroyer 2.5 km ahead, coming
        ld de,-2300
        ld a,160
        call mv
        jr nz,.on
        ld a,T_DESTROYER
        ld (ships+SH_TYPE),a
        ld a,4
        ld (ships+SH_HP),a
        ld a,ST_HUNT
        ld (ships+SH_STATE),a
        ld hl,(sub_x)           ; what it looks for is behind us
        ld de,-500
        add hl,de
        ld (ships+SH_TX),hl
        ld hl,(sub_y)
        ld de,700
        add hl,de
        ld (ships+SH_TY),hl
        ld a,(sub_x+1)          ; its station, when it has given up: 9 km away
        add a,35
        ld (conv_obj+4),a
        ld hl,0
        ld (conv_spd),hl
.on:    ld hl,sec_cond          ; the charges cannot sink a learner: no part
        ld b,6                  ; of the boat gets below 70 %
.f:     ld a,(hl)
        cp 70
        jr nc,.k
        ld (hl),70
.k:     inc hl
        djnz .f
        ld hl,dmg_recalc
        call xc_hl
        ld a,(tut_step)         ; until we lie on the bottom it does not tire
        cp 5
        ret nc
        xor a
        ld (ships+SH_LOST),a
        ret
l_cond: dw c_lis, c_slow, c_80, c_turn, c_oil, c_bot, c_free
l_in:   db 3 : dw i_turn
        db 0xFF
c_lis:  ld a,(ships+SH_TYPE)
        or a
        ret z
        jp c_lk1
c_slow: ld a,(telegraph)
        cp 3
        ccf
        ld a,(engine)
        jr nc,.s
        jp no
.s:     or a
        jp nz,no
        jp yes
c_80:   ld a,(sub_depth+1)
        ld c,80
        jp c_ge
i_turn: ld a,(sub_head+1)
        ld (L_H),a
        ret
c_turn: ld a,(sub_head+1)
        ld hl,L_H
        sub (hl)
        jr nc,.p
        neg
.p:     cp 128
        jr c,.q
        neg
.q:     ld c,32
        jp c_ge
c_oil:  ld a,(oil_t)            ; released, and the oil is on the surface
        or a
        jp nz,no
        ld a,(oil_used)
        or a
        ret
c_bot:  ld a,(bt_on)
        dec a
        jp nz,no
        jp yes
c_free: ld a,(tut_t)            ; (task and hint are read first)
        cp 0xF0
        jp z,.r
        jp c,.r
        jp no
.r:     ld a,(ships+SH_STATE)   ; it does not hunt any more
        dec a
        ret
        INCLUDE "gen/tl_esc.inc"
