; =====================================================================
;  subc: in-game overlay in the video segment SEG_VB above view buffer B
;  (0x2800-0x2FFF, WIN+0x2800 in page 3), loaded from THEDEEP.DAT at every
;  mission start (mission.asm subc_load).  Run only through code2 zc_hl
;  (page 3 = SEG_VB, cur_p3 too).  NEVER call post_msg / game_msg / pchar /
;  anything that maps page 3 from here: use code2 zmsg.
;  Holds the friendly units' logic (moved from allies.asm) and the 2026-12
;  features: torpedo salvo, oil decoy, repair at sea, Italian submarine.
; =====================================================================
; ---------------------------------------------------------------------
; Torpedo analysis (BUILD 297, Balázs 2026-12-25 "Mehet mind a 3"): what
; became of our shots.  th_rec (vars.asm): the last TH_MAX of the mission,
; the page is in src/torpq.asm.  IX = torpedo, its +1 = offset of its record.
; torp.asm, DE = distance to ship IY (< 512 m): the nearest point so far
th_near3:
        ld a,(iy+SH_TYPE)
        cp T_ALLYSUB
        jr c,.ok
        cp T_HOSP
        jr z,.ok
        cp T_ESUB
        ret nz
        ld a,(iy+SH_LOST)       ; submerged: it runs over her
        or a
        ret nz
.ok:    srl d
        rr e
        call th_ptr
        ld a,e
        cp (hl)
        ret nc
        ld (hl),a               ; TH_PASS (2 m)
        inc hl
        ld a,(iy+SH_TYPE)
        ld (hl),a               ; TH_TYPE
        inc hl
        push hl
        ld e,(ix+9)
        ld d,(ix+10)
        ld hl,4570+10
        or a
        sbc hl,de
        ld de,20
        call div16
        ld a,l
        pop hl
        ld (hl),a               ; TH_RUN (20 m)
        inc hl
        ld a,(ix+8)
        sub (iy+SH_HEAD)
        ld (hl),a               ; TH_ANG: its course against hers
        inc hl
        push hl
        call hf_dlt
        call atan2
        ld a,h
        pop hl
        sub (iy+SH_HEAD)
        ld (hl),a               ; TH_REL: where it is, from her bow
        ret
; it ran out or ashore (E = low m_tshore)
th_end3:
        ld c,TO_SHORE<<4
        ld a,e
        cp low m_tshore
        jp z,th_set
        ld c,TO_UNDER<<4
        bit 4,(ix+11)
        jp nz,th_set
        ld c,TO_ERR<<4
        bit 1,(ix+11)
        jp nz,th_set
        ld c,TO_MISS<<4
        jp th_set
; HL = the record of torpedo IX (A, F lost)
th_ptr: ld a,(ix+1)
        ld hl,th_rec
        add a,l
        ld l,a
        ret nc
        inc h
        ret

; ---------------------------------------------------------------------
; IX = friendly ship, once per game second (after ship_seen_check)
al_tick3:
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
        ld de,40000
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

; texts of the subd overlay (both languages; subd.asm xmsg)
        INCLUDE "gen/subdtxt.inc"

; moved from code3 gun.asm (room): called from code2 fire_gun via zc_hl
; IY = the target ship: gs_res 0 the set range is right, 1 short, 2 over
gs_chk: ld c,(iy+SH_DIST)
        ld b,(iy+SH_DIST+1)
        ld h,b
        ld l,c
        ld a,4
.d:     srl h
        rr l
        dec a
        jr nz,.d
        ld de,60
        add hl,de
        ex de,hl                ; DE = 60 m + range/16
        ld hl,(gs_rng)
        or a
        sbc hl,bc
        ld a,2
        jr nc,.p
        call neg_hl
        ld a,1
.p:     or a
        sbc hl,de
        jr nc,.st
        xor a
.st:    ld (gs_res),a
        ret

; a miss lands (shell.asm sh_land): message, and where the column stands
gs_miss:
        ld a,(gs_res)
        ld b,HORIZON+2          ; in front of her (short, or no ship there)
        ld de,m_gmiss
        or a
        jr z,.s
        ld de,y_gsho
        dec a
        jr z,.s
        ld b,HORIZON-3          ; over: it rises behind her (above her deck)
        ld de,y_gove
        ld a,(zoom)
        or a
        jr z,.s
        ld b,HORIZON-10
.s:     ld a,b
        ld (gs_sb),a            ; DE = message: shell.asm posts it, the y_ texts
        ret                     ; are in code3 (rubbish on the line until BUILD 311)

; a plane spotted: alarm, normal time, its engines (from air.asm ar_rel via zc_hl)
ar_spot:
        ld a,1
        ld (pa_seen),a
        xor a
        ld (time_scale),a
        ld a,ALARM_T
        ld (alarm_t),a
        ld a,FX_PLANE
        ld b,PAN_C
        jp snd_play

; ---------------------------------------------------------------------
; (run by mex.asm mx_tick, zc_hl)
;  The crew: career missions won = experience.  0 green, 1 trained (5),
;  2 seasoned (12), 3 veteran (22).  Reload 180 - 20 s, repair 120 - 15 s a
;  per cent, hydrophone 7.0 + 0.7 km a level.  Other modes: level 0.
cr_set: ld a,(game_mode)
        cp GM_CAREER
        ld b,0
        jr nz,.s
        ld a,(mis_no)
        cp 5
        jr c,.s
        inc b
        cp 12
        jr c,.s
        inc b
        cp 22
        jr c,.s
        inc b
.s:     ld a,b
        ld (cr_lv),a
        ld hl,7000
        ld de,700
        inc b
        jr .n
.l:     add hl,de
.n:     djnz .l
        ld (cr_hy),hl
        add a,a
        add a,a
        ld b,a                  ; 4 * level
        add a,a
        add a,a
        ld c,a                  ; 16
        ld a,180
        sub b
        sub c
        ld (cr_rl),a            ; 180, 160, 140, 120
        ld a,(cr_lv)
        ld b,a
        ld a,120
        sub c
        add a,b
        ld (cr_rp),a            ; 120, 105, 90, 75
        ret

