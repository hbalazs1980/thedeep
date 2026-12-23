; =====================================================================
;  KIKÉPZÉS (training): lessons, steps, the lesson menu and the end page
;  (code3).  A lesson is a range of steps (les_tab); each step shows its
;  task (t_N) and, a few seconds later, a hint (u_N), by turns.  '@'+letter
;  in the texts is a game key (action 'A'+n), written with the player's own
;  key (keys.asm tut_fmt).
; =====================================================================
TUT_N   equ 56
TUT_HOME equ 33                 ; return to harbour (navigator's distance)
TUT_GUN equ 34                  ; weapons lesson: gun target, then the aircraft
TUT_AIR equ 36
TUT_JU88 equ 40                 ; aircraft lesson: a fast Ju 88 after the CANT
TUT_ETP equ 54                  ; lesson 10: the sinking boat's last torpedo
TUT_FLT equ 46                  ; fleet lesson: the target ship after the status report
TUT_SHIP equ 30                 ; the target ship turns up at this step (periscope up)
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
; bridge / binoculars label row (lbl.asm, not in the title demo), CHART
; CONTACTS on: columns 23..39 = "D:12,4 KM 225° X1" (Balázs 2026-12-20:
; "D: ..." short, so X1 / X4 stays, moved to columns 38..39)
; -> NZ: done; Z: lbl.asm draws X1 / X4 at column 33
; T: time warp one step up (X32 -> X1 again), ERASE: one step down
; (Balázs 2026-12-19); from X1 it goes round to X32 (2026-12-22) -> C: changed (sim.asm shows it on the panel); code3 (sim.asm calls it with yc_hl, flags kept)
ts_keys:
        ld hl,time_scale
        KEYHIT K_ERASE
        jr nz,.dn
        KEYHIT K_T
        ret z
        ld a,(hl)
        inc a
        cp 5
        jr c,.st
        xor a
.st:    ld (hl),a
        scf                     ; C: changed (KEYHIT's AND / OR A clear it)
        ret
.dn:    ld a,(hl)
        dec a
        jp p,.st
        ld a,4                  ; X1: round to X32, like T from X32 to X1
        jr .st                  ; (Balázs 2026-12-22)

; outside view (view2.asm render_ext, before our hull, through yc_hl): a ship within
; 160 m is a dark hull at the surface, 80 m long (3 px/m like our boat),
; 3 m above and 5 m below the water (the bottom 56 m long), where it is along our hull (our bow
; is to the right) (Balázs 2026-12-21: "felettünk ment el egy hajó. Ez
; legyen látható oldalnézetben.")
ext_ships:
        ld a,(ext_ys)
        cp VIEW_H-15
        ret nc                  ; the surface is not in the picture
        ld (.ys+1),a
        ld a,(sub_depth+1)      ; true scale (3 rows per metre both ways); shallower
        sub 14                  ; than 14 m only a ship within 45 m, which is one
        sbc a,a                 ; that rams us (ships.asm ship_ram): a ship beside
        and 45-160              ; us must not seem to touch our tower
        add a,160
        ld (.c+1),a
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        or a
        jr nz,.n
        ld a,(ix+SH_DIST)
.c:     cp 160
        jr nc,.n
        ld a,(sub_head+1)
        ld c,a
        ld a,(ix+SH_BRG+1)
        sub c
        call cos_a              ; (sin_a uses HL)
        ld l,(ix+SH_DIST)
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; 3 px per metre
        call mulsin             ; HL = px along our hull (signed)
        ld de,160
        add hl,de
        ld (.cx+1),hl           ; the ship's centre column
        ld hl,ext_shp
.r:     ld a,(hl)               ; first row (from the surface), 0x80 = end
        cp 0x80
        jr z,.n
.ys:    add a,0                 ; rows above 0 wrap to >= 200: hline skips them
        ld b,a
        inc hl
        ld c,(hl)               ; rows
        inc hl
        ld a,(hl)               ; x0 from the centre (signed)
        inc hl
        push hl
        ld l,a
        add a,a
        sbc a,a
        ld h,a
.cx:    ld de,0
        add hl,de
        ex de,hl                ; DE = x0
        pop hl
        ld a,(hl)               ; width
        inc hl
        push hl
        ld l,a
        ld h,0
        add hl,de               ; HL = x1 (hline clips both)
        ld a,1
        call fill_box
        pop hl
        jr .r
.n:     pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ret
; side profile of a freighter, 80 m = 240 px, 3 rows per metre, bow to the right:
; first row from the surface, rows, x0 from the centre, width (Balazs 2026-12-21:
; "lehetne részletesebb, mert most 2 db téglalapból áll")
ext_shp:
        db -9, 9, -116, 230     ; hull above the water (3 m freeboard)
        db -14, 5, 84, 36       ; forecastle, the stem rises
        db -13, 4, -120, 30     ; poop
        db 0, 9, -116, 228      ; hull under the water
        db 9, 6, -96, 200       ; bottom: the keel at 5 m, bow and stern cut away
        db 3, 10, -122, 8       ; rudder
        db -21, 12, -26, 50     ; bridge house
        db -27, 6, -14, 30      ; wheelhouse
        db -42, 21, -24, 11     ; funnel, on the bridge house
        db -57, 48, 56, 3       ; foremast, down to the deck
        db -54, 45, -78, 3      ; mainmast, down to the deck
        db -17, 8, 84-58, 2     ; cargo king posts by the hatches (no yards:
        db -17, 8, -54, 2       ; Balazs: "mintha 2 feszület lenne")
        db 0x80

port_lbl:
        ld a,(sub_depth+1)
        cp 6
        jr nc,.no               ; periscope / hydrophone
        ld a,(gs_on)            ; gun sight: its range is in that place
        dec a                   ; (Balázs saw "D2050 MKM", 2026-12-21)
        jr z,.no
        ld a,(aid_map)
        or a
        ret z
        ld hl,pl_z              ; the text: every 8th loop or on a zoom change
        ld a,(zoom)             ; (atan2, divisions: 8% of a calm picture)
        cp (hl)
        ld (hl),a
        jr nz,.mk
        ld a,(loop_cnt)
        and 7
        jr z,.mk
        ld a,(lbl_on)           ; see-through labels are drawn every time
        dec a
        jr nz,.dr
        ld hl,pl_n              ; both view buffers have it already
        cp (hl)
        jr z,.ok
        dec (hl)
        jr .dr
.mk:    ld a,1
        ld (pl_n),a
        ld hl,ps_buf
        ld (hl),'D'
        inc hl
        ld (hl),':'
        inc hl
        push ix
        call port_str           ; HL ends on its 0
        pop ix
.pd:    ld a,l                  ; spaces up to 15 characters
        cp low (ps_buf+15)
        jr z,.pe
        ld (hl),' '
        inc hl
        jr .pd
.pe:    ld (hl),'X'
        inc hl
        ld a,(zoom)
        or a
        ld a,'1'
        jr z,.z
        ld a,'4'
.z:     ld (hl),a
        inc hl
        ld (hl),0
.dr:    ld b,12
        ld c,23
        call at_rowcol
        ld de,ps_buf
        call pstr
.ok:    or 1
        ret
.no:    ld a,0xFF               ; written again when it is back
        ld (pl_z),a
        inc a
        ret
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
        ld de,500               ; under 1 km: metres (Balazs)
        push hl
        or a
        sbc hl,de
        pop hl
        jr nc,.km
        add hl,hl
        call utoa
        pop hl
        ld de,num_buf
        ld b,5
.mi:    ld a,(de)
        inc de
        cp ' '
        jr z,.ms
        ld (hl),a
        inc hl
.ms:    djnz .mi
        ld de,ps_m
        jr .un
.km:    ld de,50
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
.un:    call ps_cp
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
ps_m:   db " M",0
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
            dw tc_tdep, tc_periu, tc_zoomx, tc_ship, tc_kill                       ; 3 (torpedo depth here since 2026-12-16)
            dw tc_dock                                                            ; 4
            dw tc_gunf, tut_sink, tc_air      ; 5: the plane comes once the target sinks
            dw tc_d15, tc_gone, tc_surf, tc_d15, tc_gone, tc_surf, tc_flag        ; 6: wait till the plane has gone, surface, D (Balazs 2026-12-17)
            dw tc_stat, tc_ack, tc_rep, tc_atk, tut_sink                          ; 7: 7 = answer (radio.asm)
            dw tc_flag, tc_rp, tc_rpok                                            ; 8
            dw tc_esee, tc_kill, tc_d20p, tc_oil                                  ; 9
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
tc_atk:     ld a,(atk_sig)      ; attack signal (key 2)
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
les_tab:    db 0,9, 9,19, 19,28, 28,33, 33,34, 34,37, 37,44, 44,49, 49,52, 52,56
            ASSERT ($-les_tab) == 2*10

; KIKÉPZÉS menu, lesson goal, lesson-end page: their code and texts are the
; DAT overlay txm_hu / txm_en (src/trainm.asm + texts) over tx_block, loaded
; only while they show (2026-12-17: code3 room for the two-way radio)
train_menu:
        xor a
.ent:   push af
        call txm_load
        pop af
        call tm_menu            ; A = lesson, or 0xFF: back
        push af
        call tx_load            ; the game texts back
        pop af
        cp 10
        jp nc,main_menu
        ld (tut_les),a
        xor a                   ; GM_TUT
        ld (game_mode),a
        jp mission_start
les_goal:                       ; briefing objective of the lesson (rows 9-10)
        call txm_load
        call tm_goal
        jp tx_load
train_done:                     ; lesson completed: picture page, then KIKÉPZÉS
        call txm_load
        call tm_done
        ld a,1
        ld (tr_back),a
        call tx_load
        jp xj_title_screen
txm_load:
        ld a,(seg_y)
        ld b,a
        ld a,(lang)
        add a,D_TXM_HU
        ld hl,WIN+(tx_block-0x8000)
        jp dat_load
        ASSERT D_TXM_EN == D_TXM_HU+1
; new torpedo's flags in C (torp.asm fire via yc_hl; code3 since BUILD 221, page 0/1 is full;
; torp.asm rolls the dud bit first and passes B = 4 + 4 * difficulty:
; easy ~1.6%, normal ~3%, hard ~4.7%, Balázs 2026-12-19)
; bit0 dud (10%), bit1 erratic (B/256, + 3% per sea state if shallow,
; + up to 10% with the torpedo room wrecked), bit2 deep
tp_flags:                       ; C = bit0 (dud) on entry
        ld a,(tdepth)           ; B = base chance (difficulty)
        or a
        jr z,.sh
        set 2,c
        jr .er
.sh:    ld a,(sea_state)
        add a,a
        add a,a
        add a,a
        add a,b
        ld b,a
.er:    ld a,100                ; damaged torpedo room (bow section):
        ld hl,sec_cond          ; + (100 - cond) / 4, up to ~10% more
        sub (hl)                ; (Balázs, 2026-12-19)
        jr c,.e0
        srl a
        srl a
        add a,b
        ld b,a
.e0:    call rnd
        cp b
        jr nc,.ne
        set 1,c
.ne:    ret

ps_buf: ds 19
