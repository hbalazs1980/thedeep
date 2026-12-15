; =====================================================================
;  friendly units: U-class submarines of the 10th Flotilla and Force K
;  (cruiser + destroyer from Malta), radio traffic between them.
;  Page 2 extension.  Ally slots: ALLY_SLOT..MAX_SHIPS-1 of ships.
; =====================================================================
; ally states (ST_SINK = 2 is the common "sinking" state)
AS_WAIT     equ 0           ; sub: patrol line; Force K: in harbour
AS_GO       equ 1           ; sub: shadowing; Force K: at sea toward the convoy
AS_ATTACK   equ 3           ; sub: attacking; Force K: gun action
AS_HOME     equ 4           ; returning to Malta

; radio message codes
RM_CONTACT  equ 1
RM_ATTACK   equ 2
RM_HIT      equ 3
RM_MISS     equ 4
RM_LOST     equ 5
RM_SORTIE   equ 6
RM_ENGAGE   equ 7
RM_DAMAGED  equ 8
RM_STATUS   equ 9

; mission flags: bit 0 return, bits 1-2 friendly submarines, bit 3 Force K
MF_SUBS     equ 0x06
MF_FORCEK   equ 0x08

; ---------------------------------------------------------------------
; place the friendly units of the mission (ships already cleared)
allies_init:
        xor a
        ld (fk_eng),a
        ld (fk_out),a
        ld a,(game_mode)
        cp GM_CAREER
        ret nz
        ld ix,ships+ALLY_SLOT*SH_SIZE
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS
        rrca
        jr z,.fk
        ld b,a
        ld c,0                  ; index on the patrol line
.sl:    push bc
        ld a,T_ALLYSUB
        ld (ix+SH_TYPE),a
        ld a,TY_HP
        call ty_get
        ld (ix+SH_HP),a
        ld (ix+SH_STATE),AS_WAIT
        ld (ix+SH_DROPS),8      ; torpedoes on board
        ld a,c
        ld (ix+SH_TONS),a       ; name index
        ; patrol line across the convoy route, 7 km apart, centred on the map
        ld a,c
        ld l,a
        ld h,0
        ld de,7000
        call mul_hl_de
        ld de,9000
        add hl,de               ; across: 9000, 16000, 23000
        ex de,hl
        ld hl,16000             ; along: middle of the area
        ld a,(mis_rec+MR_CDIR)
        cp 2
        jr c,.ew
        ex de,hl                ; N-S route: line runs west-east
.ew:    ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld (ix+SH_OFFX),l
        ld (ix+SH_OFFX+1),h
        ld (ix+SH_OFFY),e
        ld (ix+SH_OFFY+1),d
        call rnd
        ld (ix+SH_HEAD),a
        ld (ix+SH_THEAD),a
        ld (ix+SH_PING),a
        ld de,SH_SIZE
        add ix,de
        pop bc
        inc c
        djnz .sl
.fk:    ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        ret z
        ; Force K: a light cruiser and a destroyer waiting in Grand Harbour
        ld a,T_CRUISER
        ld c,3
        call .fku
        ld a,T_ALLYDD
        ld c,4
.fku:   ld (ix+SH_TYPE),a
        ld a,c
        ld (ix+SH_TONS),a
        ld a,TY_HP
        call ty_get
        ld (ix+SH_HP),a
        ld (ix+SH_STATE),AS_WAIT
        ld hl,PORT_X+600
        ld a,c
        cp 4
        jr nz,.fx
        ld hl,PORT_X+1100
.fx:    ld (ix+3),l
        ld (ix+4),h
        ld hl,PORT_Y-300
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+SH_HEAD),64
        ld (ix+SH_THEAD),64
        ld de,SH_SIZE
        add ix,de
        ret

; ---------------------------------------------------------------------
; IX = friendly ship, once per game second (after ship_seen_check)
ally_tick:
        ; decisions every 4th second (staggered by unit), steering and
        ; movement in between: the friendly units cost little CPU time
        ld a,(clk_sec)
        add a,(ix+SH_TONS)
        and 3
        jr z,.think
        ld a,(ix+SH_THEAD)
        call turn_toward
        jp ship_move
.think: ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jp nz,fk_tick
; ---- submarine ----
sub_ally:
        ; escorts hunting close by: the boat may be lost
        ld a,(ix+SH_STATE)
        cp AS_HOME
        jr z,.safe
        call hunted_near
        jr nc,.safe
        call rnd
        cp 12                   ; about 3/256 per second
        jr nc,.safe
        ld (ix+SH_STATE),ST_SINK
        ld (ix+SH_SINK),0
        ld a,RM_LOST
        jp radio_msg
