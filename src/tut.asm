; =====================================================================
;  tutc: the steps of the lessons (BUILD 299, out of src/train.asm).  In a
;  lesson they take the place of the menus at the start of code3 (gm_area,
;  main.asm); in every other mission src/gamc.asm does.  gam_load picks.
; =====================================================================
; from mission_tick (code2 tut_go) through yc_tut_tick, while tut_step < tut_end
        ds 9                    ; (gm_sec, gm_pr, gm_sc: never called in lessons 1..10)
        jp tt_init
        jp tt_tick
tut_tick    equ gm_area+12
tt_tick:
        ld hl,tx_block
        ld (tut_tx),hl
        call tut_cond
        jr z,.notyet
        ld hl,tut_step
        inc (hl)
        xor a
        ld (tut_t),a
        ld (tut_flag),a
        ld (rq_ok),a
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
        cp TUT_ETP
        call z,tut_etorp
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
            dw tc_tdep, tc_periu, tc_zoomx, tc_ship, tc_kil4                       ; 3 (torpedo depth here since 2026-12-16)
            dw tc_dock                                                            ; 4
            dw tc_gunf, tc_sunk, tc_air      ; 5: the plane comes once the target sinks
            dw tc_d15, tc_gone, tc_surf, tc_d15, tc_gone, tc_surf, tc_flag        ; 6: wait till the plane has gone, surface, D (Balazs 2026-12-17)
            dw tc_stat, tc_ack, tc_rep, tc_atk, tc_sunk                           ; 7: 7 = answer (radio.asm)
            dw tc_flag, tc_rp, tc_rpok                                            ; 8
            dw tc_esee, tc_kils, tc_d20p, tc_oil                                  ; 9
            ASSERT ($-tut_ctab)/2 == TUT_N
tc_ack:     ld hl,rq_ok         ; key 7 answered a radio message; the
            ld a,(hl)           ; "VETTEM" line stays a moment before the
            or a                ; next step's text
            ret z
            inc (hl)
            cp 100
            ccf
            sbc a,a
            ret
tc_rp:      call tc_60          ; repair lesson: key 6, or nothing left to
            ret nz              ; repair (pressed before the D page was read)
            ld a,(rp_on)
            or a
            ret
tc_rpok:    call tc_60
            ret nz
            ld a,(rp_on)        ; 6 pressed again stopped the work: back to
            or a                ; the step that asks for it
            jr nz,tc_60.n
tut_back:   ld hl,tut_step
            dec (hl)
            xor a
            ld (tut_t),a
            ret
tc_60:      ld hl,sec_cond      ; NZ: every section at 60 % or more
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
tc_kils:    ld a,(score_n)      ; lesson 10: sunk
            or a
            ret nz
            call tc_esub
            xor a
            ret
; the Italian submarine sunk by others, dived, or farther than 6 km: a new one
tc_esub:    ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
            ld a,(ix+SH_SINK)
            or a
            ret nz
            ld a,(ix+SH_TYPE)
            or a
            jp z,es_new
            ld a,(ix+SH_LOST)
            or a
            jp nz,es_new
            ld a,(ix+SH_DIST+1)
            cp 6144/256
            ret c
            jp es_new
tc_esee:    ld a,(score_n)      ; (sunk already)
            or a
            ret nz
            call tc_esub
            ld a,(ships+(MAX_SHIPS-2)*SH_SIZE+SH_SEEN)  ; the submarine in sight
            dec a
            sub 1
            sbc a,a
            ret
; lesson 10 (Balazs: "lássuk a torpedót a külső nézetben"): as she sinks,
; the Italian boat fires one last torpedo at us (torp.asm etorp_one)
tut_etorp:  ld hl,torps+(MAX_TORP-1)*TP_SIZE  ; the last slot (a 4th salvo
            push hl                             ; torpedo of ours has missed)
            ld (hl),1
            inc hl
            inc hl
            ex de,hl            ; DE = torpedo +2
            ld hl,ships+(MAX_SHIPS-2)*SH_SIZE+2
            ld bc,6
            ldir                ; position
            ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
            call obj_delta
            call atan2
            ld a,h
            add a,128           ; from her toward us
            pop ix
            ld (ix+8),a
            ld (ix+10),0x10     ; about 4 km run
            ld (ix+11),0x80     ; an enemy torpedo
            ret
tc_d20p:    ld ix,torps         ; lesson 10: below 20 m, and the Italian
            ld b,MAX_TORP       ; boat's torpedo has passed over us
.l:         ld a,(ix+0)
            or a
            jr z,.n
            ld a,(ix+11)        ; enemy (7), close now (6), has been close (5)
            xor 0x20
            and 0xE0
            cp 0xA0
            jp nc,tc_no
.n:         ld de,TP_SIZE
            add ix,de
            djnz .l
tc_d20:     ld a,(sub_depth+1)
            cp 20
            ccf
            sbc a,a
            ret
tc_oil:     ld a,(oil_t)        ; decoy fired and its oil has reached the
            or a                ; surface (Balazs: the lesson ended before)
            jp nz,tc_no
            ld a,(oil_used)
            or a
            ret
tc_stat:    ld a,(stat_i)       ; fleet lesson: status asked (les_init sets 0xFF)
            inc a
            ret
