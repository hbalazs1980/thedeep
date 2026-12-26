; =====================================================================
;  gamc: additions of a mission (BUILD 299, Balázs 2026-12-25 "Mindet
;  csináld meg"): schooners, escorts that hunt in pairs.  In every mode but
;  the training it takes the place of the menus at the start of code3
;  (gm_area; gam_load in mission.asm): code + texts, DAT gam_hu / gam_en.
;  It is loaded once per mission, so its own variables last until the end
;  of it.  ships.asm calls it through mx_go (game mode and title checked).
; =====================================================================
        jp sc_sec               ; gm_sec, gm_pr, gm_sc: the places of spcom.asm
        jp pr_tick
        jp sc_tick
; ---------------------------------------------------------------------
;  Schooners (T_SCHOON), slot 15 or 14, one at a time.  SH_TIMER = flags:
SCB_ARMED   equ 0               ; she hides a gun
SCB_SEEN    equ 1               ; reported
SCB_GUN     equ 2               ; the gun is shown
SCB_STOP    equ 3               ; her crew left her
SCB_FIRST   equ 4               ; the first turn of the gun is over (egun.asm)
; BUILD 311: two more kinds in the same place (evt.asm ev_kind)
SCB_FISH    equ 5               ; fishing boat; ARMED = has a radio, STOP = calls
SCB_BOAT    equ 6               ; lifeboat of a sunk one
SCB_DONE    equ 7               ; the call was sent / the men were asked
SC_FIRST    equ 10              ; minutes to the first look, then between them
SC_NEXT     equ 20
SC_DIST     equ 10240

; mex.asm mx_tick, once a game second
sc_sec: ld ix,ships+(MAX_SHIPS-1)*SH_SIZE
        call sq_sunk
        ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
        call sq_sunk
        ld a,(clk_min)
        ld hl,sc_lm
        cp (hl)
        ret z
        ld (hl),a
        call ul_min
        ld hl,sq_pl             ; a bomber on its way (a fishing boat called it)
        ld a,(hl)
        or a
        jr z,.np
        dec (hl)
        call z,ev_plane
.np:    ld hl,sq_em             ; the escort they have called does not give up on
        ld a,(hl)               ; the way (ships.asm: after 200 s without contact)
        or a
        jr z,.ne
        dec (hl)
        ld hl,(sq_ep)
        ld (hl),0
.ne:
        ld hl,sc_cd
        dec (hl)
        ret nz
        ld (hl),SC_NEXT
        ld a,(sea_state)        ; not in a gale
        cp 3
        ret z
        ld ix,ships+(MAX_SHIPS-1)*SH_SIZE
        ld a,(ix+SH_TYPE)
        or a
        jr z,.s
        cp T_SCHOON
        ret z
        ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
        ld a,(ix+SH_TYPE)
        or a
        ret nz
.s:     call rnd
        rrca
        ret c
        jp ev_new
sc_lm:  db 0xFF
sc_cd:  db SC_FIRST
sq_kd:  db 0xFF                 ; kind whose picture is in place (flags & 0x60)
sq_pl:  db 0                    ; minutes until the bomber comes, 0 = none
sq_em:  db 0                    ; minutes the called escort needs, its SH_LOST
sq_ep:  dw 0
sq_ix:  db 0                    ; slot of a sinking one (low byte), her flags,
                                ; (sq_ix, sq_fl, sq_t stay together)
sq_fl:  db 0
sq_t:   db 0                    ; seconds until her boat is seen
; IX = slot: a sunk one leaves a lifeboat
sq_sunk:
        ld a,(ix+SH_TYPE)
        ld hl,sq_ix
        cp T_SCHOON
        jr nz,.g
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ret nz
        ld a,ixl
        ld (hl),a
        inc hl
        ld a,(ix+SH_TIMER)
        ld (hl),a
        inc hl
        ld (hl),6
        ret
.g:     or a
        ret nz
        ld a,ixl
        cp (hl)
        ret nz
        ld a,(sq_t)
        dec a
        ld (sq_t),a
        ret nz
        ld (hl),a
        jp ev_boat

; once a game minute: Ultra reports, one convoy in two
ul_min: ld a,(ul_h)             ; an old mark: gone at half past the next hour
        rla
        jr nc,.n
        srl a
        inc a
        cp 24
        jr c,.h
        xor a
.h:     ld hl,(clk_min)         ; L = minute, H = hour
        cp h
        jr nz,.n
        ld a,l
        cp 30
        jr c,.n
        xor a
        ld (ul_h),a
.n:     ld a,(conv_num)
        ld hl,ul_c
        cp (hl)
        ld (hl),a
        inc hl
        jr z,.w
        call rnd
        rrca
        and 7
        jr nc,.t
        ld a,-2
.t:     add a,2
        ld (hl),a
        ret
.w:     ld a,(hl)
        or a
        ret z
        dec (hl)
        ret nz
        inc (hl)                ; it waits for the aerial
        ld a,(sub_depth+1)
        cp 15
        ret nc
        dec (hl)
        jp ev_ultra
ul_c:   db 0                    ; convoy number seen, minutes to its report
ul_w:   db 0

; IX = schooner, fishing boat or lifeboat, every game second -> A = her speed
sc_tick:
        ld a,(ix+SH_TIMER)
        and 0x60
        ld hl,sq_kd
        cp (hl)                 ; (a loaded game)
        call nz,ev_kind
        ld a,(ix+SH_SEEN)
        cp 2                    ; no screws: not on the hydrophone
        jr nz,.h
        xor a
        ld (ix+SH_SEEN),a
.h:     bit SCB_BOAT,(ix+SH_TIMER)
        jp nz,sq_boat
        or a
        jr nz,.s
        ld a,(ix+SH_DIST+1)     ; too far away: she is gone
        cp 20000/256
        jr c,.go
.gone:
        ld (ix+SH_TYPE),0
        ret
.s:     bit SCB_SEEN,(ix+SH_TIMER)
        jr nz,.r
        set SCB_SEEN,(ix+SH_TIMER)
        ld a,(ix+SH_BRG+1)
        call deg_from_byte
        ld de,gx_seen
        bit SCB_FISH,(ix+SH_TIMER)
        jr z,.sm
        ld de,gx_fish
.sm:    call msg_brg
.r:     bit SCB_FISH,(ix+SH_TIMER)
        jp nz,sq_fish
        bit SCB_ARMED,(ix+SH_TIMER)
        jr z,.u
        bit SCB_GUN,(ix+SH_TIMER)
        jr nz,.gun
        ld a,(ix+SH_GUN)        ; hit: no more hiding
        or a
        jr nz,.g
        ld a,(sub_depth+1)
        cp 7
        jr nc,.go
        ld a,(ix+SH_DIST+1)
        cp 1800/256
        jr nc,.go
.g:     set SCB_GUN,(ix+SH_TIMER)
        ld de,gx_trap
        jr .msg
.gun:   ld a,(sub_depth+1)      ; (ships.asm does it for the others)
        cp 7
        jr nc,.go
        ld a,(clk_sec)
        and 7
        call z,enemy_gun
        jr .go
.u:     ld a,(ix+SH_GUN)
        or a
        jr z,.go
        bit SCB_STOP,(ix+SH_TIMER)
        jr nz,.go
        set SCB_STOP,(ix+SH_TIMER)
        ld de,gx_stop
.msg:   call sq_say
.go:    ld a,5
        bit SCB_FISH,(ix+SH_TIMER)
        jr z,.sp
        ld a,2                  ; fishing, or hit: stopped
.sp:    bit SCB_STOP,(ix+SH_TIMER)
        ret z
        xor a
        ret
sq_say: xor a
        ld (time_scale),a
        ld a,2
        jp post_msg

; the lifeboat: closer than 200 m, surfaced and nearly stopped for 90 seconds
; -> her people are asked, once
sq_boat:
        ld a,(clk_sec)
        or a
        jr nz,.l
        dec (ix+SH_LOST)
        jp z,sc_tick.gone
.l:     ld hl,(sub_spd)         ; under 2 knots, ahead or astern
        ld de,2*256
        add hl,de
        ld a,h
        cp 4
        jr nc,.x
        ld a,(sub_depth+1)
        cp 6
        jr nc,.x
        ld a,(ix+SH_DIST+1)
        or a
        jr nz,.x
        ld a,(ix+SH_DIST)
        cp 200
        jr nc,.x
        bit SCB_DONE,(ix+SH_TIMER)
        jr nz,.x
        inc (ix+SH_DROPS)
        ld a,(ix+SH_DROPS)
        dec a
        jr z,.m
        cp 90
        jr c,.x
        set SCB_DONE,(ix+SH_TIMER)
        push ix
        call ev_ask
        pop ix
.x:     xor a
        ret
.m:     push ix
        call ev_hail
        pop ix
        jr .x

; a fishing boat with a radio that sees us on the surface calls the coast:
; two minutes to silence her
sq_fish:
        bit SCB_ARMED,(ix+SH_TIMER)
        jp z,sc_tick.go
        bit SCB_DONE,(ix+SH_TIMER)
        jr nz,sc_tick.go
        bit SCB_STOP,(ix+SH_TIMER)
        jr nz,.c
        ld a,(sub_depth+1)
        cp 7
        jp nc,sc_tick.go
        ld a,(cur_vis+1)        ; half the visibility, at most 3 km
        srl a
        cp 12
        jr c,.v
        ld a,12
.v:     cp (ix+SH_DIST+1)
        jp c,sc_tick.go
        set SCB_STOP,(ix+SH_TIMER)
        ld (ix+SH_DROPS),120
        ld de,gx_rad
        jp sc_tick.msg
.c:     dec (ix+SH_DROPS)
        jp nz,sc_tick.go
        set SCB_DONE,(ix+SH_TIMER)
        res SCB_STOP,(ix+SH_TIMER)
        push ix
        call ev_call
        pop ix
        jp sc_tick.go

; ---------------------------------------------------------------------
;  Two escorts hunting together (hard): one lies back and listens, the
;  other runs in slowly, without its ASDIC, on the bearing it is given;
;  then they change places.
; IX = hunting escort (ships.asm destroyer_tick).  Carry: it is the listener,
; A = speed, SH_THEAD = course; else A = the attacker's speed, 0 = alone
PR_NEAR     equ 3000
pr_tick:
        ld iy,ships
        ld b,CONV_SLOTS
        ld c,0                  ; hunters near us
        ld hl,0                 ; the listener, if it still hunts
.l:     ld a,(iy+SH_TYPE)
        or a
        jr z,.n
        ld a,(iy+SH_STATE)
        cp ST_HUNT
        jr nz,.n
        ld a,(iy+SH_DIST+1)
        cp PR_NEAR/256
        jr nc,.n
        inc c
        ld de,(pr_l)
        ld a,iyl
        cp e
        jr nz,.n
        ld a,iyh
        cp d
        jr nz,.n
        ex de,hl
.n:     ld de,SH_SIZE
        add iy,de
        djnz .l
        ld (pr_l),hl
        ld a,c
        cp 2
        jr nc,.two
        or a                    ; (NC: hunts alone, as usual)
        ld a,b                  ; (0)
        ret nz
        ld (pr_m),a             ; nobody hunts: told again next time
        ret
.two:   ld a,(ix+SH_DIST+1)     ; this one is still far
        cp PR_NEAR/256
        ld a,b
        ret nc
        ld a,h
        or l
        jr nz,.have
        ld a,(ix+SH_TIMER)      ; not in the middle of a run
        or a
        ld a,b
        ret nz
        ld (pr_l),ix
        ld hl,pr_m
        ld a,(hl)
        ld (hl),1
        or a
        ld de,gx_pair
        ld a,2
        call z,post_msg
.have:  ld iy,(pr_l)
        ld a,iyl
        cp ixl
        jr nz,.att
        ld a,iyh
        cp ixh
        jr nz,.att
        ; ---- the listener
        xor a
        ld (ix+SH_DROPS),a
        ld (ix+SH_TIMER),a
        call tgt_delta
        push de
        push hl
        call approx_dist
        ld a,h
        pop hl
        pop de
        ld c,0                  ; over 770 m: closer
        cp 3
        jr nc,.c
        ld c,128                ; under 256 m: away
        or a
        jr z,.c
        ld c,64                 ; round it
.c:     push bc
        call atan2
        pop bc
        ld a,h
        add a,c
        ld (ix+SH_THEAD),a
        ld a,8
        scf
        ret
        ; ---- the attacker
.att:   ld (ix+SH_PING),2       ; no pings
        ld a,(iy+SH_LOST)       ; the listener has the contact
        cp 9
        ld a,0
        ret nc
        ld a,(ix+SH_TIMER)
        cp 25                   ; on its run: straight on
        jr nc,.v
        dec a
        jr nz,.fix
        ld (pr_l),ix            ; done: they change places
.fix:   ld l,(iy+SH_TX)
        ld h,(iy+SH_TX+1)
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld l,(iy+SH_TY)
        ld h,(iy+SH_TY+1)
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        ld a,(iy+SH_LOST)
        ld (ix+SH_LOST),a
.v:     ld a,(ix+SH_DIST+1)     ; it closes in at full speed, the last
        cp 3                    ; 770 m at 12 knots
        ld a,0
        ret nc
        ld a,12
        or a
        ret
pr_l:   dw 0
pr_m:   db 0

        INCLUDE "gen/schooner.inc"
