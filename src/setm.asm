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
        jp mode_menu2           ; mis_tab+6: NEW GAME (and CAREER)
        jp as_run               ; mis_tab+9: automatic save after a mission
        jp mm_run               ; mis_tab+12: main menu items

; ---- NEW GAME / CAREER (from menu.asm) ------------------------------
mode_menu2:
        xor a
.again: ld hl,md_def
        ld de,s_mmode
        call menu_run
        cp 4
        jp nc,main_menu         ; back or ESC (0xFF)
        cp 3
        jr z,career_menu
        or a
        jp z,train_menu
        dec a
        jr nz,.gm
        call fp_menu            ; free patrol: setup first (fills mis_rec)
        inc a
        ld a,1
        jr z,.again             ; back: the free patrol line stays selected
        xor a
.gm:    inc a
        ld (game_mode),a
        jp mission_start

md_def:     db 5 : dw s_mtut, s_mfree, s_mrand, s_mcar, s_mback

career_menu:                    ; NEW GAME -> CAREER: always a new career
        call career_load        ; (CONTINUE CAREER is in the main menu since
        jr nz,.new              ; 2026-12-20, Balázs); one exists: confirm
        ld hl,cf_def
        call lsel
        xor a
        ld de,s_mcnew
        call menu_run
        or a
        jr nz,.back             ; BACK / ESC
.new:   call career_new
        ld a,(ne_cancel)        ; name entry left with ESC
        dec a
        jr z,.back
        ld a,GM_CAREER
        ld (game_mode),a
        ld a,0xFF               ; and its opening scene plays again (cine.asm)
        ld (cin_last),a
        jp mission_start
.back:  ld a,3                  ; the NEW GAME menu, on CAREER
        jp mode_menu2.again

; ---- MAIN MENU items (from menu.asm main_menu): with a career on the disk
; (THEDEEP.CAR) CONTINUE CAREER comes first (Balázs 2026-12-20: continuing
; it from NEW GAME -> CAREER was not logical).  A = line, in the 6-item
; numbering -> A = chosen line in the same numbering, 0xFF = ESC; CONTINUE
; CAREER starts the next career mission from here.
mm_run: call career_load        ; Z: there is one
        ld hl,mm_d4             ; no career: NEW GAME, SAVED GAMES, SETTINGS,
        ld de,mm_m4             ; EXIT (Balázs 2026-12-21: PROGRESS only with
        jr nz,.n                ; an active career)
        ld hl,mm_d6
        ld de,mm_m6
.n:     ld (mm_mp),de
        push hl
        ld a,(mm_l)             ; the line, set by menu.asm mm_pick, in the
        or a                    ; 6-item numbering; 0 stays line 0 (with a
        jr z,.l0                ; career: CONTINUE CAREER)
        ld b,a
        ld c,0
.f:     ld a,(de)               ; its place in this menu
        cp b
        jr z,.fd
        inc de
        inc c
        jr .f
.fd:    ld a,c
.l0:    pop hl
        ld de,s_mmain
        call menu_run
        cp 0xFF
        ret z                   ; ESC
        ld e,a
        ld d,0
        ld hl,(mm_mp)
        add hl,de
        ld a,(hl)               ; -> 6-item numbering (menu.asm main_menu)
        cp MM_PROG
        jr z,.pr
        cp MM_CONT
        ret nz
        pop hl                  ; CONTINUE CAREER: not back to main_menu
        call log_load           ; the patrol log with the captain's name (was only
        ld a,GM_CAREER          ; read by NAPLÓ / ZUBBONYOM: after a restart the
        ld (game_mode),a        ; next mission wrote an empty log over it,
        jp mission_start        ; Balázs 2026-12-21)
.pr:                            ; PROGRESS: LOG AND HALL OF FAME, MY UNIFORM
        ld hl,pr_def+7
        ld de,o_cin_hu
        call lsp
        ld hl,pr_def
        ld de,y_mprog
        xor a
        call menu_run
        cp 2
        jr z,.pf
        cp 3
        jr z,.pc
        jr nc,.pb               ; BACK / ESC: the main menu, on PROGRESS
        add a,2
        ret