.safe:  ld a,(ix+SH_STATE)
        cp AS_GO
        jp z,.shadow
        cp AS_ATTACK
        jp z,.attack
        cp AS_HOME
        jp z,go_home
        ; ---- patrol line: slow, back and forth ----
        ld hl,0x0300
        call speed_toward
        ld a,(clk_min)
        and 15
        jr nz,.pt
        ld a,(clk_sec)
        cp 4
        jr nc,.pt
        ld a,(ix+SH_HEAD)
        add a,128
        ld (ix+SH_THEAD),a
.pt:    ld a,(ix+SH_THEAD)
        call turn_toward
        call ship_move
        ; convoy in sight?
        call conv_alive
        ret z
        call d_conv
        ld de,8000
        or a
        sbc hl,de
        jr nc,.rep
        ; sighted: report it
        ld hl,(conv_obj+3)
        ld (rep_x),hl
        ld hl,(conv_obj+6)
        ld (rep_y),hl
        ld a,1
        ld (rep_on),a
        ld (ix+SH_STATE),AS_GO
        ld (ix+SH_TIMER),0
        ld (ix+SH_PING),30      ; minutes until it attacks on its own
        ld a,RM_CONTACT
        jp radio_msg
.rep:   ; someone reported the convoy: move to intercept if not too far
        ld a,(rep_on)
        or a
        ret z
        ld hl,(rep_x)
        ld de,(rep_y)
        call set_tgt
        call tgt_dist
        ld de,20000
        or a
        sbc hl,de
        ret nc
        ld (ix+SH_STATE),AS_GO
        ld (ix+SH_PING),30
        ret
.shadow:
        call conv_alive
        jp z,.idle
        ; keep 3-4 km from the convoy centre, submerged full speed
        ld hl,(conv_obj+3)
        ld de,(conv_obj+6)
        call set_tgt
        call steer_tgt
        ld hl,0x0900
        call speed_toward
        call ship_move
        ; attack on the signal, or after shadowing for a while
        ld a,(clk_sec)
        cp 4
        jr nc,.nm
        dec (ix+SH_PING)
.nm:    ld a,(atk_sig)
        or a
        jr nz,.go
        ld a,(ix+SH_PING)
        or a
        ret nz
.go:    call d_conv
        ld de,4500
        or a
        sbc hl,de
        ret nc
        ld (ix+SH_STATE),AS_ATTACK
        ld (ix+SH_TIMER),0
        ld a,RM_ATTACK
        jp radio_msg
.attack:
        call conv_alive
        jr z,.idle
        ld a,(ix+SH_TIMER)
        or a
        jr nz,.run
        ; close in to firing range
        ld hl,(conv_obj+3)
        ld de,(conv_obj+6)
        call set_tgt
        call steer_tgt
        ld hl,0x0700
        call speed_toward
        call ship_move
        call d_conv
        ld de,2500
        or a
        sbc hl,de
        ret nc
        ; salvo of four: torpedoes run about 80 s
        ld (ix+SH_TIMER),20     ; x 4 s
        ld a,1
        ld (conv_alert),a       ; the convoy notices the attack only later
        ret
.run:   dec (ix+SH_TIMER)
        ret nz
        call salvo_result
        ld a,(ix+SH_DROPS)
        sub 4
        ld (ix+SH_DROPS),a
        jr z,.gohome
        ; reload, then attack again
        ld (ix+SH_STATE),AS_GO
        ld (ix+SH_PING),20
        ret
.gohome:
        ld (ix+SH_STATE),AS_HOME
        ret
.idle:  ; convoy gone: back on patrol while torpedoes remain
        ld a,(ix+SH_DROPS)
        or a
        jr z,.gohome
        ld (ix+SH_STATE),AS_WAIT
        ld (ix+SH_TIMER),0
        ret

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

; ---- Force K: cruiser / destroyer ----
fk_tick:
        ld a,(ix+SH_STATE)
        cp AS_GO
        jr z,.go
        cp AS_ATTACK
        jp z,.act
        cp AS_HOME
        jp z,go_home
        ; in harbour, waiting for a report
        ld hl,0
        call speed_toward
        ld a,(rep_on)
        or a
        ret z
        call conv_alive
        ret z
        ld (ix+SH_STATE),AS_GO
        ld a,(fk_out)
        or a
        ret nz
        inc a
        ld (fk_out),a
        ld a,RM_SORTIE
        jp radio_msg
.go:    call conv_alive
        jp z,.home
        ; head for the reported position; once close, for the convoy itself
        ld hl,(rep_x)
        ld de,(rep_y)
        call set_tgt
        call tgt_dist
        ld de,12000
        or a
        sbc hl,de
        jr nc,.far
        ld hl,(conv_obj+3)
        ld de,(conv_obj+6)
        call set_tgt
