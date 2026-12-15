; =====================================================================
;  KIKÉPZÉS (training): lessons, steps, the lesson menu and the end page
;  (code3).  A lesson is a range of steps (les_tab); each step shows its
;  task (t_N) and, a few seconds later, a hint (u_N), by turns.  '@'+letter
;  in the texts is a game key (action 'A'+n), written with the player's own
;  key (keys.asm tut_fmt).
; =====================================================================
TUT_N   equ 24
TUT_SHIP equ 21                 ; the target ship turns up at this step
TUT_EXT equ 10                  ; the outside-view step (sim.asm sets tut_flag)
; from mission_tick (code2 tut_go) through yc_tut_tick, while tut_step < tut_end
tut_tick:
        call tut_cond
        jr z,.notyet
        ld hl,tut_step
        inc (hl)
        xor a
        ld (tut_t),a
        ld (tut_flag),a
        ld a,(map_scale)
        ld (tut_val),a
        ld a,(tut_step)
        cp TUT_SHIP
        call z,tut_ship
        ld a,(tut_step)
        ld hl,tut_end
        cp (hl)
        jr c,.show0
        ld a,1
        ld (mis_result),a
        ld de,s_tutok
        ld a,3
        jp post_msg
.notyet:
        ld a,(frame_cnt)
        and 0x0F
        ret nz
        ld hl,tut_t
        dec (hl)
        ld a,(hl)
        and 0x0F
        ret nz
        ld a,(hl)               ; every ~5 s: task and hint by turns
        and 0x10
        jr .show
.show0: xor a
.show:  ld b,0
        jr z,.t
        inc b
.t:     ld a,(tut_step)
        add a,a
        add a,b
        call tut_fmt            ; -> tut_buf, keys filled in
        ld de,tut_buf
        ld a,3
        jp post_msg

; NZ when the current step is done
tut_cond:
        ld a,(tut_step)
        add a,a
        ld e,a
        ld d,0
        ld hl,tut_ctab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        jp (hl)
tut_ctab:   dw tc_rud, tc_tel, tc_warp, tc_warp0                                  ; lesson 0
            dw tc_look, tc_ahead, tc_bino, tc_nobino, tc_flag, tc_scale, tc_flag   ; 1
            dw tc_perid, tc_elec, tc_dive, tc_echo, tc_deep, tc_echo0, tc_surf, tc_diesel ; 2
            dw tc_periu, tc_zoom, tc_fire, tc_kill                                ; 3
            dw tc_dock                                                            ; 4
            ASSERT ($-tut_ctab)/2 == TUT_N
tc_yes: or 1
        ret
tc_no:  xor a
        ret
tc_rud:     ld a,(rudder)
            or a
            ret
tc_tel:     ld a,(telegraph)    ; 0 back, 1 stop, 2 slow, 3 half, 4 full
            cp 4
            jp nc,tc_yes
            jp tc_no
tc_warp:    ld a,(time_scale)
            or a
            ret
tc_warp0:   ld a,(time_scale)
            or a
            jp z,tc_yes
            jp tc_no
tc_echo:    ld a,(echo_on)
            or a
            ret
tc_echo0:   ld a,(echo_on)
            or a
            jp z,tc_yes
            jp tc_no
tc_look:    ld hl,(peri_rel)
            ld a,h
            or l
            ret
tc_ahead:   ld hl,(peri_rel)
            ld a,h
            or l
            jp z,tc_yes
            jp tc_no
tc_bino:    ld a,(bino)
            or a
            ret
tc_nobino:  ld a,(bino)
            or a
            jp z,tc_yes
            jp tc_no
tc_flag:    ld a,(tut_flag)     ; chart closed / outside view used
            or a
            ret
tc_scale:   ld a,(tut_val)
            ld b,a
            ld a,(map_scale)
            cp b
            ret
tc_perid:   ld a,(peri_up)
            or a
            jp z,tc_yes
            jp tc_no
