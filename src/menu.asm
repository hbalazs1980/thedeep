; =====================================================================
;  menus on the title screen (panel area), demo scene keeps running
; =====================================================================
MS_CTRL     equ 1               ; special item: control mode text
MS_MUS      equ 2               ; special item: music on/off
MS_DIFF     equ 3               ; special item: difficulty
MS_SKY      equ 4               ; special items 4..7: on/off settings (ms_tab)
MS_AIM      equ 5
MS_MAP      equ 6
MS_SON      equ 7
MS_GMUS     equ 8               ; music during the mission (mus_game)
MS_CIN      equ 9               ; history scenes (cin_on)
MS_OIL      equ 11              ; oil trail, dead reckoning (setm.asm page 3)
MS_DR       equ 12
MS_BOW      equ 13
MS_TF       equ 10              ; torpedo faults (tf_on)

; HL = menu (db n : dw items), DE = title, A = selected -> A = choice / 0xFF (ESC)
menu_run:
        ld (mn_def),hl
        ld (mn_title),de
        ld (mn_sel),a
        call menu_draw
.lp:    call title_frame
        KEYHIT K_UP
        jr z,.nu
        ld a,(mn_sel)
        or a
        jr nz,.up
        ld hl,(mn_def)          ; top: wrap to the last item
        ld a,(hl)
.up:    dec a
        jr .mv
.nu:    KEYHIT K_DOWN
        jr z,.nd
        ld hl,(mn_def)
        ld a,(mn_sel)
        inc a
        cp (hl)
        jr c,.mv
        xor a                   ; bottom: wrap to the first item
.mv:    ld (mn_sel),a
        call xc_beep
        call menu_draw
        jr .lp
.nd:    KEYHIT K_ESC
        jr nz,.esc
        KEYHIT K_ENTER
        jr nz,.ok
        KEYHIT K_SPACE
        jr z,.lp
.ok:    call xc_beep
        ld a,(mn_sel)
        ret
.esc:   ld a,0xFF
        ret

menu_draw:
        ld a,SEG_PN
        call clear_seg
        ld de,(mn_title)
        ld b,0
        ld a,2
        call scr_ctext
        ld hl,(mn_def)
        ld b,(hl)
        inc hl
        ld c,0                  ; index
.it:    push bc
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ; special items
        ld a,d
        or a
        jr nz,.str
        ld a,e
        cp MS_DIFF
        jr nz,.nd
        ld a,(difficulty)
        ld hl,diff_strs
        jr .tab
.nd:    cp MS_CTRL
        jr nz,.nm
        ld a,(ctrl_mode)
        ld hl,ctrl_strs
        call .tf
        call ov_lang
        jr .str
.tf:    add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
.tab:   call .tf
        jr .str
.nm:    cp MS_SKY
        jr nc,.tg
        ld de,s_mus1
        ld a,(music_on)
        or a
        jr nz,.str
        ld de,s_mus0
        jr .str
.tg:    sub MS_SKY              ; on/off setting: var, label; + KI/BE in tut_buf
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld hl,ms_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(de)
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,tut_buf
        call .cp
        ld de,y_off
        or a
        jr z,.off
        ld de,y_on
.off:   call .cp
        ld de,tut_buf
.str:   pop hl
        pop bc
        push bc
        push hl
        ; Y in half rows (4 lines): 4 + 4 * index up to 5 items, see below
        ; for 6-7 items (1.5 row spacing), 4 + 2 * index for longer menus
        ; (row 1 stays blank; the hint is on row 12)
        push hl
        ld hl,(mn_def)
        ld l,(hl)               ; L = number of items
        ld a,c
        add a,a
        ld h,a                  ; 2i
        ld a,l
        cp 8
        ld a,h
        jr nc,.y
        add a,c                 ; 3i
        ld h,a
        ld a,l
        cp 6
        ld a,h
        jr c,.y4
        ld a,c                  ; 6-7 items: 4 + 3i for the first four (rows
        cp 4                    ; 0-7 are one block), then whole rows 8, 9, 10
        ld a,h                  ; (each panel row from 8 on has its own LPT
        jr c,.y                 ; entry with a 2-line gap: no half rows there)
        ld a,c
        add a,a
        add a,4
        jr .y
