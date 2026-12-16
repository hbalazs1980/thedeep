; =====================================================================
;  KIKÉPZÉS (training): lessons, steps, the lesson menu and the end page
;  (code3).  A lesson is a range of steps (les_tab); each step shows its
;  task (t_N) and, a few seconds later, a hint (u_N), by turns.  '@'+letter
;  in the texts is a game key (action 'A'+n), written with the player's own
;  key (keys.asm tut_fmt).
; =====================================================================
TUT_N   equ 53
TUT_HOME equ 32                 ; return to harbour (navigator's distance)
TUT_GUN equ 34                  ; weapons lesson: gun target, then the aircraft
TUT_AIR equ 36
TUT_JU88 equ 40                 ; aircraft lesson: a fast Ju 88 after the CANT
TUT_FLT equ 43                  ; fleet lesson: the target ship after the status report
TUT_SHIP equ 29                 ; the target ship turns up at this step (periscope up)
TUT_EXT equ 15                  ; the outside-view step (sim.asm sets tut_flag)
TUT_HLP equ 8                   ; lesson 1: H task and hint page (help.asm sets tut_flag)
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
        cp TUT_GUN
        call z,tut_ship
        cp TUT_AIR
        call z,tut_plane
        cp TUT_JU88
        call z,tut_ju88
        cp TUT_FLT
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
        ld a,(frame_cnt)        ; every 16 frames (the loop may skip the
        and 0xF0                ; frame where frame_cnt & 15 = 0: then the
        ld hl,tut_ph            ; line never changed)
        cp (hl)
        ret z
        ld (hl),a
        ld hl,tut_t
        dec (hl)
        ld a,(hl)
        and 0x07
        ret nz
        ld a,(tut_step)         ; return to harbour: every other turn the
        cp TUT_HOME             ; navigator's distance and bearing of the
        jr nz,.nd               ; harbour (Balázs)
        bit 4,(hl)
        jr nz,tut_port
.nd:    ld a,(hl)               ; task and hint by turns, so
        and 0x08                ; the line is never left empty for long
        jr .show
.show0: xor a
.show:  ld b,0
        jr z,.t
        inc b
.t:     ld a,(tut_step)
        cp TUT_SHIP+2           ; the attack: once a ship is sinking, the
        jr nz,.t1               ; line says so (t_32/u_32), not "fire again"
        call tut_sink
        ld a,TUT_N
        jr nz,.t1
        ld a,TUT_SHIP+2
.t1:    add a,a
        add a,b
        call tut_fmt            ; -> tut_buf, keys filled in
        ld de,tut_buf
        ld a,3
        jp post_msg

tut_ph: db 0
; message line "KIKÖTŐ: 12,4 KM 225°"
tut_port:
        ld hl,tut_buf
        ld de,s_port
        call ps_cp
        ld (hl),':'
        inc hl
        ld (hl),' '
        inc hl
        call port_str
        ld de,tut_buf
        ld a,3
        jp post_msg
; TAB chart (view2.asm, chart aids on): DE = px, B = py of the harbour
; mark -> its distance and bearing written just right of it
port_map:
        ld a,b
        rrca
        rrca
        rrca
        and 31
        ld b,a
        ld a,e
        add a,6
        rrca
        rrca
        rrca
        and 31
        cp 15                   ; 12 characters: keep it on the chart
        jr c,.c
        ld a,14
.c:     ld c,a
        push ix
        call at_panel
        ld hl,ps_buf
        call port_str
        ld de,ps_buf
        call pstr
        pop ix
        ret
ps_buf: ds 16
ps_deg: dw 0
; HL = buffer -> "12,4 KM 225°",0: the harbour's distance and bearing
port_str:
        push hl
        ld hl,(sub_y)           ; in 2 m units: 64 km fits in 16 bits
        srl h
        rr l
        ex de,hl
        ld hl,PORT_Y/2
        or a
        sbc hl,de               ; dy, south +
        push hl
        ld hl,(sub_x)
        srl h
        rr l
        ex de,hl
        ld hl,PORT_X/2
        or a
        sbc hl,de
        ex de,hl                ; DE = dx, east +
        pop hl
        push de
        push hl
        call atan2
        ld a,h
        call deg_from_byte
        ld (ps_deg),hl
        pop hl
        pop de
        call approx_dist        ; the same distance as dock_check
        ld de,50
        call div16              ; tenths of a km
        call utoa
        pop hl
        ld de,num_buf
        ld b,3
.i:     ld a,(de)
        inc de
        cp ' '
        jr z,.is
        ld (hl),a
        inc hl
.is:    djnz .i
        ld a,(de)
        inc de
        cp ' '
        jr nz,.u
        ld a,'0'
.u:     ld (hl),a
        inc hl
        ld a,(lang)
        or a
        ld a,','
        jr z,.c
        ld a,'.'
.c:     ld (hl),a
        inc hl
        ld a,(de)
        ld (hl),a
        inc hl
        ld de,s_km
        call ps_cp
        ld (hl),' '
        inc hl
        push hl
        ld hl,(ps_deg)
        call utoa
        pop hl
        ld de,num_buf+2
        ld b,3
.d:     ld a,(de)
        inc de
        cp ' '
        jr nz,.d1
        ld a,'0'
.d1:    ld (hl),a
        inc hl
        djnz .d
        ld (hl),FONT_DEG
        inc hl
        ld (hl),0
        ret
; copy the string DE to HL, HL ends on its 0
ps_cp:  ld a,(de)
        ld (hl),a
        or a
        ret z
        inc hl
        inc de
        jr ps_cp
; NZ when a ship is going down
tut_sink:
        push bc
        call .s
        pop bc
        ret
.s:     ld hl,ships+SH_SINK
        ld de,SH_SIZE
        ld b,MAX_SHIPS
.l:     ld a,(hl)
        or a
        ret nz
        add hl,de
        djnz .l
        ret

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
tut_ctab:   dw tc_rud, tc_slow, tc_tel, tc_stop, tc_back, tc_tel, tc_warp, tc_warp0, tc_flag                                ; lesson 0
            dw tc_look, tc_ahead, tc_bino, tc_nobino, tc_flag, tc_scale, tc_flag, tc_radar, tc_radcl, tc_radoff ; 1
            dw tc_perid, tc_elec, tc_dive, tc_hold, tc_echo, tc_deep, tc_echo0, tc_surf, tc_diesel ; 2
            dw tc_periu, tc_zoomx, tc_ship, tc_kill                                ; 3
            dw tc_dock                                                            ; 4
            dw tc_tdep, tc_gunf, tc_kill, tc_air                                  ; 5
            dw tc_d15, tc_air, tc_surf, tc_d15, tc_air                            ; 6
            dw tc_stat, tc_rep, tc_atk, tut_sink                                  ; 7
            dw tc_flag, tc_rp, tc_rpok                                            ; 8
            dw tc_esee, tc_kill, tc_d20, tc_oil                                   ; 9
            ASSERT ($-tut_ctab)/2 == TUT_N
tc_rp:      ld a,(rp_on)        ; repair lesson: key 6
            or a
            ret
tc_rpok:    ld hl,sec_cond      ; every section at 60 % or more
            ld b,6
.l:         ld a,(hl)
            cp 60
            jr c,.n
            inc hl
            djnz .l
            or 1
            ret
.n:         xor a
            ret
tc_esee:    ld a,(ships+(MAX_SHIPS-2)*SH_SIZE+SH_SEEN)  ; the submarine in sight
            dec a
            sub 1
            sbc a,a
            ret
tc_d20:     ld a,(sub_depth+1)
            cp 20
            ccf
            sbc a,a
            ret
tc_oil:     ld a,(oil_used)
            or a
            ret
tc_stat:    ld a,(stat_i)       ; fleet lesson: status asked (les_init sets 0xFF)
            inc a
            ret
tc_rep:     call tc_mv          ; the target 2 km ahead; reported (key 1)
            ld a,(rep_on)
            or a
            ret
tc_atk:     ld a,(atk_sig)      ; attack signal (key 2)
            or a
            ret
tc_rud:     ld a,(rudder)
            or a
            ret
tc_tel:     ld a,(telegraph)    ; 0 back, 1 stop, 2 slow, 3 half, 4 full
            cp 4
            jr nc,tc_yes
            jr tc_no
tc_slow:    ld a,(telegraph)
            cp 2
            jr nc,tc_yes
            jr tc_no
tc_stop:    ld a,(telegraph)
            cp 1
            jr z,tc_yes
            jr tc_no
tc_back:    ld a,(telegraph)
            or a
            jr z,tc_yes
            jr tc_no
tc_warp:    ld a,(time_scale)
            or a
            ret
tc_warp0:   ld a,(time_scale)
            or a
            jr z,tc_yes
            jr tc_no
tc_echo:    ld a,(echo_on)
            or a
            ret
tc_echo0:   ld a,(echo_on)
            or a
            jr z,tc_yes
            jr tc_no
tc_look:    ld hl,(peri_rel)
            ld a,h
            or l
            ret
tc_ahead:   ld hl,(peri_rel)
            ld a,h
            or l
            jr z,tc_yes
            jr tc_no
tc_bino:    ld a,(bino)
            or a
            ret
tc_nobino:  ld a,(bino)
            or a
            jr z,tc_yes
            jr tc_no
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
            jr z,tc_yes
            jr tc_no
tc_elec:    ld a,(engine)       ; 0 electric
            or a
            jr z,tc_yes
            jr tc_no
tc_yes: or 1
        ret
tc_no:  xor a
        ret
tc_dive:    ld a,(sub_depth+1)
            cp 12
            jr nc,tc_yes
            jr tc_no
tc_hold:    ld a,(sub_depth+1)  ; 10..20 m keel depth with the tanks near the red mark
            sub 10
            cp 11
            jr nc,tc_no
            ld a,(ballast)
            sub 116
            cp 25
            jr nc,tc_no
            jr tc_yes
tc_periu:   ld a,(peri_up)
            or a
            ret z
            ld a,(sub_depth+1)
            cp 15
            jr nc,tc_no
            cp 6
            jr nc,tc_yes
            jr tc_no
tc_zoom:    ld a,(zoom)
            or a
            ret
tc_fire:    ld a,(fired_t)      ; a torpedo was fired
            or a
            ret
tc_kill:    ld a,(score_n)      ; any ship sunk by us (the target is not always a freighter)
            or a
            ret
tc_deep:    ld a,(sub_depth+1)
            cp 40
            jr nc,tc_yes
            jr tc_no
tc_d15:     ld a,(sub_depth+1)  ; out of the aircraft's sight
            cp 15
            jr nc,tc_yes
            jr tc_no
tc_surf:    ld a,(sub_depth+1)
            cp 6
            jr c,tc_yes
            jr tc_no
tc_diesel:  ld a,(engine)
            or a
            ret
tc_radar:   ld a,(rad_hit)      ; radar on, an echo in the beam
            or a
            ret
tc_radcl:   ld a,(ext_view)     ; radar view closed
            and 2
            jr z,tc_yes
            jr tc_no
tc_radoff:  ld a,(ext_view)     ; view closed and not transmitting
            and 2
            ld b,a
            ld a,(rad_tx)
            or b
            jr z,tc_yes
            jr tc_no
tc_dock:    ld a,(docked)
            or a
            ret
tc_tdep:    ld a,(tdepth)       ; torpedo depth switched (deep)
            or a
            ret
tc_gunf:    call tc_mv          ; the target crosses ahead; a gun round fired
            ld a,(gun_ammo)
            cp 120
            sbc a,a             ; NZ: fired
            ret
tc_air:     ld a,(pa_st)        ; shot down (4) or gone over us (3)
            cp 3
            ccf
            sbc a,a             ; NZ: air_st >= 3
            ret

; step TUT_SHIP: once the target has been spawned (at the patrol-area edge,
; far away since the 64 km chart), put it north of us heading south-east:
; it crosses 2 km ahead of us (we head north-east) from left to right
tc_zoomx:   call tc_mv          ; step 28: the ship is already on its way
            jr tc_zoom
tc_ship:    call tc_mv
            jp tc_fire
tc_mv:      ld a,(tut_moved)
            or a
            ret nz
            ld a,(ships+SH_TYPE)
            or a
            ret z
            ld (tut_moved),a
            ld hl,(sub_x)
            ld de,707
            add hl,de
            ld (ships+3),hl
            ld (ships+13),hl
            ld (conv_obj+3),hl
            ld hl,(sub_y)
            ld de,-2121
            add hl,de
            ld (ships+6),hl
            ld (ships+15),hl
            ld (conv_obj+6),hl
            ld a,96             ; 135 degrees
            ld (ships+8),a
            ld (conv_head),a
            ld (cs_base),a
            ld de,m_convoy      ; the spawn message gave the old bearing
            ld a,1
            call game_msg
            ld a,' '
            call pchar
            ld hl,18            ; atan(707 / 2121)
            ld b,3
            call pnum0
            ld a,CH_DEG
            jp pchar

; target ship for the tutorial: a slow lone freighter crossing ahead
tut_ship:
        ld hl,20                ; 20 game seconds = ~10 s at X1 after the periscope is up
        ld (conv_wait),hl
        xor a
        ld (tut_moved),a
        ret
tut_moved:  db 0
; weapons lesson: ask code2's air_tick for a patrol plane (weapons.asm)
tut_plane:
        ld a,1                  ; bit 0: send one, bits 1-2: type (air.asm)
        jr tut_pl
tut_ju88:
        ld a,1+2*2
tut_pl: ld (tut_air),a
        ret


; ---------------------------------------------------------------------
; lessons: first step, end step (exclusive)
; tr_seen per lesson (bit set = tour not shown): 1 panel, 2 bridge, binoculars,
; chart, outside view, 3 hydrophone, 4 periscope, 5 none
les_seen:   db 0xFC, 0xC3, 0x7F, 0xBF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF
les_tab:    db 0,9, 9,19, 19,28, 28,32, 32,33, 33,37, 37,42, 42,46, 46,49, 49,53
            ASSERT ($-les_tab) == 2*10

; KIKÉPZÉS menu: the ten lessons (ESC: back to the main menu, said in the hint row)
train_menu:
        xor a
.again: ld hl,tm_def
        ld de,s_mtut
        call menu_run
        cp 0xFF
        jp z,main_menu
        ld (tut_les),a
        xor a                   ; GM_TUT
        ld (game_mode),a
        jp mission_start
tm_def:     db 10 : dw y_les0, y_les1, y_les2, y_les3, y_les4, y_les5, y_les6, y_les7, y_les8, y_les9 ; ESC: main menu

; briefing objective of the lesson (rows 9-10)
les_goal:
        ld a,(tut_les)
        add a,a
        ld e,a
        ld d,0
        ld hl,lg_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,9
        ld c,2
        ld a,1
        jp scr_text
lg_tab:     dw y_lg0, y_lg1, y_lg2, y_lg3, y_lg4, y_lg5, y_lg6, y_lg7, y_lg8, y_lg9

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
        ld a,(tut_les)          ; each lesson shows only its own new tours
        ld e,a
        ld d,0
        ld hl,les_seen
        add hl,de
        ld a,(hl)
        ld (tr_seen),a
        ld a,(tut_les)          ; lesson 1 starts stopped (telegraph steps)
        or a
        jr nz,.n0
        inc a
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
.n0:
        ld a,8                  ; first prompt ~2 s after the start message
        ld (tut_t),a
        ld a,1
        ld (peri_up),a          ; periscope up: lesson 2 asks to lower it
        ld hl,0xFFFF
        ld (conv_wait),hl       ; the target ship only when asked for
        ld a,(tut_les)
        cp 6                    ; hiding from aircraft: on the electric
        jr nz,.n6               ; motor, slow ahead, the plane is coming
        xor a
        ld (engine),a
        ld a,2
        ld (telegraph),a
        jp tut_plane
.n6:    cp 7                    ; fleet lesson: a friendly U-class boat and
        jr nz,.n7               ; Force K (MR_FLAGS SUBS(1) | FK | RET)
        ld a,11
        ld (mis_rec+MR_FLAGS),a
        call xc_allies_init
        ld a,0xFF
        ld (stat_i),a
        ld a,1                  ; stopped: the target crosses ahead of us
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
        ret
.n7:    cp 8                    ; repair lesson: depth-charged (subd.asm DMG)
        jr nz,.n8
        ld a,128
        ld (mis_rec+MR_FLAGS),a
        jp xc_allies_init
.n8:    cp 9                    ; Italian submarine 2.5 km ahead on the surface:
        jr nz,.n9               ; no torpedoes left, keeps up for a while
        ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
        ld (ix+SH_TYPE),T_ESUB
        ld (ix+SH_HP),1
        ld (ix+SH_TONS),9
        ld (ix+SH_OFFX),255
        ld (ix+SH_OFFY),255
        ld hl,(sub_x)
        ld de,1200
        add hl,de
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld hl,(sub_y)
        ld de,-2200
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        ld de,-8000
        add hl,de
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        ret
.n9:    cp 3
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
