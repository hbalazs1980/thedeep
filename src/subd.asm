; =====================================================================
;  subd: second in-game overlay in SEG_VB above LPT B (0x3960-0x3FFF),
;  loaded with subc (mission.asm subc_load), run only through code2 zc_hl.
;  Same rule as subc: never call post_msg / pchar / anything that maps
;  page 3 - messages go through xmsg (copies into tut_buf, then zmsg).
;  2026-12-16: key 4 torpedo salvo size, key 5 oil / debris decoy,
;  key 6 repair party at sea, the Italian submarine (T_ESUB).
; =====================================================================
OIL_N       equ 2               ; decoys per patrol (refilled in the dock)
F_ESUB      equ 32              ; mission flag: an Italian submarine (missions.py ESUB)
F_ESUB2     equ 64              ; a second one
ES_STALK    equ 5               ; SH_STATE: closing in on us submerged
X_OFS       equ x_en-x_salvo


; ---------------------------------------------------------------------
; fixed keys, every frame from sim.asm input
nf_keys:
        KEYHIT K_4
        jr z,.n4
        ld a,(salvo_n)
        inc a
        and 3
        ld (salvo_n),a
        inc a
        ld c,a
        ld de,x_salvo
        ld a,1
        call xmsg
.n4:    KEYHIT K_5
        call nz,oil_key
        KEYHIT K_6
        ret z
        ld a,(docked)
        or a
        ld de,x_repdock
        jr nz,.m1
        ld hl,rp_on
        ld a,(hl)
        xor 1
        ld (hl),a
        ld de,x_repoff
        jr z,.m1
        call rp_low
        ld de,x_repon
        jr nz,.m1
        xor a
        ld (rp_on),a
        ld de,x_repnone
.m1:    ld a,1
        jp xmsg

oil_key:
        ld a,(sub_depth+1)
        cp 15
        ld de,x_oilsurf
        jr c,.m3
        ld a,(oil_used)
        cp OIL_N
        ld de,x_oilnone
        jr nc,.m3
        inc a
        ld (oil_used),a
        ld c,a
        ld a,OIL_N
        sub c
        ld c,a
        ld a,10                 ; the oil needs a while to reach the surface
        ld (oil_t),a
        ld de,x_oil
        ld a,1
        jp xmsg
.m3:    ld a,3
        jp xmsg

; ---------------------------------------------------------------------
; once a game second (sim_tick)
nf_tick:
        ld a,(docked)
        or a
        jr z,.sea
        ld a,120                ; the dock refills the guns' rounds
        ld (gun_ammo),a
        ld hl,MG_RNDS
        ld (mg_rnd),hl
        xor a
        ld (oil_used),a
        ld (oil_t),a
        ld (rp_on),a
        ret
.sea:   ld a,(oil_t)
        or a
        jr z,.rp
        dec a
        ld (oil_t),a
        call z,oil_res
.rp:    ld a,(rp_on)
        or a
        ret z
; repair party: the worst section under 60 % gains 1 % every 2 game
; minutes; hammering is heard, so it pauses with a hunter within 5 km
rp_tick:
        call hunt_near
        ld hl,rp_p
        jr nc,.go
        ld a,(hl)
        or a
        ret nz
        inc (hl)
        ld de,x_repp
        ld a,3
        jp xmsg
.go:    ld (hl),0
        ld hl,rp_acc
        inc (hl)
        ld a,(cr_rp)            ; 120 s, less with a good crew (mex.asm)
        dec a
        cp (hl)
        ret nc
        ld (hl),0
        call rp_low
        jr z,.done
        inc (hl)
        jp dmg_recalc
.done:  xor a
        ld (rp_on),a
        ld de,x_repdone
        ld a,3
        jp xmsg
; HL = the worst section under 60 %, NZ; Z when none
rp_low: ld hl,sec_cond
        ld b,6
        ld c,60
        ld de,0
.l:     ld a,(hl)
        cp c
        jr nc,.n
        ld c,a
        ld e,l
        ld d,h
.n:     inc hl
        djnz .l
        ex de,hl
        ld a,h
        or l
        ret

; carry if an escort hunts us within 5 km (preserves nothing)
hunt_near:
        ld ix,ships
        ld b,CONV_SLOTS
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.n
        ld a,(ix+SH_DIST+1)
        cp 5000/256
        ret c
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        or a
        ret

