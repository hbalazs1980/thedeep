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
.tab:   add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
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
        ld de,s_mhint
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
            dw aid_aim, y_aim
            dw aid_map, y_map
            dw son_on, y_son
            dw mus_game, y_gmus
ctrl_strs:  dw s_ctrl0, s_ctrl1, s_ctrl2
diff_strs:  dw s_diff0, s_diff1, s_diff2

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
        ld a,(frame_cnt)
        and 3
        call z,xc_ships_tick
        call xc_render_view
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
.mm:    xor a
.again: ld hl,mm_def
        ld de,s_mmain
        call menu_run
        cp 0xFF
        jr z,.again0
        or a
        jp z,mode_menu
        dec a
        jr z,.load
        dec a
        jr z,.log
        dec a
        jr z,.ctrl
        dec a
        jr z,.diff
        dec a
        jr z,.lang
        dec a
        jr z,.keys
        dec a
        jr z,.sky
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
.sky:   jp set_menu
.keys:  call keys_menu
        call scr_close
        jp xj_title_screen
.again0:
        xor a
        jr .again
.diff:  ld a,(difficulty)
        inc a
        cp 3
        jr c,.d
        xor a
.d:     ld (difficulty),a
        ld a,4
        jr .again
.ctrl:  ld a,(ctrl_mode)
        inc a
        cp 3
        jr c,.c
        xor a
.c:     ld (ctrl_mode),a
        ld a,3
        jr .again
.lang:  call lang_toggle
        ld a,5
        jr .again
.log:   call log_view
        call scr_close
        jp xj_title_screen
.load:  ld a,1
        call slot_pick
        push af
        call scr_close
        pop af
        or a
        jp z,xj_title_screen
        ld (SAVE_SLOT),a
        xor a
        ld (title_mode),a
        call xc_new_game
        call xc_load_game
        ld a,(game_over)
        or a
        jp nz,xj_title_screen
        ld a,(game_mode)
        cp GM_CAREER
        call z,log_load
        call subc_load
        call air_load
        call music_game
        ld a,1
        ld (in_reset),a
        jp xj_game_loop

mm_def:     db 9 : dw s_mnew, s_mload, s_mlog, MS_CTRL, MS_DIFF, s_mlang, s_mkeys, y_mset, s_mexit

; SETTINGS: aiming aid, chart contacts, sky graphics (on/off), back
set_menu:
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

mode_menu:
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
        jr mission_start

md_def:     db 5 : dw s_mtut, s_mfree, s_mrand, s_mcar, s_mback

career_menu:
        xor a
.again: ld hl,cm_def
        ld de,s_mcar
        call menu_run
        cp 2
        jr nc,mode_menu         ; back or ESC
        or a
        jr nz,.cont
        call career_new
        ld a,(ne_cancel)        ; name entry left with ESC: back here
        dec a
        jr z,.again
        jr .go
.cont:  call career_load
        jr z,.go
        ld de,s_nocar
        ld a,3
        call post_msg
        ld a,1
        jr .again
.go:    ld a,GM_CAREER
        ld (game_mode),a
        jr mission_start

cm_def:     db 3 : dw s_mcnew, s_mccont, s_mback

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
