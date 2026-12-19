; =====================================================================
;  SETTINGS (two pages) and SAVED GAMES / CAREER menus: DAT overlay setc
;  over mis_tab, from the set_menu / game_menu stubs in menu.asm.
;  2026-12-19 (Balázs): difficulty, language, controls and key
;  redefinition moved here from the main menu; the settings split over
;  two pages (NEXT PAGE / PREVIOUS PAGE); career saves in 5 slots
;  (THEDEEP1.CAR .. THEDEEP5.CAR).
; =====================================================================
        jp sm_run               ; mis_tab+0: SETTINGS
        jp gm_run               ; mis_tab+3: SAVED GAMES / CAREER

; HL = the Hungarian menu def; the English one follows it -> HL = the one
; of the language
lsel:   ld a,(lang)
        or a
        ret z
        ld a,(hl)
        add a,a
        inc a
        ld e,a
        ld d,0
        add hl,de
        ret

; ---- SETTINGS -------------------------------------------------------
sm_run: xor a
.p1:    push af
        ld hl,st_p1
        call lsel
        pop af
        ld de,y_mset
        call menu_run
        cp 7
        jp nc,.back             ; ESC
        cp 6
        jp z,.back              ; BACK
        cp 5
        jr z,.p2a               ; NEXT PAGE
        ld hl,.p1               ; after the change: page 1, same line
        push hl
        or a
        jr z,.diff
        dec a
        jr z,.lang
        dec a
        jr z,.ctrl
        dec a
        jr z,.keys
        ld hl,music_on          ; ZENE: on/off, restart / stop the menu tune
        ld a,(hl)
        xor 1
        ld (hl),a
        call music_title
        ld a,4
        ret
.diff:  ld hl,difficulty
        call .cyc
        xor a
        ret
.lang:  call lang_toggle
        ld a,1
        ret
.ctrl:  ld hl,ctrl_mode
        call .cyc
        ld a,2
        ret
.keys:  pop hl
        call keys_menu
        call scr_close
        jp xj_title_screen
; (HL) = 0 -> 1 -> 2 -> 0
.cyc:   ld a,(hl)
        inc a
        cp 3
        jr c,.c
        xor a
.c:     ld (hl),a
        ret
.p2a:   xor a
.p2:    push af
        ld hl,st_p2
        call lsel
        pop af
        ld de,y_mset
        call menu_run
        cp 7
        jr nc,.back
        cp 6
        jr z,.back
        cp 5
        jr nz,.tg
        xor a                   ; PREVIOUS PAGE
        jp .p1
.tg:    push af                 ; on/off settings of page 2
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
        jr .p2
.back:  ld a,4                  ; main menu, on SETTINGS
        jp main_menu.again

st_p1:      db 7 : dw MS_DIFF, s_mlang, MS_CTRL, s_mkeys, MS_MUS, o_next_hu, s_mback
            db 7 : dw MS_DIFF, s_mlang, MS_CTRL, s_mkeys, MS_MUS, o_next_en, s_mback
st_p2:      db 7 : dw MS_AIM, MS_MAP, MS_SKY, MS_SON, MS_GMUS, o_prev_hu, s_mback
            db 7 : dw MS_AIM, MS_MAP, MS_SKY, MS_SON, MS_GMUS, o_prev_en, s_mback
st_vars:    dw aid_aim, aid_map, sky_on, son_on, mus_game

; ---- SAVED GAMES / CAREER --------------------------------------------
; LOAD GAME / SAVE GAME (Balázs 2026-12-19): the 5 slots of F1/F2.  Saved
; from this menu = the current career (THEDEEP.CAR + .LOG) with no mission:
; the head of a game save with day 0xFF.  Loading such a slot makes it the
; current career and stays in the main menu; a slot saved in a mission
; goes on with the mission.
gm_run: xor a
.again: push af
        ld hl,gm_def
        call lsel
        pop af
        ld de,y_mgame
        call menu_run
        or a
        jr z,.load
        dec a
        jr z,.save
        ld a,1                  ; BACK / ESC: main menu, on this item
        jp main_menu.again
.save:  ld hl,mis_no            ; the current career: THEDEEP.CAR (+ .LOG)
        ld de,car_name
        ld bc,CAR_LEN
        call file_read
        jr z,.s1
        ld de,o_cnone_hu        ; no career started or loaded
        ld a,(lang)
        or a
        jr z,.s0
        ld de,o_cnone_en
.s0:    ld a,2
        call post_msg
        ld a,1
        jr .again
.s1:    ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        call file_read
        call nz,log_clear0
        xor a
        call gm_slot
        jr z,.out
        ld a,GM_CAREER
        ld (game_mode),a
        ld a,(clk_day)
        push af
        ld a,0xFF               ; no mission: day 0xFF
        ld (clk_day),a
        ld hl,save_magic
        ld de,save_name
        ld bc,SLOT_HDR
        call file_write
        pop bc                  ; (flags kept)
        ld a,b
        ld (clk_day),a
        ld de,m_saved
        jr z,.msg
        ld de,m_saveerr
        jr .msg
.load:  ld a,3                  ; load, slots saved in the menu too
        call gm_slot
        jr z,.out
        ld hl,dat_buf
        ld de,save_name
        ld bc,SLOT_HDR
        call file_read
        ld de,m_loaderr
        jr nz,.msg
        ld a,(dat_buf+clk_day-save_magic)
        inc a
        jp nz,main_menu.ld2     ; saved in a mission: go on with it
        ld hl,save_magic        ; saved in the menu: the career only
        ld de,save_name
        ld bc,CF_LEN
        call file_read
        ld de,m_loaderr
        jr nz,.msg
        call car_files          ; game_mode is GM_CAREER (from the file)
        ld de,m_saveerr
        jr nz,.msg
        ld de,m_loaded
.msg:   ld (mm_msg),de          ; main_menu shows it
.out:   jp xj_title_screen      ; the slot page took over the screen

; A = 0 save / 3 load: the slot page -> Z on ESC, else SAVE_SLOT set; the
; page is closed
gm_slot:
        call slot_pick
        push af
        call scr_close
        pop af
        or a
        ret z
        ld (SAVE_SLOT),a
        ret

; no patrol log file: an empty log (log.asm log_clear is in the logc overlay)
log_clear0:
        ld hl,car_cap
        ld b,10
.s:     ld (hl),' '
        inc hl
        djnz .s
        ld (hl),0
        ld d,h
        ld e,l
        inc de
        ld bc,LOG_LEN-11
        ldir
        ret

CF_LEN      equ car_log+NMIS*4-save_magic

gm_def:     db 3 : dw s_mload, o_gsave_hu, s_mback
            db 3 : dw s_mload, o_gsave_en, s_mback

        INCLUDE "gen/ovs_set.inc"