; the oil and debris reach the surface: hunting escorts within 4 km may
; take it for a kill (easy 3/4, normal 1/2, hard 1/3) and go deaf
oil_res:
        ld ix,ships
        ld bc,CONV_SLOTS*256    ; C = hunters seen, then fooled in E
        ld e,0
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.n
        ld a,(ix+SH_DIST+1)
        cp 4000/256
        jr nc,.n
        inc c
        push bc
        ld a,(difficulty)
        ld c,192
        or a
        jr z,.ch
        ld c,128
        dec a
        jr z,.ch
        ld c,85
.ch:    call rnd
        cp c
        pop bc
        jr nc,.n
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_LOST),190     ; deaf for about 6 game minutes
        inc e
.n:     push de
        ld de,SH_SIZE
        add ix,de
        pop de
        djnz .l
        ld a,c
        or a
        ret z                   ; nobody hunting: the oil drifts away
        ld a,e
        or a
        ld de,x_oilno
        ld a,2
        jr z,.m
        ld de,x_oilok
        ld a,3
.m:     jp xmsg

; ---------------------------------------------------------------------
;  Italian submarine (T_ESUB).  Fields: SH_LOST 1 = submerged, SH_DROPS
;  torpedoes left, SH_PING 1 = contact reported, SH_OFFX fire cool-down,
;  SH_OFFY dive cycle, SH_TIMER stalk time left, SH_TX/TY waypoint.
;  It patrols surfaced at night and alternates by day; it dives and
;  closes in when it sees or hears us, and fires two torpedoes from
;  2.5 km if our keel is above 15 m.  It cannot see us deep.
; ---------------------------------------------------------------------
; torpedo analysis: IX = torpedo leaving the tube -> a new record
th_fire3:
        ld hl,th_n
        ld a,(hl)
        inc (hl)
        or a
        jr nz,.n
        ld (th_h),a             ; the first of the mission
.n:     and TH_MAX-1
        ld e,a
        add a,a
        add a,a
        add a,e                 ; * TH_SZ
        ld (ix+1),a
        call th_ptr
        ld (hl),0xFF            ; TH_PASS: no ship near
        ld b,TH_SZ-1
.z:     inc hl
        ld (hl),0
        djnz .z
        ld hl,car_log+1
; career totals: 11-bit counters in bit 4 of the tons' high byte of the log
; entries 0..10 (torpedoes) and 11..21 (hits); tons need 12 bits only
th_car: ld a,(game_mode)
        cp GM_CAREER
        ret nz
        ld de,4
        ld b,11
.l:     ld a,(hl)
        xor 0x10
        ld (hl),a
        and 0x10
        ret nz
        add hl,de
        djnz .l
        ret
; it struck ship IY
th_hit3:
        ld c,TO_DUD<<4
        bit 0,(ix+11)
        jr nz,th_set
        ld hl,th_h
        inc (hl)
        ld hl,car_log+1+11*4
        call th_car
        ld c,TO_HIT<<4
        ld a,(iy+SH_STATE)
        cp ST_SINK
        jr nz,th_set
        ld c,TO_SUNK<<4
; C = what became of it
th_set: call th_ptr
        inc hl
        ld a,(hl)
        or c
        ld (hl),a
        ret
es_way: call es_rnd
        ld (ix+SH_TX),e
        ld (ix+SH_TX+1),d
        call es_rnd
        ld (ix+SH_TY),e
        ld (ix+SH_TY+1),d
        ret
; DE = random 8..56 km
es_rnd: call rnd
        ld e,a
        call rnd
        and 0xBF
        add a,0x20
        ld d,a
        ret

; IX = Italian submarine, once a game second (after ship_seen_check)
es_tick3:
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ret z
        ld a,(ix+SH_LOST)       ; submerged: heard only within 2.5 km
        or a
        jr z,.vis
        ld (ix+SH_SEEN),0
        ld a,(ix+SH_DIST+1)
        cp 2500/256
        jr nc,.vis
        ld (ix+SH_SEEN),2
.vis:   ; contact report, once per contact
        ld a,(ix+SH_SEEN)
        or a
        jr z,.nr
        ld a,(ix+SH_PING)
        or a
        jr nz,.rp
        inc (ix+SH_PING)
        ld a,(ix+SH_BRG+1)
        call deg_from_byte
        ld de,x_eshear
        ld a,(ix+SH_SEEN)
        dec a
        jr nz,.hr
        ld de,x_essee
.hr:    ld a,1
        call xmsg
        jr .rp
.nr:    ld a,(ix+SH_DIST+1)
        cp 9000/256
        jr c,.rp
        ld (ix+SH_PING),0
