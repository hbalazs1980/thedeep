; lesson 15: without the chart contacts, in fog
        INCLUDE "lescom.asm"
L_OV    equ 5
l_no:   ld a,14
        ret
l_steps: db 0,5
l_sw:   db 1,1, 0,0,0,0
l_init: ld a,1
        ld (fog),a
        ld hl,64*256
        ld (sub_x),hl
        ld hl,176*256
        ld (sub_y),hl
        ld a,1                  ; stopped: she comes to us
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
        jp xc_clock_tod         ; how far one sees in the fog
l_sec:  ld a,(L_MV)             ; gone by, unheard: put ahead again
        or a
        jr z,.m
        ld a,(tut_step)
        cp 3
        jr nc,.m
        ld a,(ships+SH_TYPE)
        or a
        jr z,.nx
        ld a,(ships+SH_DIST+1)
        cp 9*1024/256
        jr c,.m
.nx:    xor a
        ld (L_MV),a
        ld hl,1
        ld (conv_wait),hl
.m:     ld bc,3000
        ld de,-7200
        ld a,144
        call mv
        jr nz,.k
        ld a,8*1024/256
        ld (ships+SH_DIST+1),a
.k:     ld a,(tut_step)         ; she waits 8.3 km off until the third step
        ld hl,0
        cp 2
        jr c,.go
        ld h,8
.go:    ld (conv_spd),hl
        ld a,(tut_step)         ; the marks: on, off, on again at the end
        or a
        jr z,.on
        cp 4
        jr nc,.on
        xor a
        jr .st
.on:    ld a,1
.st:    ld hl,l_sw+1
        cp (hl)
        ret z
        ld (hl),a
        ld a,2                  ; the label row without the harbour, or with it
        ld (force_full),a
        ret
l_cond: dw c_flag, c_flag, c_hear, c_flag, c_info
l_in:   db 0xFF
c_hear: ld a,(ships+SH_SEEN)
        or a
        ret
        INCLUDE "gen/tl_map.inc"