tc_rep:     call tc_mv          ; the target 2 km ahead; reported (key 1)
            ld a,(rep_on)
            or a
            ret
tc_atk:     call tc_mv
            ld a,(atk_sig)      ; attack signal (key 2)
            or a
            ret
tc_rud:     ld a,(rud_hold)     ; an arrow pressed (tap or hold)
            inc a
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
            cp 6                ; on the surface again: back to "flood, dive"
            jp c,tut_back
            sub 10
            cp 11
            jr nc,tc_no
            ld a,(ballast)
            sub 116
            cp 32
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
tc_fire:    ld a,(tp_fired)     ; a torpedo was fired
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
tc_radoff:  ld a,(rad_tx)       ; not transmitting (in any view: with the radar
            or a                ; opened again the step never ended, and did not
            jr z,tc_yes         ; say why, until BUILD 357)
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
tc_gone:    ld a,(tut_air)      ; the plane has come and gone for good
            ld hl,pa_st         ; (no longer only flown over: it may turn back)
            or (hl)
            sub 1
            sbc a,a             ; NZ: both 0
            ret

; step TUT_SHIP: once the target has been spawned (at the patrol-area edge,
; far away since the 64 km chart), put it north of us heading south-east:
; it crosses 2 km ahead of us (we head north-east) from left to right
tc_zoomx:   call tc_mv          ; step TUT_SHIP: the ship is already on its way
            jr tc_zoom
tc_ship:    call tc_mv
            jr tc_fire
tc_sunk:    call tut_sink       ; lessons 6, 8: somebody is sinking
            ret nz
            call tc_mv
            xor a
            ret
tc_kil4:    call tc_kill
            ret nz
            call tc_mv
            xor a
            ret
; the target to her place; again when she has got 6 km away, and the next one
; when she is gone (the step waited for her for ever, until BUILD 357)
tc_mv:      ld a,(ships+SH_TYPE)
            or a
            ld a,(tut_moved)
            jr nz,.is
            or a
            ret z
            jp tut_ship
.is:        or a
            jr z,.put
            ld a,(ships+SH_SINK)
            or a
            ret nz
            ld a,(ships+SH_DIST+1)
            cp 6144/256
            ret c
.put:       ld a,2236/256       ; (until the ships' own tick measures it)
            ld (ships+SH_DIST+1),a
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
            ld hl,3356          ; atan(707 / 2121) = 18,4 degrees
            jp pdeg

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
les_tab:    db 0,9, 9,19, 19,28, 28,33, 33,34, 34,37, 37,44, 44,49, 49,52, 52,56
            ASSERT ($-les_tab) == 2*10

; lesson start (brfl.asm li_entry)
tt_init:
        xor a
        ld (oil_sw),a           ; (the realism switches: from lesson 11 on)
        ld (dr_sw),a
        ld (bow_sw),a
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
        ld a,(tut_les)          ; lesson 1 starts stopped (telegraph steps), and
        srl a                   ; 2: she must not sail out of the radar's reach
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
        cp 5                    ; weapons lesson: the gun target comes at
        jp z,tut_ship           ; once (torpedo depth moved to lesson 4)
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
        call al_go
        ; close by, so they can join in (Balazs 2026-12-17: "mire ideérnek, én
        ; elsüllyesztem egyedül"): the U-class 1.8 km north-west on her station,
        ; Force K waiting at sea 3.2 km south-south-west instead of in harbour
        ld ix,ships+ALLY_SLOT*SH_SIZE
        ld bc,-1500
        ld de,-1000
        call .lp
        ld (ix+SH_OFFX),l
        ld (ix+SH_OFFX+1),h
        ld (ix+SH_OFFY),e
        ld (ix+SH_OFFY+1),d
        ld ix,ships+(ALLY_SLOT+1)*SH_SIZE
        ld bc,-2000
        ld de,2500
        call .lp
        ld ix,ships+(ALLY_SLOT+2)*SH_SIZE
        ld bc,-1000
        ld de,2700
        call .lp
        ld a,0xFF
        ld (stat_i),a
        ld a,1                  ; stopped: the target crosses ahead of us
        ld (telegraph),a
        ld hl,0
        ld (sub_spd),hl
        ret
; IX = unit, BC / DE = metres from us: put it there (HL / DE = x / y)
.lp:    ld hl,(sub_y)
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        push hl
        ld hl,(sub_x)
        add hl,bc
        ld (ix+3),l
        ld (ix+4),h
        pop de
        ret
.n7:    cp 8                    ; repair lesson: depth-charged (subd.asm DMG)
        jr nz,.n8
        ld a,128
        ld (mis_rec+MR_FLAGS),a
        jp al_go
.n8:    cp 9                    ; Italian submarine 2.5 km ahead on the surface:
        jr nz,tt_n9               ; no torpedoes left, keeps up for a while
es_new: ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
        ld (ix+SH_TYPE),T_ESUB
        ld (ix+SH_HP),1
        ld (ix+SH_TONS),9
        xor a
        ld (ix+SH_STATE),a
        ld (ix+SH_LOST),a
        ld (ix+SH_SEEN),a
        ld (ix+SH_DIST+1),9
        dec a
        ld (ix+SH_OFFX),a
        ld (ix+SH_OFFY),a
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
tt_n9:  cp 3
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


