; =====================================================================
;  radio messages from the allies on the message line (code3, called from
;  allies.asm radio_tick through yc_hl; IX = (radio_ix))
; =====================================================================
radio_show:
        ld ix,(radio_ix)
        ld a,(radio_q)          ; key 7 answers this one (rk_reply)
        ld (rq_in),a
        ld (rq_ix),ix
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
        call dsub
        ex (sp),hl
        ld de,(sub_y)
        call dsub
        pop de
        push de
        push hl
        call approx_dist
        ld (rs_d),hl
        pop hl
        pop de
        call atan2
        push ix                 ; (the number printers use IX: the state was
        call pdeg               ; always "ON STATION" until BUILD 330)
        ld a,' '
        call pchar
        ld hl,(rs_d)
        ld de,1000
        call div16
        ld b,2
        call pnum
        pop ix
        ld de,s_km
        jp pstr

; print the name of the unit at IX
al_name:
        ld a,(ix+SH_TONS)
        ld e,a
        ld a,(mis_no)
        cp 14                   ; names change in 1942 (mission 15 on)
        ld d,0
        jr c,.e
        ld d,5
        cp 24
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
rs_d:       dw 0

; =====================================================================
;  two-way radio (Balazs 2026-12-17: "küldök üzenetet, de nem érkezik rá
;  válasz ... ha nekem küldenek, nekem is lehessen rá válaszolni").
;  rk_key: keys 1 report, 2 attack signal, 3 status, 7 answer (A = 1..4),
;  from code2 radio_key through yc_hl.  Our report and attack signal get an
;  answer a few seconds later (rq_tick, from rad_keys every game loop).
; =====================================================================
rk_key:
        ld b,a
        ld a,(sec_cond+1)       ; tower below 50%: radio out
        cp 50
        jr nc,.rok
        ld de,m_radiod
        ld a,2
        jp post_msg
.rok:   ld a,(sub_depth+1)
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
        dec a
        jp nz,rk_reply
        ; status: next friendly unit afloat
        ld c,MAX_SHIPS-ALLY_SLOT
.s:     ld a,(stat_i)
        inc a
        cp MAX_SHIPS-ALLY_SLOT
        jr c,.s1
        xor a
.s1:    ld (stat_i),a
        add a,ALLY_SLOT
        call rk_slot
        ld a,T_ALLYDD
        call rk_afl
        jr nz,.st
        dec c
        jr nz,.s
        ld de,m_rnoal
        ld a,3
        jp post_msg
.st:    ld a,RM_STATUS
        ld (radio_q),a
        ld (radio_ix),ix
        jp radio_show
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
        jr .ans
.attack:
        ld a,1
        ld (atk_sig),a
        inc a
        ld de,m_ratk
.ans:   ld (rq_m),a             ; 1 Malta acknowledges, 2 a friend answers
        ld a,RQ_T
        ld (rq_t),a
        ld a,1
        jp post_msg
RQ_T    equ 100                 ; game loops till the answer (~2-4 s)

; A = slot -> IX
rk_slot:
        ld ix,ships
        ld de,SH_SIZE
        or a
        ret z
        ld b,a
.l:     add ix,de
        djnz .l
        ret
; IX = ship, A = last friendly type: NZ if a friend of type T_ALLYSUB..A afloat
rk_afl: inc a
        ld b,a
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jr c,.no
        cp b
        jr nc,.no
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.no
        or 1
        ret
.no:    xor a
        ret
; A = last type: IX = first friend afloat (NZ), Z if none
rk_find:
        ld c,a
        ld a,ALLY_SLOT
.l:     push af
        call rk_slot
        ld a,c
        call rk_afl
        jr nz,.y
        pop af
        inc a
        cp MAX_SHIPS
        jr c,.l
        xor a
        ret
.y:     pop af
        or 1
        ret

; every game loop (rad_keys): the answers, and position reports from a boat
; that we told we are coming
rq_tick:
        push af
        push ix
        call .go
        pop ix
        pop af
        ret
.go:    ld a,(clk_min)          ; once a game minute
        ld hl,rq_lm
        cp (hl)
        jr z,.t
        ld (hl),a
        ld ix,(rq_fol)
        ld a,ixh
        or a
        jr z,.t
        ld a,(ix+SH_STATE)
        cp AS_GO                ; still shadowing: report every 5 minutes
        jr z,.f
        ld hl,0
        ld (rq_fol),hl
        jr .t
.f:     ld hl,rq_fc
        dec (hl)
        jr nz,.t
        ld (hl),5
        ld hl,(conv_obj+3)
        ld (rep_x),hl
        ld hl,(conv_obj+6)
        ld (rep_y),hl
        ld a,RM_CONTACT         ; shown by code2 radio_tick (near the surface)
        ld (radio_q),a
        ld (radio_ix),ix
.t:     ld hl,rq_t
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ret nz
        ld a,(sub_depth+1)      ; gone deep meanwhile: heard when we come up
        cp 15
        jr c,.up
        inc (hl)
        ret
.up:    ld a,(rq_m)
        cp 1
        jr nz,.a
        ld de,y_rmal            ; our contact report: Malta acknowledges,
        ld a,1                  ; then a friendly submarine turns to intercept
        call post_msg
        ld a,3
        ld (rq_m),a
        ld a,RQ_T
        ld (rq_t),a
        ret
.a:     cp 3
        ld de,y_ratt            ; attack signal: the first friend answers
        ld a,T_ALLYDD
        jr nz,.a2
        ld de,y_rgo             ; after the report: a submarine
        ld a,T_ALLYSUB
.a2:    push de
        call rk_find
        pop de
        jr nz,rk_say
        ld a,(rq_m)
        cp 3
        ret z
        ld de,y_rnoa            ; nobody heard the signal
        ld a,3
        jp post_msg
; "RÁDIÓ: " + name of IX + text DE
rk_say: push de
        ld de,s_radio
        ld a,1
        call game_msg
        call al_name
        pop de
        jp pstr

; key 7: answer the last message we received
rk_reply:
        ld hl,rq_in
        ld a,(hl)
        ld (hl),0
        or a
        jr z,.none
        cp RM_LOST
        jr z,.none
        ld (rq_ok),a            ; for the training step
        ld de,y_rack
        cp RM_DAMAGED
        jr nz,.n1
        ld de,y_rhom
.n1:    cp RM_CONTACT
        jr nz,.p
        ld ix,(rq_ix)           ; we are coming: the boat waits for us (no
        ld a,(ix+SH_TYPE)       ; attack on its own for an hour) and keeps
        cp T_ALLYSUB            ; reporting the convoy every 5 minutes
        jr nz,.p0
        ld (ix+SH_PING),60
        ld (rq_fol),ix
        ld a,5
        ld (rq_fc),a
.p0:    ld de,y_rcom
.p:     ld a,1
        jp post_msg
.none:  ld de,y_rn7
        ld a,3
        jp post_msg

rq_in:  db 0                    ; last message received (RM_*), 0 = answered
rq_ix:  dw ships
rq_m:   db 0
rq_t:   db 0
rq_ok:  db 0
rq_lm:  db 0
rq_fc:  db 0
rq_fol: dw 0
