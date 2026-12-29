; lesson 14: a railway bridge on the coast of Sicily, by night
        INCLUDE "lescom.asm"
L_OV    equ 4
l_no:   ld a,13
        ret
l_steps: db 0,5
l_sw:   db 1,1, 0,0,0,0
l_init: ld hl,0xFFFF
        ld (conv_wait),hl
        ld hl,59*256            ; south of the first viaduct (cg_tab), going north
        ld (sub_x),hl
        ld hl,13*256+3900
        ld (sub_y),hl
        xor a
        ld (sub_head+1),a
        ld a,22
        ld (clk_hour),a
        ld a,4                  ; (the ammunition train comes at 22:16)
        ld (clk_min),a
        ld (prev_min),a
        ld a,2
        ld (telegraph),a
        jp xc_clock_tod
l_sec:  ret
l_cond: dw c_flag, c_see, c_shot, c_down, c_away
l_in:   db 0xFF
c_see:  ld a,(tg_ms)            ; "RAILWAY BRIDGE ON THE COAST"
        and 7
        ret
c_shot: ld a,(gun_ammo)
        cp 120
        sbc a,a
        ret
c_down: ld a,(tg_cnt)           ; the bridge, or the train on it
        or a
        ret
c_away: ld a,(sub_depth+1)
        cp 15
        jp nc,yes
        ld a,(tg_n)             ; farther than 7 km
        inc a
        jp z,yes
        ld a,(tg_d+1)
        ld c,5000/256+1
        jp c_ge
        INCLUDE "gen/tl_cst.inc"