.y4:    add a,c                 ; 4i
.y:     add a,4
        ld b,a
        pop hl
        ld a,(mn_sel)
        cp c
        ld a,1
        jr nz,.nsel
        ld a,3
.nsel:  call .mt
        pop hl
        pop bc
        inc c
        dec b
        jp nz,.it
        ld de,s_mhint_hu
        call ov_lang
        ld b,12
        ld a,2
        jp scr_ctext

; centred text DE in colour A at half row B (4-line units) of the page
.mt:
        push af
        push bc
        push de
        call strlen
        pop de
        pop bc
        ld c,a
        ld a,40
        sub c
        srl a
        ld c,a
        pop af
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        srl b                   ; row, carry = half a row lower
        push af
        push de
        call at_panel
        pop de
        pop af
        jp nc,pstr
        ld hl,(txt_ptr)
        ld bc,320               ; 4 lines of 80 bytes
        add hl,bc
        ld (txt_ptr),hl
        jp pstr

; copy the string DE to HL (HL ends on its 0), A kept
.cp:    ld c,a
.c1:    ld a,(de)
        ld (hl),a
        inc de
        inc hl
        or a
        jr nz,.c1
        dec hl
        ld a,c
        ret
ms_tab:     dw sky_on, y_sky
            dw sw_aim, y_aim
            dw sw_map, y_map
            dw son_on, y_son
            dw mus_game, y_gmus
            dw cin_on, y_cin
            dw sw_tf, y_tf
ms_oil:     dw sw_oil, 0            ; (setm.asm puts the texts)
ms_dr:      dw sw_dr, 0
ms_bow:     dw sw_bow, 0
ctrl_strs:  dw s_ctrl0_hu, s_ctrl1_hu, s_ctrl2_hu

; one frame of the title demo
title_frame:
        xor a
        ld (kmap_on),a
        call wait_frame
        call kbd_edges
        call music_tick
        ld hl,(peri_rel)
        ld de,40
        add hl,de
        ld (peri_rel),hl
        call xc_render_view     ; the ships stand still (title_screen in mtick.asm)
        call rnd                ; the player's time in the menu mixes the dice
        ld a,(frame_cnt)
        and 7
        ret nz
; the game's status line is in view above the title picture: keep it blank
stat_blank:
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld hl,WIN+(NICK_STAT&0x3FFF)
        ld de,WIN+(NICK_STAT&0x3FFF)+1
        ld bc,10*ROWB-1
        ld (hl),0
        ldir
        ret

; ---------------------------------------------------------------------
main_menu:
        xor a                   ; no engine noise in the menus (Balazs: it
        ld (engine_vol),a       ; stayed on after leaving a mission with M)
        ld a,(tr_back)          ; after a lesson: straight back to KIKÉPZÉS
        or a
        jr z,.mm
        xor a
        ld (tr_back),a
        ld a,(tut_les)          ; the next lesson is highlighted
        inc a
        jp train_menu.ent
.mm:    ld de,(mm_msg)          ; a message from the SAVED GAMES / CAREER
        ld a,d                  ; menu (the title screen was rebuilt)
        or a
        jr z,.m0
        ld a,3
        call post_msg
        ld hl,0
        ld (mm_msg),hl
.m0:    xor a
.again: call mm_pick             ; setc: A = line -> chosen line (6-item numbering)
        cp 0xFF
        jr z,.mm
        or a
        jp z,mode_menu
        dec a
        jr z,game_menu
        dec a
        jr z,.log
        dec a
        jr z,.uni
        dec a
        jr z,set_menu
        di
        xor a
        ld (isr_on),a
        ld b,8
        ld c,0xA8
