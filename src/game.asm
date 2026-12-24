; =====================================================================
;  title, game flow, save / load
; =====================================================================
K_F2    equ 0x26

; ---------------------------------------------------------------------
title_screen:
        call new_game_state
        ; demo scene: sunset, ships around
        ld a,18
        ld (clk_hour),a
        ld a,40
        ld (clk_min),a
        call clock_tod
        ld hl,32000
        ld (sub_x),hl
        ld (sub_y),hl
        call convoy_spawn
        ; place demo ships around the sub at 2-6 km
        ld ix,ships
        ld iy,demo_pos
        ld b,MAX_SHIPS
.dp:    ld a,(ix+SH_TYPE)
        or a
        jr z,.dn
        ld l,(iy+0)
        ld h,(iy+1)
        ld (ix+3),l
        ld (ix+4),h
        ld l,(iy+2)
        ld h,(iy+3)
        ld (ix+6),l
        ld (ix+7),h
.dn:    ld de,SH_SIZE
        add ix,de
        ld de,4
        add iy,de
        djnz .dp
        ld a,1
        ld (title_mode),a
        xor a
        ld (msg_timer),a
        ld (msg_timer+1),a
        ld a,(mus_tune)         ; the title tune may already play (opening screen)
        cp low tune_title
        call nz,music_title
        jp yj_main_menu

demo_pos:
        dw 32900,29200, 30200,28800, 35500,31000, 28500,33500
        dw 33800,34900, 31100,35800, 27800,30300, 36500,33000

title_panel:
        ld a,SEG_PN
        call clear_seg
        ld hl,title_lines
.lp:    ld a,(hl)
        cp 0xFF
        ret z
        ld b,a
        inc hl
        ld a,(hl)
        ld (txt_fg),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        push de
        call strlen
        ld c,a
        ld a,40
        sub c
        srl a
        ld c,a
        call at_panel
        xor a
        ld (txt_bg),a
        pop de
        call pstr
        pop hl
        jr .lp
; code3 texts (tutorial, echo sounder, save slots) of the current language
tx_load:
        ld a,(seg_y)
        ld b,a
        ld a,(lang)
        or a
        ld a,D_TX_HU
        jr z,.l
        ld a,D_TX_EN
.l:     ld hl,WIN+(tx_block-0x8000)
        jp dat_load
lang:   db 0

title_lines:
        db 0,2 : dw s_help7
        db 2,1 : dw s_help1
        db 3,1 : dw s_help2
        db 4,1 : dw s_help3
        db 5,1 : dw s_help4
        db 6,1 : dw s_help5
        db 7,1 : dw s_help6
        db 8,1 : dw s_help9
        db 9,2 : dw s_help8
        db 10,1 : dw s_lang
        db 12,3 : dw s_title_start
        db 0xFF

draw_title_overlay:
        cp 2
        jr z,.over
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld de,s_name
        push de
        call strlen
        add a,a
        neg
        add a,40
        ld c,a
        ld b,20
        pop de
        call pbig
        ld b,40
        ld de,s_title_sub
        call pcentre_view
        ld b,118
        ld de,s_title_ent
        jp pcentre_view
.over:  ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,30
        ld de,s_over1
        jp pcentre_view

; ---------------------------------------------------------------------
new_game_state:
        ld hl,GS_START
        ld bc,GS_END-GS_START
.z:     ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.z
        ld a,0xFF
        ld (pal_idx),a
        ld (view_mode),a
        ld (uw_level),a
        ld a,1
        ld (need_pal),a
        ld hl,0xFFFF
        ld (battery),hl
        ld (fuel),hl
        ld (oxygen),hl
        xor a
        ld (warn_flags),a
        ld hl,sec_cond
        ld b,6
.sc:    ld (hl),100
        inc hl
        djnz .sc
        ld a,255
        ld (air),a
        ld a,100
        ld (ballast),a
        ld hl,tubes
        ld b,4
