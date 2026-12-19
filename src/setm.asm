; =====================================================================
;  SETTINGS menu (DAT overlay setc over mis_tab, from the set_menu stub
;  in menu.asm; moved out of code3 2026-12-19)
; =====================================================================
; SETTINGS: aiming aid, chart contacts, sky graphics (on/off), back
sm_run:
        xor a
.again: ld hl,st_def
        ld de,y_mset
        call menu_run
        cp 6
        jr nc,.back             ; BACK or ESC
        push af
        add a,a
        ld e,a
        ld d,0
        ld hl,st_vars
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(de)
        xor 1
        ld (de),a
        pop af
        push af
        or a
        call z,music_title      ; ZENE (music_on): restart / stop the menu tune
        pop af
        jr .again
.back:  ld a,7
        jp main_menu.again
st_def:     db 7 : dw MS_MUS, MS_AIM, MS_MAP, MS_SKY, MS_SON, MS_GMUS, s_mback
st_vars:    dw music_on, aid_aim, aid_map, sky_on, son_on, mus_game