.far:   call steer_tgt
        ld hl,0x1C00            ; 28 kn
        call speed_toward
        call ship_move
        call nearest_enemy
        ret nc
        ld a,TY_GUN
        call ty_get
        ld e,a
        ld d,100
        call mul8x8             ; HL = gun range in m
        ld de,(al_d)
        or a
        sbc hl,de
        ret c
        ld (ix+SH_STATE),AS_ATTACK
        ld (ix+SH_TIMER),0
        ld a,(ix+SH_TYPE)
        cp T_CRUISER
        ret nz
        ld a,RM_ENGAGE
        jp radio_msg
.act:   call conv_alive
        jp z,.home
        ; a night action lasts about 10 minutes, then Force K breaks off
        inc (ix+SH_TIMER)
        ld a,(ix+SH_TIMER)
        cp 150
        jp nc,.home
        ; keep the guns on the convoy at about 6 km
        ld hl,(conv_obj+3)
        ld de,(conv_obj+6)
        call set_tgt
        call steer_tgt
        call tgt_dist
        ld de,6000
        or a
        sbc hl,de
        ld hl,0x1400
        jr nc,.sp
        ld hl,0x0C00
.sp:    call speed_toward
        call ship_move
        ; escorts turn against Force K
        ld a,6
        ld (fk_eng),a
        ld l,(ix+3)
        ld h,(ix+4)
        ld (fk_x),hl
        ld l,(ix+6)
        ld h,(ix+7)
        ld (fk_y),hl
        ; a salvo every 4 seconds
        call nearest_enemy
        ret nc
        ld a,TY_GUN
        call ty_get
        ld e,a
        ld d,100
        call mul8x8
        ld de,(al_d)
        or a
        sbc hl,de
        jr c,.rf
        ; distant gunfire
        push iy
        call pan_of_ship
        ld a,FX_GUN
        call snd_play
        pop iy
        ld (ix+SH_FLASH),6
        call rnd
        ld c,a
        ld a,(ix+SH_TYPE)
        cp T_CRUISER
        ld b,3                  ; a 6-inch hit = 3 twelve-pounder hits
        ld a,14                 ; night gunnery: few hits
        jr z,.hc
        ld b,2                  ; 4.7-inch
        ld a,9
.hc:    cp c
        jr c,.rf
        ld a,(iy+SH_GUN)
        add a,b
        ld (iy+SH_GUN),a
        ld b,a
        call gun_limit
        dec a
        cp b
        jr nc,.rf
        ld (iy+SH_STATE),ST_SINK
        ld (iy+SH_SINK),0
        ld (iy+SH_LOST),0xA5
        ld a,1
        ld (conv_alert),a
.rf:    ; return fire from escorts within 6 km
        call nearest_escort
        ret nc
        ld hl,(al_d)
        ld de,6000
        or a
        sbc hl,de
        ret nc
        call rnd
        cp 20
        ret nc
        inc (ix+SH_GUN)
        ld a,(ix+SH_GUN)
        cp (ix+SH_HP)
        ret c
        ; too much damage
        ld a,(ix+SH_TYPE)
        cp T_CRUISER
        jr z,.dmg
        ld (ix+SH_STATE),ST_SINK
        ld (ix+SH_SINK),0
        ret
.dmg:   ld (ix+SH_STATE),AS_HOME
        ld a,RM_DAMAGED
        jp radio_msg
.home:  ld (ix+SH_STATE),AS_HOME
        xor a
        ld (fk_eng),a
        ret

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
        or a
        sbc hl,de
        push hl
        ld hl,(conv_obj+6)
        ld e,(ix+6)
        ld d,(ix+7)
        or a
        sbc hl,de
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
        or a
        sbc hl,de
        push hl
        ld l,(iy+6)
        ld h,(iy+7)
        ld e,(ix+6)
        ld d,(ix+7)
        or a
        sbc hl,de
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
        call mul16x8
        ret

; ---------------------------------------------------------------------
; radio: A = message, IX = sender.  Received only near the surface
; (periscope depth or above); otherwise kept until we come up.
; A = slot -> IX (clobbers B, DE)
slot_ix:
        ld ix,ships
        ld de,SH_SIZE
        or a
        ret z
        ld b,a
.l:     add ix,de
        djnz .l
        ret

radio_msg:
        ld (radio_q),a
        ld (radio_ix),ix
        ; fall through
radio_tick:
        ld a,(radio_q)
        or a
        ret z
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(title_mode)
        or a
        ret nz
        push ix
        call radio_show
        pop ix
        xor a
        ld (radio_q),a
        ret