.rp:    ld a,(clk_sec)
        add a,ixl
        and 3
        jr z,.think
        ld a,(ix+SH_THEAD)
        call turn_toward
        jp ship_move
.think: ld a,(ix+SH_OFFX)
        or a
        jr z,.cd
        dec (ix+SH_OFFX)
.cd:    call es_det
        sbc a,a
        ld (es_d),a
        ld a,(ix+SH_STATE)
        cp ES_STALK
        jr z,.stalk
        ; ---- patrol ----
        ld a,(es_d)
        or a
        jr z,.pat
        ld a,(ix+SH_OFFX)       ; just fired: keeps away for a while
        or a
        jr nz,.pat
        ld (ix+SH_STATE),ES_STALK
        ld (ix+SH_LOST),1
        ld (ix+SH_TIMER),60
.pat:   call tgt_delta
        push de
        push hl
        call approx_dist
        ld a,h
        cp 1000/256
        pop hl
        pop de
        jr nc,.go
        call es_way
        jr .spd
.go:    call atan2
        ld (ix+SH_THEAD),h
        ; dive cycle: surfaced at night, by day 15 min up, 25 min down
        ld a,(ix+SH_TIMER)      ; every 4th think
        inc a
        ld (ix+SH_TIMER),a
        and 3
        jr nz,.spd
        dec (ix+SH_OFFY)
        jr nz,.spd
        call is_night
        ld a,0
        ld c,56
        jr c,.up
        ld a,(ix+SH_LOST)
        xor 1
        ld c,56
        jr z,.up
        ld c,94
.up:    ld (ix+SH_LOST),a
        ld (ix+SH_OFFY),c
.spd:   ld hl,0x0A00            ; 10 kn on the diesels, 4 kn submerged
        ld a,(ix+SH_LOST)
        or a
        jr z,.sp
        ld hl,0x0400
.sp:    call speed_toward
        jp ship_move
        ; ---- stalking ----
.stalk: ld a,(es_d)
        or a
        jr z,.lost
        ld (ix+SH_TIMER),60
        call obj_delta          ; head for us
        call es_neg
        call atan2
        ld (ix+SH_THEAD),h
        ld a,(ix+SH_DIST+1)
        cp 2500/256
        jr nc,.fast
        ld a,(sub_depth+1)
        cp 15
        jr nc,.fast
        ld a,(ix+SH_OFFX)
        or a
        jr nz,.fast
        ld a,(ix+SH_DROPS)
        or a
        jr z,.fast
        call es_fire
        ld (ix+SH_OFFX),75      ; about 5 minutes
        ld (ix+SH_STATE),ST_CRUISE
        ld a,(ix+SH_THEAD)
        add a,100
        ld (ix+SH_THEAD),a
        jr .fast
.lost:  dec (ix+SH_TIMER)
        jr nz,.fast
        ld (ix+SH_STATE),ST_CRUISE
.fast:  ld hl,0x0700            ; 7 kn submerged
        jr .sp
; DE, HL = -DE, -HL (obj_delta gives ship - us)
es_neg: xor a
        sub e
        ld e,a
        sbc a,a
        sub d
        ld d,a
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret

; carry if the submarine detects us: our boat surfaced within half the
; visual range, the periscope up within 1.2 km, or our screws (6+ kn) within 2 km
es_det: ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ex de,hl
        ld a,(sub_depth+1)
        cp 6
        jr nc,.pr
        ld hl,(cur_vis)
        srl h
        rr l
        jr .t
.pr:    cp 15
        jr nc,.hy
        ld a,(peri_up)
        or a
        jr z,.hy
        ld hl,1200
        jr .t
.hy:    ld a,(sub_spd+1)
        cp 6
        jr c,.no
        cp 0x80
        jr nc,.no
        ld hl,2000
.t:     or a
        sbc hl,de               ; carry when out of range
        ccf
        ret
.no:    or a
        ret