.t:     ld (hl),255
        inc hl
        djnz .t
        ld a,8
        ld (reserve),a
        ld a,1
        ld (engine),a
        ld (map_scale),a
        ld a,3
        ld (telegraph),a
        ld hl,0x2000
        ld (sub_head),hl
        ld hl,0x800
        ld (sub_spd),hl
        ld hl,9000
        ld (sub_x),hl
        ld hl,56000
        ld (sub_y),hl
        ld a,5
        ld (clk_hour),a
        ld a,20
        ld (clk_min),a
        call clock_tod
        ld hl,40
        ld (conv_wait),hl
        ld hl,11000
        ld (cur_vis),hl
        ld a,(frame_cnt)
        ld (last_frame),a
        jp clock_tod

new_game:
        call new_game_state
        ld hl,ships
        ld bc,MAX_SHIPS*SH_SIZE
.c:     ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.c
        ld hl,wx_init           ; code3 stub -> brfc overlay
        call yc_hl
        call panel_init
        call status_bar
        ld de,m_start
        ld a,1
        jp post_msg

; ---------------------------------------------------------------------
in_reset:   db 1
game_loop:
        ld a,1
        ld (kmap_on),a          ; redefined keys apply in the game
        ld hl,(loop_cnt)
        inc hl
        ld (loop_cnt),hl
        call kbd_edges
        KEYHIT K_STOP
        jp nz,.pause
        ld a,(map_on)
        or a
        jr nz,.nesc
        KEYHIT K_ESC
        jp nz,.pause
.nesc:  call page_keys           ; D L H K pages (help.asm, code2)
        jr z,.nkey
.hres:  ld a,(frame_cnt)
        ld (last_frame),a
        ld a,1
        ld (in_reset),a
        jr game_loop
.nkey:
        KEYHIT K_F1                 ; save / load: choose a slot first
        jr z,.nf1
        xor a
        jr .slot
.nf1:   KEYHIT K_F2
        jr z,.nf2
        ld a,1
.slot:  ld (slot_mode),a
        ld a,(map_on)
        or a
        call nz,map_close
        ld a,(slot_mode)
        call yc_slot_pick           ; A = '1'..'5', 0 = cancelled
        push af
        call scr_close
        pop af
        or a
        jr z,.hres
        ld (SAVE_SLOT),a
        ld a,(slot_mode)
        or a
        call z,save_game
        ld a,(slot_mode)
        or a
        call nz,load_game
        jr .hres
.nf2:
        KEYHIT K_TAB
        jr z,.ntab
        ld a,(map_on)
        or a
        jr nz,.mcl
        call map_open
        jr .ntab
.mcl:   call map_close
.ntab:  ld a,(map_on)
        or a
        jr z,.nmesc
        call map_keys
        KEYHIT K_N
        jr z,.nmz
        ld a,(map_zs)
        inc a
        cp 4                    ; X1 / X2 / X4 / X8 (X8: Balázs 2026-12-16)
        jr c,.mz
        xor a
.mz:    ld (map_zs),a
        call map_draw
.nmz:
        KEYHIT K_ESC
        jr z,.nmesc
        call map_close
        jr .nir0
.nmesc:                         ; F3 (music on/off): kbd_edges, everywhere
        ld a,(in_reset)
        or a
        jr z,.nir
        xor a
        ld (in_reset),a
        call input_reset
.nir0:
.nir:   call handle_input
        ; simulation ticks
        ld a,(frame_cnt)
        ld b,a
        ld a,(last_frame)
        ld c,a
        ld a,b
        ld (last_frame),a
        sub c
        ld c,12
        ld b,a
        ld a,(time_scale)
        cp 3
        ld a,b
        jr c,.cap
        ld c,60         ; strong warp: allow catching up after a drawn frame
.cap:   cp c
        jr c,.ok
        ld a,c
.ok:    ld hl,tick_acc
        add a,(hl)
        ld (hl),a
