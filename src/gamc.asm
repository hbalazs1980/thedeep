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
SC_FIRST    equ 20              ; minutes to the first look, then between them
SC_NEXT     equ 40
SC_DIST     equ 10240

; mex.asm mx_tick, once a game second
sc_sec: ld a,(clk_min)
        ld hl,sc_lm
        cp (hl)
        ret z
        ld (hl),a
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
; Where (BUILD 310, Balázs 2026-12-26 "legyen teljesen valosaghu"): on the
; coasters' lanes off Sicily, Linosa and Lampedusa, 8 to 16 km from us, along
; the coast; one look in eight also takes the open sea, on the route from
; Sicily to Lampedusa.  sc_ln: x, y (256 m, up to 15 more on both), course.
SC_LN   equ 12                  ; coastal places, then 4 of the open sea
sc_new: call rnd
        and 0xE0
        ld c,SC_LN
        jr nz,.c
        ld c,SC_LN+4
.c:     ld b,24                 ; tries
.t:     push bc
        call .try
        pop bc
        ret z
        djnz .t
        ret
.try:   call rnd
        and 15
        cp c
        jp nc,.no
        ld e,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        ld hl,sc_ln
        add hl,de
        call rnd
        and 15
        ld b,a
        add a,(hl)
        ld (ix+4),a
        inc hl
        ld a,b
        add a,(hl)
        ld (ix+7),a
        inc hl
        ld a,(hl)
        ld (sc_a),a
        call obj_delta
        push de
        push hl
        call approx_dist
        ld a,h
        pop hl
        pop de
        sub 8192/256
        cp 8192/256
        jr nc,.no
        call atan2              ; H = where she is from us
        ld a,(sc_a)             ; the way that brings her nearer
        ld l,a
        sub h
        add a,64
        cpl
        and 128
        add a,l
        ld (sc_a),a
        ld hl,SH_SIZE-1         ; empty, but for the place
        push ix
        pop de
        add hl,de
        ld b,SH_SIZE-8
.z:     ld (hl),0
        dec hl
        djnz .z
        ld a,(sc_a)
        ld (ix+SH_HEAD),a
        ld (ix+SH_THEAD),a
        call rnd
        and 3
        jr nz,.w
        inc a                   ; 100 .. 300 GRT
.w:     ld (ix+SH_TONS),a
        ld a,1
        ld (ix+SH_HP),a
        ld (ix+SH_SPD+1),5
        ld a,(difficulty)       ; armed: a quarter, a third, a half
        ld e,a
        ld d,0
        ld hl,sc_arm
        add hl,de
        call rnd
        cp (hl)
        sbc a,a
        and 1<<SCB_ARMED
        ld (ix+SH_TIMER),a
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_DIST+1),SC_DIST/256
        ld (ix+SH_TYPE),T_SCHOON
        xor a
        ret
.no:    or 1
        ret
; x, y in 256 m, course: Sicily, Lampedusa, Linosa; the open sea
sc_ln:
        db 76,12,169, 64,24,169
        db 52,34,169, 40,40,176
        db 28,46,176, 12,48,192
        db 224,196,64, 220,188,64
        db 176,208,0, 180,220,0
        db 188,164,64, 224,168,64
        db 96,52,104, 120,88,104
        db 144,124,104, 168,160,104
sc_arm: db 64,85,128
sc_a:   db 0
sc_lm:  db 0xFF
sc_cd:  db SC_FIRST

; IX = schooner, every game second -> A = her speed (knots)
sc_tick:
        ld a,(ix+SH_SEEN)
        cp 2                    ; no screws: not on the hydrophone
        jr nz,.h
        xor a
        ld (ix+SH_SEEN),a
.h:     or a
        jr nz,.s
        ld a,(ix+SH_DIST+1)     ; too far away: she is gone
        cp 20000/256
        jr c,.go
        ld (ix+SH_TYPE),0
        ret
.s:     bit SCB_SEEN,(ix+SH_TIMER)
        jr nz,.r
        set SCB_SEEN,(ix+SH_TIMER)
        ld a,(ix+SH_BRG+1)
        call deg_from_byte
        ld de,gx_seen
        call msg_brg
.r:     bit SCB_ARMED,(ix+SH_TIMER)
        jr z,.u
        bit SCB_GUN,(ix+SH_TIMER)
        jr nz,.go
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
.u:     ld a,(ix+SH_GUN)
        or a
        jr z,.go
        bit SCB_STOP,(ix+SH_TIMER)
        jr nz,.go
        set SCB_STOP,(ix+SH_TIMER)
        ld de,gx_stop
.msg:   xor a
        ld (time_scale),a
        ld a,2
        call post_msg
.go:    ld a,5
        bit SCB_STOP,(ix+SH_TIMER)
        ret z
        xor a
        ret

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