.pc:    ld hl,xj_title_screen   ; HISTORY SCENES (cine.asm loads over this overlay)
        push hl
        ld a,0xFE
        jp cine
.pf:    ld hl,xj_title_screen   ; MY JOLLY ROGER
        push hl
        jp flag_view
.pb:    ld a,MM_PROG
        ld (mm_l),a
        jp mm_run
MM_PROG     equ 0xFD
MM_CONT     equ 0xFE
mm_mp:      dw 0
mm_d4:      db 4 : dw s_mnew, y_mgame, y_mset, s_mexit
mm_m4:      db 0, 1, 4, 5
mm_d6:      db 6 : dw s_mccont, s_mnew, y_mgame, y_mprog, y_mset, s_mexit
mm_m6:      db MM_CONT, 0, 1, MM_PROG, 4, 5
pr_def:     db 5 : dw s_mlog, y_muni, y_flag, 0, s_mback
cf_def:     db 2 : dw o_crepl_hu, s_mback
            db 2 : dw o_crepl_en, s_mback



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

; DE = an overlay pair: its text in the language into the menu def at HL
lsp:    call ov_lang
        ld (hl),e
        inc hl
        ld (hl),d
        ret

; ---- SETTINGS -------------------------------------------------------
sm_run: xor a
.p1:    push af
        ld hl,st_p1+11
        ld de,o_next_hu
        call lsp
        ld hl,st_p1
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
        call key_save           ; kept in THEDEEP.KEY (Balázs 2026-12-22)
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
        ld hl,st_p2+13
        ld de,o_prev_hu
        call lsp
        ld hl,st_p2
        pop af
        ld de,y_mset
        call menu_run
        cp 7
        jr nc,.back
        cp 6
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

st_p1:      db 7 : dw MS_DIFF, s_mlang, MS_CTRL, s_mkeys, MS_MUS, 0, s_mback
st_p2:      db 8 : dw MS_AIM, MS_MAP, MS_SKY, MS_SON, MS_GMUS, MS_CIN, 0, s_mback
st_vars:    dw aid_aim, aid_map, sky_on, son_on, mus_game, cin_on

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
        call gm_write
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

; the career (read into memory) into the slot SAVE_SLOT, as a menu save
; (day 0xFF) -> Z: written
gm_write:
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
        ret

; ---- automatic save after a won career mission (Balázs 2026-12-19) ----
; into the slot holding this captain's menu save, else the first free slot,
; else the slot page ("AUTOMATIKUS MENTÉS: VÁLASSZ HELYET!", ESC: no save)
; First the career files themselves; the disk not writable (Amiga deep test
; 2026-12-24: it stayed silent): a page says so, ENTER tries again
as_run: call car_files          ; mis_no.., car_cap.. from memory
        jr nz,.bad
        ld a,(mis_no)
        cp NMIS
        ret nc                  ; the career is over: no slot
        ld bc,'5'               ; B = 0 (no free slot yet), C = slot digit
.l:     ld a,c
        ld (SAVE_SLOT),a
        push bc
        ld hl,dat_buf
        ld de,save_name
        ld bc,SLOT_HDR
        call file_read
        pop bc
        jr z,.used
        ld b,c                  ; free (going 5 .. 1: the first one stays)
        jr .n
.used:  ld a,(dat_buf+clk_day-save_magic)
        inc a
        jr nz,.n                ; a mission save
        ld hl,dat_buf+car_cap-save_magic
        ld de,car_cap
        push bc
        ld b,10
.c:     ld a,(de)
        cp (hl)
        jr nz,.ne
        inc hl
        inc de
        djnz .c
        pop bc
        jr .go                  ; this captain's menu save: overwrite it
.ne:    pop bc
.n:     dec c
        ld a,c
        cp '0'
        jr nz,.l
        ld a,b
        or a
        jr z,.pick
        ld c,a
.go:    ld a,c
        ld (SAVE_SLOT),a
.wr:    call gm_write
        ret z
.bad:   ld a,5
        call gm_slot
        jr nz,as_run
        ret
.pick:  ld a,4                  ; all five taken: the player chooses
        call gm_slot
        ret z                   ; ESC: no automatic save
        jr .wr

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