.tl:    ld a,(tick_acc)
        cp 24                   ; one game second per 24 frames: X1 = ~2x real time (was 12, then 6)
        jr c,.rend
        sub 24
        ld (tick_acc),a
        ld a,(time_scale)
        ld e,a
        ld d,0
        ld hl,ts_ticks
        add hl,de
        ld b,(hl)
.tk:    push bc
        call sim_tick
        pop bc
        ld a,(game_over)
        or a
        jr nz,.rend
        ld a,(time_scale)
        or a
        jr z,.tk1
        djnz .tk
.tk1:   jr .tl
.rend:  ld a,(map_on)
        or a
        jr z,.rv
        call map_step
        jr .rd
.rv:    ld a,(time_scale)
        cp 3
        jr c,.rv1
        ; strong time warp: draw only every ~0.5 s, the rest goes to the simulation
        ld a,(last_rend)
        ld b,a
        ld a,(frame_cnt)
        sub b
        cp 25
        jr nc,.rv0
        call engine_sound
        jr .rd
.rv0:   ld a,(frame_cnt)
        ld (last_rend),a
.rv1:   call render_view
        call panel_step
.rd:
        ld a,(damage)
        cp 100
        jr c,.alive
        ld a,1
        ld (game_over),a
.alive: ld a,(game_over)
        or a
        jr z,.notlost
        ld a,3
        ld (mis_result),a
        jp yj_mission_end
.notlost:
        call alarm_tick
        call mission_tick
        ld a,(mis_result)
        or a
        jp nz,yj_mission_end
        jp game_loop
.pause: ld de,s_pause
        ld a,3
        call post_msg
.pw:    call wait_frame
        call kbd_edges
        KEYHIT K_M
        jr nz,.tomenu
        ld hl,kpress
        ld b,10
        xor a
.pk:    or (hl)
        inc hl
        djnz .pk
        or a
        jr z,.pw
        ld hl,0
        ld (msg_timer),hl
        ld a,(frame_cnt)
        ld (last_frame),a
        ld de,s_blank9
        ld a,1
        call post_msg
        ld a,1
        ld (in_reset),a
        jp game_loop
.tomenu:                        ; leave the mission, back to the main menu
        ld de,s_blank9
        ld a,1
        call post_msg
        ld hl,0
        ld (msg_timer),hl
        ld a,(map_on)
        or a
        call nz,map_close
        call music_stop
        jp title_screen
ts_ticks:   db 1,4,8,16,32

game_over_screen:
        ld a,FX_DCHG
        ld b,PAN_C
        call snd_play
        xor a
        ld (engine_vol),a
        ld a,2
        ld (title_mode),a
        ; sinking view: hydrophone/underwater
        ld a,1
        ld (peri_up),a
        ld a,200
        ld (sub_depth+1),a
        ld a,SEG_PN
        call clear_seg
        ld a,1
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,3
        ld c,4
        call at_panel
        ld de,s_dships           ; (same text as s_over2 was)
        call pstr
        ld a,3
        ld (txt_fg),a
        ld a,(score_n)
        ld l,a
        ld h,0
        ld b,4
        call pnum
        ld a,1
        ld (txt_fg),a
        ld b,5
        ld c,4
        call at_panel
        ld de,s_over3
        call pstr
        ld a,3
        ld (txt_fg),a
        ld hl,(score_t)
        ld de,100
        call mul_hl_de
        ld b,5
        call pnum
        ld a,2
        ld (txt_fg),a
        ld b,9
        ld c,12
        call at_panel
        ld de,s_over4
        call pstr
.w:     call wait_frame
        call kbd_edges
        call render_view
        KEYHIT K_SPACE
        jr z,.w
        xor a
        ld (title_mode),a
        jp title_screen

; =====================================================================
;  EXOS interface (save / load) - the game runs with EXOS switched off,
;  for file access we give the machine back to EXOS for a moment.
; =====================================================================
CHAN    equ 0x55

        MACRO EXOS fn
            rst 0x30
            db fn
        ENDM