.v:     out (c),a
        inc c
        djnz .v
        out (0x81),a            ; black border
        jp game_exit
.uni:   call uni_view       ; MY UNIFORM: the service record page (carc)
        jr .lg2
.log:   call log_view
.lg2:   call scr_close
        jp xj_title_screen
mm_msg:     dw 0

; SETTINGS: DAT overlay setc (src/setm.asm) over mis_tab
; SAVED GAMES / CAREER: the same overlay, its second entry
game_menu:
        ld hl,mis_tab+3
        jr set_ov
set_menu:
        ld hl,mis_tab
set_ov: push hl
        ld a,D_SETC
        ld hl,mis_tab
        jp dat_p2

mode_menu:                      ; NEW GAME and CAREER menus: setc overlay
        ld hl,mis_tab+6         ; (setm.asm, moved for code3 room 2026-12-19)
        jr set_ov
; NEW GAME.  A = line
mode_menu2:
        xor a
.again: ld hl,md_def
        ld de,s_mmode
        call menu_run
        cp 4                    ; back, ESC (0xFF)
        jp nc,main_menu
        cp 3
        jp z,career_menu
        or a
        jp z,train_menu
        ld hl,sp_rq             ; no special operation (setm.asm mm_run)
        ld (hl),0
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
sp_rq:      db 0
md_def:     db 5 : dw s_mtut, s_mfree, s_mrand, s_mcar, s_mback
career_menu:                    ; NEW GAME -> CAREER: always a new career
        call career_load        ; (CONTINUE CAREER is in the main menu since
        jr nz,.new              ; 2026-12-20, Balázs); one exists: confirm
        ld hl,cf_def
        call lsel
        xor a
        ld de,s_mcnew_hu
        call ov_lang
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

; CONTINUE CAREER, from setc's mm_run (its return address on the stack).  With a
; live career (not yet captain) a menu (Balázs 2026-12-25): the next mission,
; SPECIAL OPERATIONS, back; a finished one: the page before a new career
cont_menu:
        call career_load
        ld a,(car_rank)
        cp 5
        jr nc,.fin
        ld hl,ct_def+1
        ld de,o_cnext_hu
        call lsp
        ld hl,ct_def
        ld de,s_mccont
        xor a
        call menu_run
        cp 2
        jr c,.g
        xor a                   ; BACK / ESC: the main menu, on this line
        ld (mm_l),a
        jp mm_run
.g:     or a
        jr z,.c
        ld (sp_rq),a            ; a special operation: a random mission with
        pop hl                  ; another page before it (rndm.asm)
        ld a,GM_RAND
        jr .go
.c:     pop hl                  ; not back to main_menu
        call log_load           ; the patrol log with the captain's name (was only
        ld a,GM_CAREER          ; read by NAPLÓ / ZUBBONYOM: after a restart the
.go:    ld (game_mode),a        ; next mission wrote an empty log over it,
        jp mission_start        ; Balázs 2026-12-21)
.fin:   pop hl                  ; finished: nothing to go on with, a new one is
        jp career_menu          ; asked for first (it began again without a word)
ct_def:     db 3 : dw 0, y_spec, s_mback

; main menu items (setc mm_run): with a career, CONTINUE CAREER first
mm_pick:
        ld (mm_l),a             ; (set_ov loses A)
        ld hl,mis_tab+12
        jp set_ov
mm_l:   db 0
; after a won career mission (mission.asm): automatic save into a slot
auto_save:
        ld hl,mis_tab+9
        jp set_ov

mn_def:     dw 0
mn_title:   dw 0
mn_sel:     db 0

; switch Hungarian <-> English: swap the active string block with the other one,
; then the code3 texts of the language (moved from game.asm: page 0/1 is full)
lang_toggle:
        ld a,(lang)
        xor 1
        ld (lang),a
        add a,D_STR_HU
        ld b,0
        ld hl,str_block
        call dat_load
        jp tx_load