; two torpedoes aimed ahead of us (lead = our run in the torpedo's time)
es_fire:
        dec (ix+SH_DROPS)
        ld hl,sub_obj
        ld de,es_obj
        ld bc,8
        ldir
        ld l,(ix+SH_DIST)       ; lead = dist * speed / 43 (45 kn torpedo)
        ld h,(ix+SH_DIST+1)
        ld b,6
.sh:    srl h
        rr l
        djnz .sh
        ld a,(sub_spd+1)
        cp 0x80
        jr c,.s
        xor a
.s:     ld e,l
        ld d,h
        ld b,a
        ld hl,0
        or a
        jr z,.lz
.ml:    add hl,de
        djnz .ml
.lz:    ld e,l                  ; x 1.5
        ld d,h
        srl d
        rr e
        add hl,de               ; HL = lead (m)
        push ix
        ld ix,es_obj
.mv:    ld de,200               ; move_obj takes 8.8 metres: 200 m steps
        or a
        sbc hl,de
        jr c,.rest
        push hl
        ld hl,200*256
        ld a,(sub_head+1)
        call move_obj
        pop hl
        jr .mv
.rest:  add hl,de
        ld h,l
        ld l,0
        ld a,(sub_head+1)
        call move_obj
        pop ix
        ld hl,(es_obj+3)
        ld e,(ix+3)
        ld d,(ix+4)
        call dsub
        push hl
        ld hl,(es_obj+6)
        ld e,(ix+6)
        ld d,(ix+7)
        call dsub
        pop de
        call atan2
        ld a,h                  ; the first on the aim, the second 1.4 deg off
        call .tp
        ld a,h
        inc a
        call .tp
        ; the hydrophone hears the torpedoes: warn with the boat's bearing
        xor a
        ld (time_scale),a
        ld a,FX_BEEP
        ld b,PAN_C
        call snd_play
        ld a,(ix+SH_BRG+1)
        call deg_from_byte
        ld de,x_etorp
        ld a,2
        jp xmsg
; A = heading: one torpedo from the submarine
.tp:    push hl
        ld iy,torps
        ld b,MAX_TORP
        ld de,TP_SIZE
.f:     ld c,a
        ld a,(iy+0)
        or a
        ld a,c
        jr z,.slot
        add iy,de
        djnz .f
        pop hl
        ret
.slot:  ld (iy+0),1
        ld (iy+8),a
        ld a,(ix+2)
        ld (iy+2),a
        ld a,(ix+3)
        ld (iy+3),a
        ld a,(ix+4)
        ld (iy+4),a
        ld a,(ix+5)
        ld (iy+5),a
        ld a,(ix+6)
        ld (iy+6),a
        ld a,(ix+7)
        ld (iy+7),a
        ld e,(ix+SH_DIST)       ; runs on 600 m past us, then the
        ld d,(ix+SH_DIST+1)     ; hydrophone tells it has missed
        ld hl,600
        add hl,de
        ld (iy+9),l
        ld (iy+10),h
        ld (iy+11),0x80
        pop hl
        ret
es_obj: ds 8
es_d:   db 0

; enemy torpedo hit us / ran out (code2 etorp_one)
et_hit3:
        call rnd                ; bow, tower, battery or engine room
        and 3
        ld c,a
        ld a,40
        call add_damage_z
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        ld a,40
        ld (shake),a
        ld de,x_ehit
        ld a,2
        jp xmsg
et_pass3:
        ld de,x_epass
        ld a,3
        jp xmsg

; ---------------------------------------------------------------------
; friendly units' helpers (moved here from subc.asm for room)
; back to Malta; Force K waits there again, submarines leave the area
go_home:
        ld hl,PORT_X+800
        ld de,PORT_Y-400
        call set_tgt
        call steer_tgt
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        ld hl,0x0900
        jr z,.s
        ld hl,0x1800
.s:     call speed_toward
        call ship_move
        call tgt_dist
        ld de,1200
        or a
        sbc hl,de
        ret nc
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jr nz,.fk
        ld (ix+SH_TYPE),0       ; leaves the area
        ret
.fk:    xor a
        ld (fk_out),a
        ld (ix+SH_STATE),AS_WAIT
        ld a,(ix+SH_GUN)
        cp (ix+SH_HP)
        ret c
        ld (ix+SH_TYPE),0       ; badly damaged: stays in dock for repairs
        ret

; ---------------------------------------------------------------------
; helpers
; HL = x, DE = y -> target of IX
set_tgt:
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld (ix+SH_TY),e
        ld (ix+SH_TY+1),d
        ret
; HL = distance from IX to its target
tgt_dist:
        call tgt_delta
        jp approx_dist
; turn toward the target
steer_tgt:
        call tgt_delta
        call atan2
        ld a,h
        ld (ix+SH_THEAD),a
        jp turn_toward
; HL = distance from IX to the convoy centre
d_conv:
        ld hl,(conv_obj+3)
        ld e,(ix+3)
        ld d,(ix+4)
        call dsub
        push hl
        ld hl,(conv_obj+6)
        ld e,(ix+6)
        ld d,(ix+7)
        call dsub
        pop de
        jp approx_dist
; NZ if any convoy ship is afloat
conv_alive:
        push ix
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.l:     ld a,(ix+SH_TYPE)
        or a
        jr nz,.y
        add ix,de
        djnz .l
        pop ix
        xor a
        ret
.y:     pop ix
        or 1
        ret
; IY = distance helper: HL = |IY - IX|
d_iy:
        ld l,(iy+3)
        ld h,(iy+4)
        ld e,(ix+3)
        ld d,(ix+4)
        call dsub
        push hl
        ld l,(iy+6)
        ld h,(iy+7)
        ld e,(ix+6)
        ld d,(ix+7)
        call dsub
        pop de
        jp approx_dist
; nearest afloat convoy ship (A = 0: any, TF_ESCORT: escorts only) -> IY, al_d, carry
near_conv:
        ld (al_f),a
        ld hl,0xFFFF
        ld (al_d),hl
        ld iy,ships
        ld b,CONV_SLOTS
        ld hl,0
        ld (al_p),hl
.l:     push bc
        ld a,(iy+SH_TYPE)
        or a
        jr z,.n
        ld a,(iy+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld a,(al_f)
        or a
        jr z,.ok
        push ix
        push iy
        pop ix
        call ty_flag
        pop ix
        jr z,.n
.ok:    call d_iy
        ld de,(al_d)
        or a
        sbc hl,de
        jr nc,.n
        add hl,de
        ld (al_d),hl
        ld (al_p),iy
.n:     ld de,SH_SIZE
        add iy,de
        pop bc
        djnz .l
        ld iy,(al_p)
        push iy
        pop hl
        ld a,h
        or l
        ret z
        scf
        ret
nearest_enemy:
        xor a
        jr near_conv
nearest_escort:
        ld a,TF_ESCORT
        jr near_conv
; carry if an escort hunting within 700 m of IX (it is dropping charges on us)
hunted_near:
        call nearest_escort
        ret nc
        ld a,(iy+SH_STATE)
        cp ST_HUNT
        jr nz,.no
        ld hl,(al_d)
        ld de,700
        or a
        sbc hl,de
        ret                     ; carry when closer
.no:    or a
        ret
; random afloat merchant -> IY, carry
pick_merchant:
        call rnd
        and 7
        ld b,a
        inc b
        ld c,CONV_SLOTS*2
        ld iy,ships
.l:     ld a,(iy+SH_TYPE)
        or a
        jr z,.n
        cp T_DESTROYER
        jr nc,.n
        ld a,(iy+SH_STATE)
        cp ST_SINK
        jr z,.n
        dec b
        scf
        ret z
.n:     ld de,SH_SIZE
        add iy,de
        push iy
        pop hl
        ld de,ships+CONV_SLOTS*SH_SIZE
        or a
        sbc hl,de
        jr c,.w
        ld iy,ships
.w:     dec c
        jr nz,.l
        or a
        ret
; E * D -> HL
mul8x8:
        ld a,d
        ld d,0
        jp mul16x8
; four torpedoes at the convoy: each hits a random merchant with 35%
salvo_result:
        xor a
        ld (al_hits),a
        ld b,4
.t:     push bc
        call rnd
        cp 90
        jr nc,.n
        call pick_merchant
        jr nc,.n
        ld hl,al_hits
        inc (hl)
        dec (iy+SH_HP)
        jr nz,.n
        ld (iy+SH_STATE),ST_SINK
        ld (iy+SH_SINK),0
        ld (iy+SH_LOST),0xA5
.n:     pop bc
        djnz .t
        ; the nearest escort counter-attacks the friendly boat
        call nearest_escort
        jr nc,.ne
        ld (iy+SH_STATE),ST_HUNT
        ld (iy+SH_TIMER),0
        ld (iy+SH_LOST),0
        ld l,(ix+3)
        ld h,(ix+4)
        ld (iy+SH_TX),l
        ld (iy+SH_TX+1),h
        ld l,(ix+6)
        ld h,(ix+7)
        ld (iy+SH_TY),l
        ld (iy+SH_TY+1),h
.ne:    ; distant explosions
        ld a,(al_hits)
        or a
        ld a,RM_MISS
        jr z,.m
        push ix
        call pan_of_ship
        pop ix
        ld a,FX_BOOM
        call snd_play
        ld a,RM_HIT
.m:     jp radio_msg