; ---------------------------------------------------------------------
; leave the game: hand the machine back to EXOS and start IS-BASIC
; (the program was loaded from BASIC); a cold reset if that fails
game_exit:                      ; from menu.asm (code3) after the sound is off
        call exos_enter
        di
        ld a,low (0xF900>>4)    ; EXOS' own line parameter table
        out (0x82),a
        ld a,0xF900>>12
        out (0x83),a
        or 0x40
        out (0x83),a
        or 0x80
        out (0x83),a
        ei
        ld de,s_basicx
        EXOS 26
        ld c,0x80               ; no BASIC: cold start
        EXOS 0
        jr $
s_basicx:   db 5,'BASIC'

exos_enter:
        di
        ld a,0xFF
        out (0xB2),a            ; EXOS system segment back to page 2
        ld hl,exos_irq
        ld de,0x0038
        ld bc,3
        ldir
        ld a,0x34
        out (0xB4),a
        ei
        ret

exos_leave:
        di
        ld a,(cur_p2)
        out (0xB2),a
        ld a,0xC3
        ld (0x0038),a
        ld hl,isr
        ld (0x0039),hl
        call lpt_soft
        call snd_init
        ld a,0x30
        out (0xB4),a
        ld a,(cur_p3)
        out (0xB3),a
        ld a,(cur_p2)
        out (0xB2),a
        ld a,1
        ld (need_pal),a
        ei
        ret

save_game:                      ; (file_write: create, or overwrite in place)
        ld hl,save_magic
        ld de,save_name
        ld bc,SAVE_END-save_magic
        call file_write
        call z,car_files        ; a career save: the career files follow it
        ld de,m_saved
        ld a,3
        jr z,.p
        ld de,m_saveerr
        dec a
.p:     jp post_msg

; career mode: write THEDEEP.CAR (mis_no..car_ships) and THEDEEP.LOG
; (car_cap..car_log) from memory (after F1 save / F2 load; Balázs 2026-12-18)
; -> Z: written (or not a career)
car_files:
        ld a,(game_mode)
        sub GM_CAREER
        jr nz,.no
        ld hl,mis_no
        ld de,car_name
        ld bc,CAR_LEN
        call file_write
        ret nz
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        jp file_write
.no:    xor a
        ret

load_game:
        call exos_enter
        ld a,CHAN
        ld de,save_name
        EXOS 1                  ; open
        or a
        jr nz,.err
        ld a,CHAN
        ld de,load_buf
        ld bc,4
        EXOS 6                  ; read magic
        or a
        jr nz,.err
        ld hl,load_buf
        ld de,save_magic
        ld b,4
.cmp:   ld a,(de)
        cp (hl)
        jr nz,.err
        inc hl
        inc de
        djnz .cmp
        ld a,CHAN
        ld de,save_magic+4
        ld bc,SAVE_END-save_magic-4
        EXOS 6
        or a
        jr z,.rd
        cp 0xE4                 ; .EOF: a save from before the radio log
        jr nz,.err
        xor a
        ld (rl_n),a
.rd:
        ld a,CHAN
        EXOS 3
        call exos_leave
        ; refresh everything
        ld a,0xFF
        ld (pal_idx),a
        ld (view_mode),a
        ld (uw_level),a
        ld a,(frame_cnt)
        ld (last_frame),a
        xor a
        ld (tick_acc),a
        ld (game_over),a
        call clock_tod
        call panel_init
        call status_bar
        ; a career save carries its captain, career and patrol log (Balázs:
        ; jump between two captains): they become the current career files
        call car_files
        ld de,m_loaded
        ld a,3
        jp post_msg
.err:   ld a,CHAN
        EXOS 3
        call exos_leave
        ld de,m_loaderr
        ld a,2
        jp post_msg