tc_elec:    ld a,(engine)       ; 0 electric
            or a
            jp z,tc_yes
            jp tc_no
tc_dive:    ld a,(sub_depth+1)
            cp 8
            jp nc,tc_yes
            jp tc_no
tc_periu:   ld a,(peri_up)
            or a
            ret z
            ld a,(sub_depth+1)
            cp 15
            jp nc,tc_no
            cp 2
            jp nc,tc_yes
            jp tc_no
tc_zoom:    ld a,(zoom)
            or a
            ret
tc_fire:    ld a,(fired_t)      ; a torpedo was fired
            or a
            ret
tc_kill:    ld a,(kills+T_FREIGHTER)
            or a
            ret
tc_deep:    ld a,(sub_depth+1)
            cp 40
            jp nc,tc_yes
            jp tc_no
tc_surf:    ld a,(sub_depth+1)
            cp 2
            jp c,tc_yes
            jp tc_no
tc_diesel:  ld a,(engine)
            or a
            ret
tc_dock:    ld a,(docked)
            or a
            ret

; target ship for the tutorial: a slow lone freighter crossing ahead
tut_ship:
        ld hl,0
        ld (conv_wait),hl
        ret


; ---------------------------------------------------------------------
; lessons: first step, end step (exclusive)
les_tab:    db 0,4, 4,11, 11,19, 19,23, 23,24
            ASSERT ($-les_tab) == 2*5

; KIKÉPZÉS menu: the five lessons and back to the main menu
train_menu:
        xor a
.again: ld hl,tm_def
        ld de,s_mtut
        call menu_run
        cp 0xFF
        jp z,main_menu
        cp 5
        jp z,main_menu
        ld (tut_les),a
        xor a                   ; GM_TUT
        ld (game_mode),a
        jp mission_start
tm_def:     db 6 : dw y_les0, y_les1, y_les2, y_les3, y_les4, s_mtomain

; start of a lesson (end of apply_mission, training only)
les_init:
        ld a,(tut_les)
        add a,a
        ld e,a
        ld d,0
        ld hl,les_tab
        add hl,de
        ld a,(hl)
        ld (tut_step),a
        inc hl
        ld a,(hl)
        ld (tut_end),a
        ld a,(tut_les)          ; lesson 1: only the panel tour, the others:
        or a                    ; the tours of the views
        ld a,0xFC
        jr z,.tr
        ld a,3
.tr:    ld (tr_seen),a
        ld a,8                  ; first prompt ~2 s after the start message
        ld (tut_t),a
        ld a,1
        ld (peri_up),a          ; periscope up: lesson 2 asks to lower it
        ld hl,0xFFFF
        ld (conv_wait),hl       ; the target ship only when asked for
        ld a,(tut_les)
        cp 3
        ret nz
        ; attack: at 10 m on the electric motor, slow ahead, periscope down
        xor a
        ld (peri_up),a
        ld (engine),a
        ld (sub_vz),a
        ld (sub_vz+1),a
        ld a,2
        ld (telegraph),a
        ld a,10
        ld (sub_depth+1),a
        ld a,128
        ld (ballast),a
        ret

; lesson completed: picture page, then back to the KIKÉPZÉS menu
train_done:
        xor a
        call scr_open
        ld a,D_TRAINPIC
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call pic_setup
        call pic_clear_text
        ld de,s_tutok
        ld b,19
        ld a,2
        call scr_ctext
        ld a,(tut_les)
        add a,a
        ld e,a
        ld d,0
        ld hl,tm_def+1
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,20
        ld a,1
        call scr_ctext
        ld de,y_tdone
        ld b,21
        ld a,2
        call scr_ctext
        ld de,y_tback
        ld b,23
        ld a,1
        call scr_ctext
        call scr_wait
        ld a,1
        ld (tr_back),a
        call scr_close
        jp xj_title_screen