radio_show:
        ld ix,(radio_ix)
        ld de,s_radio
        ld a,(radio_q)
        cp RM_SORTIE
        ld a,1
        jr z,.malta
        ld a,(radio_q)
        cp RM_LOST
        ld a,2
        jr z,.lost
        ld a,1
        call game_msg
        call al_name
        ld a,(radio_q)
        dec a
        jr z,.cont
        dec a
        ld de,r_att
        jr z,.p
        dec a
        ld de,r_hit
        jr z,.p
        dec a
        ld de,r_miss
        jr z,.p
        dec a
        dec a
        dec a
        ld de,r_eng
        jr z,.p
        dec a
        ld de,r_dmg
        jr z,.p
        ; status: bearing / distance from us and what it is doing
        call .brgdist
        ld a,(ix+SH_STATE)
        ld e,a
        ld d,0
        ld hl,r_st
        add hl,de
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
.p:     jp pstr
.cont:  ld de,r_cont
        call pstr
        ld hl,(rep_x)
        ld de,(rep_y)
        jr .bd
.malta: call game_msg
        ld de,r_sortie
        jp pstr
.lost:  call game_msg
        call al_name
        ld de,r_lost
        jp pstr
.brgdist:
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
.bd:    ; HL, DE = position -> " bbb° dd KM " relative to us
        push hl
        push de
        ld a,' '
        call pchar
        pop de
        pop hl
        push de
        ld de,(sub_x)
        or a
        sbc hl,de
        ex (sp),hl
        ld de,(sub_y)
        or a
        sbc hl,de
        pop de
        push de
        push hl
        call approx_dist
        ld (al_d),hl
        pop hl
        pop de
        call atan2
        ld a,h
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,CH_DEG
        call pchar
        ld a,' '
        call pchar
        ld hl,(al_d)
        ld de,1000
        call div16
        ld b,2
        call pnum
        ld de,s_km
        jp pstr

; print the name of the unit at IX
al_name:
        ld a,(ix+SH_TONS)
        ld e,a
        ld a,(mis_no)
        cp 12
        ld d,0
        jr c,.e
        ld d,5
        cp 20
        jr c,.e
        ld d,10
.e:     ld a,e
        add a,d
        add a,a
        ld l,a
        ld h,0
        ld de,al_names
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr

; names by period (1940-41, 1942, 1943-44): 3 submarines, cruiser, destroyer
al_names:
        dw n_uph, n_urg, n_unb, n_aur, n_liv
        dw n_ubr, n_uni, n_unr, n_pen, n_liv
        dw n_unr, n_uns, n_ult, n_cle, n_jer
r_st:   dw r_s0, r_s1, r_s0, r_s3, r_s4

; ---------------------------------------------------------------------
; radio keys: 1 contact report, 2 attack signal, 3 status request
radio_key:
        ld b,a
        ld a,(sec_cond+1)       ; tower below 50%: radio out
        cp 50
        jr nc,.rok
        ld de,m_radiod
        ld a,2
        jp post_msg
.rok:
        ld a,(sub_depth+1)
        cp 15
        jr c,.ok
        ld de,m_rdeep
        ld a,3
        jp post_msg
.ok:    ld a,b
        dec a
        jr z,.report
        dec a
        jr z,.attack
        ; status: next friendly unit afloat
        ld c,MAX_SHIPS-ALLY_SLOT
.s:     ld a,(stat_i)
        inc a
        cp MAX_SHIPS-ALLY_SLOT
        jr c,.s1
        xor a
.s1:    ld (stat_i),a
        add a,ALLY_SLOT
        call slot_ix
        ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        ld a,TF_ALLY
        call ty_flag
        jr z,.sn
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.sn
        ld a,RM_STATUS
        jp radio_msg
.sn:    dec c
        jr nz,.s
        ld de,m_rnoal
        ld a,3
        jp post_msg
.report:
        ; a convoy ship seen or heard?
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.r:     ld a,(ix+SH_TYPE)
        or a
        jr z,.rn
        ld a,(ix+SH_SEEN)
        or a
        jr nz,.got
.rn:    add ix,de
        djnz .r
        ld de,m_rnone
        ld a,3
        jp post_msg
.got:   ld hl,(conv_obj+3)
        ld (rep_x),hl
        ld hl,(conv_obj+6)
        ld (rep_y),hl
        ld a,1
        ld (rep_on),a
        ld de,m_rsent
        ld a,1
        jp post_msg
.attack:
        ld a,1
        ld (atk_sig),a
        ld de,m_ratk
        ld a,1
        jp post_msg

al_hits:    db 0
al_f:       db 0
al_d:       dw 0
al_p:       dw 0
fk_eng:     db 0
fk_out:     db 0
fk_x:       dw 0
fk_y:       dw 0