save_name:  db SVN_LEN
            db SAVE_NAME
SVN_LEN equ $-save_name-1
SAVE_SLOT equ save_name+8           ; the digit of THEDEEPn.SAV
load_buf    equ dat_buf+600 ; 4 bytes: the save magic (dat_buf is free then)
slot_mode:  db 0            ; 0 save, 1 load (F1 / F2)

; ask EXOS for the video segments we draw into (so EXOS never puts
; channel buffers there); give back everything else
alloc_segments:
        ld hl,seg_free
        ld (seg_fp),hl
        ld b,16
.lp:    push bc
        EXOS 24
        ld (exos_st+1),a
        ld a,c
        ld (exos_st+2),a
        ld a,(exos_st+1)
        pop bc
        or a
        jr nz,.done
        ld a,(exos_st+2)
        ld c,a
        cp SEG_VA
        jr z,.keep
        cp SEG_PN
        jr z,.keep
        cp SEG_VB
        jr z,.keep
        ld a,(seg_x)
        or a
        jr nz,.y
        ld a,c
        ld (seg_x),a            ; in-game code (code2, page 2)
        jr .nx
.y:     ld a,(seg_y)
        or a
        jr nz,.free1
        ld a,c
        ld (seg_y),a            ; menus and mission screens (code3, page 2)
        jr .done
.free1: ld hl,(seg_fp)
        ld (hl),c
        inc hl
        ld (seg_fp),hl
        jr .nx
.keep:  ld hl,seg_got
        inc (hl)
.nx:    ld a,(seg_got)
        cp 3
        jr z,.done
        djnz .lp
.done:  ; if we got the shared segment, keep only a token part of it so that
        ; EXOS has room for channel buffers (save / load)
        ld a,(exos_st+1)
        cp 0x7F
        jr nz,.nosh
        ld (exos_st+4),de
        ld de,0x0100
        EXOS 23
        ld (exos_st),a
.nosh:  ; free the rest
        ld hl,(seg_fp)
        ld de,seg_free
        or a
        sbc hl,de
        ret z
        ld b,l
        ld hl,seg_free
.fr:    push bc
        push hl
        ld c,(hl)
        EXOS 25
        pop hl
        pop bc
        inc hl
        djnz .fr
        ret

seg_x:      db 0
seg_y:      db 0
cur_p2:     db 0
seg_got:    db 0
seg_fp:     dw 0
seg_free    equ dat_buf     ; 16 bytes, only at start-up (before any dat_load)
exos_irq:   ds 3
exos_st:    ds 8
loop_cnt:   dw 0
last_rend:  db 0
prof_t:     db 0
prof_r:     dw 0
prof_p:     dw 0
prof_s:     dw 0
prof_r2:    dw 0
prof_r3:    dw 0
; add frames elapsed since prof_t to (HL), restart timer
prof_acc:
        ld a,(frame_cnt)
        ld b,a
        ld a,(prof_t)
        ld c,a
        ld a,b
        ld (prof_t),a
        sub c
        add a,(hl)
        ld (hl),a
        ret nc
        inc hl
        inc (hl)
        ret

; alarm bell and the flashing alarm lamp in the status line
alarm_tick:
        ld a,(alarm_t)
        or a
        jr nz,.on
        ld a,(alarm_shown)
        or a
        ret z
        xor a
        ld (alarm_shown),a
        jp status_bar
.on:    ld hl,bell_t
        ld a,(hl)
        or a
        jr z,.ring
        dec (hl)
        jr .lamp
.ring:  ld (hl),12
        ld a,FX_BELL
        ld b,PAN_C
        call snd_play
