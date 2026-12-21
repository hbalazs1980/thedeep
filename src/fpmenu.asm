; =====================================================================
;  FREE PATROL setup menu: DAT overlay over tx_block (entry fpm), called
;  through the stub fp_menu in src/logst.asm from mode_menu.  It uses no
;  code3 texts (they are overwritten by the overlay): its own strings
;  come from src/gen/fpm.inc (tools/splashpic.py).
;  SPACE/ENTER on a line steps its value, INDULÁS starts, VISSZA / ESC
;  go back to the game mode menu.  The choices stay in fp_cfg (code3).
;  Out: A = 0 start (mis_rec is filled), 0xFF back.
;  mis_rec+MR_CFG: bits 0-2 convoy size (0 growing, v: conv_num v-1,
;  ships.asm convoy_spawn), bits 3-5 weather (0 random, land.asm
;  wx_init), bit 6 hospital ship always / bit 7 never (mission.asm
;  hosp_init).  MR_FLAGS: friendly forces (allies.asm allies_init) and
;  F_ESUB/F_ESUB2 (subd.asm es_init).  Scouts / bombers per hour stay in
;  fp_cfg+5 / +6, read by air.asm ar_free in free patrol.
; =====================================================================
FP_W    equ 40

fp_entry:
        xor a
.again: ld (fp_sel),a
        ; lines 0..4: label + current value, in the current language
        ld de,fp_buf
        ld c,0
.ln:    push de
        ld hl,fp_lt
        call .lang              ; HL = label
        ex de,hl                ; DE = label, HL = buffer
        call .cp
        push hl
        ld hl,fp_vt             ; value table of the line
        ld a,c
        add a,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,c                  ; + 4 * value
        push hl
        ld hl,fp_cfg
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        pop hl
        add a,a
        add a,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(lang)
        add a,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ex de,hl                ; DE = value
        pop hl                  ; HL = buffer position
        call .cp
        pop de
        ld hl,FP_W
        add hl,de
        ex de,hl
        inc c
        ld a,c
        cp FP_ITEMS
        jr c,.ln
        ; START in the current language
        ld hl,fp_st
        ld a,(lang)
        add a,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (fp_def+1+2*FP_ITEMS),hl
        ld hl,fp_def
        ld de,s_mfree
        ld a,(fp_sel)
        call menu_run
        cp FP_ITEMS
        jr z,.go
        jr nc,.back             ; BACK or ESC
        ld c,a                  ; step the value
        ld hl,fp_n
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld b,(hl)
        ld hl,fp_cfg
        ld a,c
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        inc a
        cp b
        jr c,.st
        xor a
.st:    ld (hl),a
        ld a,c
        jp .again
.back:  ld a,0xFF
        ret

; INDULÁS: mis_rec = free_rec + the choices
.go:    ld hl,fp_rec
        ld de,mis_rec
        ld bc,16
        ldir
        ld ix,mis_rec
        ld hl,fp_cfg
        ; weather 0..5 -> bits 3-5
        ld a,(hl)
        add a,a
        add a,a
        add a,a
        ld c,a
        inc hl
        ; time of day: 05, 10, 18, 23, random
        ld a,(hl)
        cp 4
        jr c,.h
        call rnd
        and 3
.h:     push hl
        ld hl,fp_hours
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        pop hl
        ld (ix+MR_HOUR),a
        inc hl
        ; convoy size -> bits 0-2
        ld a,(hl)
        or c
        ld c,a
        inc hl
        ; hospital ship: 1 always (bit 6), 2 never (bit 7)
        ld a,(hl)
        rrca
        rrca
        and 0xC0
        or c
        ld (ix+MR_CFG),a
        inc hl
        ; friendly forces
        ld a,(hl)
        push hl
        ld hl,fp_flags
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld c,(hl)
        pop hl
        inc hl                  ; scouts and bombers: air.asm reads fp_cfg
        inc hl
        inc hl
        ld a,(hl)               ; Italian submarines: 0, 1, 2
        or a
        jr z,.fl
        cp 1
        ld a,F_ESUB
        jr z,.fl1
        ld a,F_ESUB|F_ESUB2
.fl1:   or c
        ld c,a
.fl:    ld (ix+MR_FLAGS),c
        xor a
        ret

; HL = table of 2 * FP_ITEMS pointers (label HU, EN per line), C = line:
; HL = the line's string in the current language
.lang:  ld a,c
        add a,a
        ld b,a
        ld a,(lang)
        add a,b
        add a,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret
; copy the string DE to HL; HL ends on its 0
.cp:    ld a,(de)
        ld (hl),a
        or a
        ret z
        inc de
        inc hl
        jr .cp

fp_hours:   db 5, 10, 18, 23
fp_flags:   db 0, 2, 4, 6, MF_FORCEK, MF_SUBS|MF_FORCEK
fp_def:     db FP_ITEMS+2
            dw fp_buf, fp_buf+FP_W, fp_buf+2*FP_W, fp_buf+3*FP_W, fp_buf+4*FP_W
            dw fp_buf+5*FP_W, fp_buf+6*FP_W, fp_buf+7*FP_W
            dw 0, s_mback
fp_sel:     db 0
        INCLUDE "gen/fpm.inc"
fp_buf:     ds FP_ITEMS*FP_W

fp_rec:   db MT_TONS,0,0, 0,0,0, 5,0, 35,219,32, 1,0xFF,0, 8,0   ; free patrol / random base record