.lamp:  ld a,(frame_cnt)
        and 16
        ld b,a
        ld a,(alarm_shown)
        cp b
        ret z
        ld a,b
        ld (alarm_shown),a
        or a
        jp z,status_bar
        MAPSEG SEG_VA
        ld c,0
        call at_status
        ld hl,(txt_ptr)
        ld de,ROWB
        add hl,de
        ld (txt_ptr),hl
        ld a,2
        ld (txt_fg),a
        ld a,1
        ld (txt_bg),a
        ld de,m_alarm8
        call pstr
        xor a
        ld (txt_bg),a
        ld b,8                  ; the lamp covers the name: redraw it later
        jp stat_inv_b
alarm_shown: db 0
bell_t:     db 0

; ---------------------------------------------------------------------
; generic small files: DE = name (length-prefixed), HL = data, BC = length
; Z = ok
file_write:
        ld (fw_hl),hl
        ld (fw_bc),bc
        ld (fw_de),de
        call exos_enter
        ld a,CHAN
        ld de,(fw_de)
        EXOS 2
        or a
        jr z,.ok
        ld a,CHAN
        EXOS 3
        ld a,CHAN
        ld de,(fw_de)
        EXOS 1
        or a
        jr nz,fw_close
.ok:    ld a,CHAN
        ld de,(fw_hl)
        ld bc,(fw_bc)
        EXOS 8
fw_close:
        push af
        ld a,CHAN
        EXOS 3
        pop hl                  ; EXDOS keeps the last sectors until the close:
        ld l,a                  ; a full or write-protected disk may only show
        push hl                 ; there, so its status counts too
        call exos_leave
        pop hl
        ld a,h
        or l
        ret
file_read:
        ld (fw_hl),hl
        ld (fw_bc),bc
        ld (fw_de),de
        call exos_enter
        ld a,CHAN
        ld de,(fw_de)
        EXOS 1
        or a
        jr nz,fw_close
        ld a,CHAN
        ld de,(fw_hl)
        ld bc,(fw_bc)
        EXOS 6
        jr fw_close
car_name:   db 11,"THEDEEP.CAR"
fw_hl:  dw 0
fw_bc:  dw 0
fw_de:  dw 0

; ---------------------------------------------------------------------
; page-2 overlays: seg_x = in-game code (code2), seg_y = menus and mission
; screens (code3). AF is kept.
map_x:  push af
        ld a,(seg_x)
        jr map_p2
map_y:  push af
        ld a,(seg_y)
map_p2: ld (cur_p2),a
        out (0xB2),a
        pop af
        ret
; into code3
yj_main_menu:   call map_y
                jp main_menu
yj_mission_end: call map_y
                jp mission_end
; HL is not kept
yc_tut_tick:    ld hl,tut_tick
                jr yc_hl
yc_help_keys:   ld hl,help_keys
                jr yc_hl
yc_dmg_show:    ld hl,dmg_show
                jr yc_hl
yc_slot_pick:   ld hl,slot_pick
                jr yc_hl
yc_echo_show:   ld hl,echo_show
yc_hl:          call map_y
                call .j
                jr map_x
.j:             jp (hl)
; from code3 into in-game code (code2, or page-0/1 code that uses it)
; SPACE released: torpedo; in the radar view the transmitter on / off
sp_fire:        ld a,(ext_view)
                and 2
                jp z,fire_torpedo
                ld hl,rad_txt
                jr yc_hl
xc_rad_dial:    call map_x
                call rad_dial
                jr map_y
xc_beep:        call map_x
                call beep
                jr map_y
xc_ships_tick:  call map_x
                call ships_tick
                jr map_y
xc_render_view: call map_x
                call render_view
                jr map_y
xc_new_game:    call map_x
                call new_game
                jr map_y
xc_load_game:   call map_x
                call load_game
                jr map_y
xc_clock_tod:   call map_x
                call clock_tod
                jr map_y
xc_allies_init: call map_x
                call allies_init
                jp map_y
xj_title_screen: call map_x
                jp title_screen
xc_rv_panel:    call map_x            ; mission_end: the panel's chart calls code2
                call render_view
                call panel_step
                jp map_y
xj_game_loop:   call map_x
                jp game_loop
