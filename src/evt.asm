; =====================================================================
;  evtc: what happens rarely during a patrol (BUILD 311, Balázs 2026-12-26
;  "1,2,3,4 utana melysegi teszt"): DAT overlay over tx_block, stubs in
;  logst.asm (ev_go).  A new convoy (conspawn.asm), a schooner or a fishing
;  boat, the lifeboat of a sunk one, what its men tell, Ultra reports.  At
;  128 KB it comes from the disk, so nothing of this may run every minute.
;  gamc.asm (gm_area) decides when.
; =====================================================================

; ---------------------------------------------------------------------
; Three kinds of vessel share the type T_SCHOON, one at a time: her flags
; (SH_TIMER) tell which.  IX = ship: her picture, size and type flags are
; put where the schooner's are.
ev_kd:  push ix
        call .k
        pop ix
        ret
.k:
        ld a,(ix+SH_TIMER)
        and 0x60
        ld (sq_kd),a
        ld hl,.tb               ; A = 0, 0x20, 0x40: 8 bytes each
        rrca
        rrca
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push hl
        ex de,hl
        ld de,spr_schooner
        ldir
        pop hl
        ld a,(hl)
        inc hl
        ld (ty_tab+(T_SCHOON-1)*8+TY_SIZE),a
        ld a,(hl)
        inc hl
        ld (ty_tab+(T_SCHOON-1)*8+TY_FLAGS),a
        ld a,(hl)
        inc hl
        ld (ex_wt+(T_SCHOON-1)*2),a
        ld a,(hl)
        ld (ex_wt+(T_SCHOON-1)*2+1),a
        ret
.tb:    dw ev_spr0,EV_SPN0      ; picture, its length
        db SC_SIZE,0,0,0        ; size, flags, outside view: length, rows (ex_wt)
        dw ev_spr1,EV_SPN1
        db 7,0,54,2
        dw ev_spr2,EV_SPN2
        db 2,TF_ALLY,16,1

; ---------------------------------------------------------------------
; Where (BUILD 310, Balázs 2026-12-26 "legyen teljesen valosaghu"): on the
; coasters' lanes off Sicily, Linosa and Lampedusa, 8 to 16 km from us, along
; the coast; one look in eight also takes the open sea, on the route from
; Sicily to Lampedusa.  sc_ln: x, y (256 m, up to 15 more on both), course.
; IX = an empty slot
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
        jp z,ev_kd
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
        call ev_clr
        ld a,(sc_a)
        ld (ix+SH_HEAD),a
        ld (ix+SH_THEAD),a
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
        ld (ix+SH_DIST+1),SC_DIST/256
        call rnd
        cp 144
        jr nc,.sch
        set SCB_FISH,(ix+SH_TIMER) ; 9 of 16: a fishing boat, her nets out; "armed"
        ld (ix+SH_SPD+1),2      ; = she has a radio
        xor a
        ret
.sch:   ld (ix+SH_SPD+1),5
        call rnd
        and 3
        jr nz,.w
        inc a                   ; 100 .. 300 GRT
.w:     ld (ix+SH_TONS),a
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
; IX = slot: a T_SCHOON at the place it holds, everything else 0
ev_clr: push ix
        pop hl
        ld de,SH_SIZE-1
        add hl,de
        ld b,SH_SIZE-8
.z:     ld (hl),0
        dec hl
        djnz .z
        ld a,1
        ld (ix+SH_HP),a
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_TYPE),T_SCHOON
        ret

; ---------------------------------------------------------------------
; IX = the slot of a vessel that has just gone down, sq_fl = her flags: her
; people are in the boat
EV_LIFE equ 90                  ; minutes
ev_bt:
        call ev_clr
        ld (ix+SH_TIMER),1<<SCB_BOAT
        ld (ix+SH_LOST),EV_LIFE
        call ev_kd
        call obj_delta
        push de
        push hl
        call approx_dist
        ld (ix+SH_DIST),l
        ld (ix+SH_DIST+1),h
        pop hl
        pop de
        call atan2
        ld (ix+SH_BRG),l
        ld (ix+SH_BRG+1),h
        ld a,(sq_fl)
        bit SCB_FISH,a
        jr z,.m
        ld hl,score_n           ; a fishing boat is no success
        dec (hl)
        ld hl,kills+T_HOSP
        dec (hl)
        ld de,ex_inn_hu
        rra                     ; bit SCB_ARMED
        jr nc,ev_say
.m:     ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld de,ex_boat_hu
        call ov_lang            ; keeps HL
        jp msg_brg
; DE = text pair: normal time, on the message line
ev_lt:  ld hl,bn_st             ; mtick.asm: bonus task open at the time limit
        set 4,(hl)
        ld de,ex_late_hu
ev_say: call ov_lang
        xor a
        ld (time_scale),a
        ld a,3
        jp post_msg

; ---------------------------------------------------------------------
; the men in the boat answer
ev_as:  call ev_alive
        ld de,ex_none_hu
        jr z,ev_say
        call rnd
        cp 64
        ld de,ex_sil_hu
        jr c,ev_say
        cp 128                  ; a third of the others lie
        ld b,2
        jr nc,.t
        ld b,5
.t:     call ev_war
        ld de,ex_sv_hu
        jr z,.cv
        ld de,ex_svw_hu
.cv:    call ev_info
        ld de,ex_none_hu
        ret nc
        jr ev_say
; a decrypted signal, passed on by Malta (gamc.asm: the aerial is above water)
ev_ul:
        call ev_alive
        ret z
        call rnd
        cp 51                   ; one in five is out of date
        ld b,3
        jr nc,.t
        ld b,5
.t:     call ev_war
        ld de,ex_ul_hu
        jp z,ev_info
        ld de,ex_ulw_hu
        jp ev_info

ev_ha:  ld de,ex_ask_hu
        jr ev_say

; a fishing boat has reported us (gamc.asm sq_fish).  IX is lost
; the bomber they have called (gamc.asm: 5 .. 8 minutes later), by day only
ev_pl:  ld hl,(cur_vis)
        ld de,8000
        or a
        sbc hl,de
        ret c
        ld a,(pa_st)
        or a
        ret nz
        inc a                   ; SM.79
        ld (pa_typ),a
        ld hl,ar_us
        jp fc_hl
; the nearest escort within 16 km comes at once
ev_ca:  call rnd
        and 3
        add a,5
        ld (sq_pl),a
        ld ix,ships
        ld b,CONV_SLOTS
        ld c,16000/256          ; the nearest so far
        ld iy,0
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_STATE)
        or a
        jr nz,.n
        ld a,TF_ESCORT
        call ty_flag
        jr z,.n
        ld a,(ix+SH_DIST+1)
        cp c
        jr nc,.n
        ld c,a
        push ix
        pop iy
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        ld a,iyh
        or a
        ld de,ex_rep_hu
        jp z,ev_say
        ld hl,(sub_x)
        ld (iy+SH_TX),l
        ld (iy+SH_TX+1),h
        ld hl,(sub_y)
        ld (iy+SH_TY),l
        ld (iy+SH_TY+1),h
        xor a
        ld (iy+SH_LOST),a
        ld (iy+SH_TIMER),a
        ld (iy+SH_STATE),ST_HUNT
        push de
        push iy
        pop hl
        ld de,SH_LOST
        add hl,de
        ld (sq_ep),hl
        pop de
        srl c                   ; a kilometre a minute
        srl c
        inc c
        ld hl,sq_em
        ld (hl),c
        jp ev_say


; NZ: a convoy is at sea (not the patrol off Malta: it goes nowhere)
ev_alive:
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        ret z
        ld hl,ships
        ld de,SH_SIZE
        ld bc,CONV_SLOTS*256
.l:     ld a,(hl)
        or c
        ld c,a
        add hl,de
        djnz .l
        ld a,c
        or a
        ret

; Where the convoy will be in T minutes, on its base course: the mark on the
; chart, its time, a message.  DE = text pair it begins with, B = error: up to
; +-32 * 2^B * 8 m on both axes.  Carry: nothing to tell (it leaves the area)
ev_info:
        ld (.tx+1),de
        ld a,b
        ld (.er+1),a
        call rnd
        and 3                   ; T = 60, 80, 100, 120
        ld b,a
        add a,a
        add a,a
        add a,b
        add a,a
        add a,a
        add a,60
.t:     ld (.tm+1),a
        call .pt
        jp nc,.ok
        ld a,(.tm+1)
        sub 10
        cp 20
        jr nc,.t
        ret
.pt:    ld a,(conv_spd+1)       ; way in 8 m units: knots * T * 31 / 8
        ld e,a
        ld d,0
        ld a,(.tm+1)
        call mul16x8
        add hl,hl
        add hl,hl
        push hl
        ld a,(cs_base)
        call sin_a
        pop hl
        push hl
        call mulsin
        ld de,(conv_obj+3)
        call .ax
        jr c,.pe
        ld (tut_buf+3),hl
        ld a,(cs_base)
        call cos_a
        pop hl
        call mulsin
        call neg_hl
        ld de,(conv_obj+6)
        call .ax
        ret c
        ld (tut_buf+6),hl
        ld ix,tut_buf           ; not on land
        ld hl,land_obj
        call xc_hl
        or a
        ret z
        scf
        ret
.pe:    pop hl
        ret
; HL = way, DE = from (m) -> HL = place with the error (m); carry: outside
.ax:    ld b,3
.a3:    srl d
        rr e
        djnz .a3
        add hl,de
        push hl
        call rnd
        and 63
        sub 32
        ld l,a
        rla
        sbc a,a
        ld h,a
.er:    ld b,3
.e1:    add hl,hl
        djnz .e1
        pop de
        add hl,de
        ld de,-300              ; 2.4 .. 61.6 km
        add hl,de
        ccf
        ret c
        ld de,-7400
        add hl,de
        ret c
        ld de,7700
        add hl,de
        add hl,hl
        add hl,hl
        add hl,hl
        or a
        ret
.ok:    ld a,(tut_buf+4)
        ld (ul_x),a
        ld a,(tut_buf+7)
        ld (ul_y),a
        ld ix,tut_buf           ; from us (before the text takes its place)
        call obj_delta
        push de
        push hl
        call approx_dist
        ld de,500
        add hl,de
        ld de,1000
        call div16
        ld a,l
        ld (.km+1),a
        pop hl
        pop de
        call atan2
        ld (.br+1),hl
        ; the time, in steps of 5 minutes
        ld a,(clk_hour)
        ld c,a
        ld a,(clk_min)
.tm:    add a,0
.h:     cp 60
        jr c,.h1
        sub 60
        inc c
        jr .h
.h1:    ld b,a
.f5:    sub 5
        jr nc,.f5
        add a,5
        ld l,a
        ld a,b
        sub l
        ld (ul_m),a
        ld a,c
        cp 24
        jr c,.h2
        sub 24
.h2:    or 0x80
        ld (ul_h),a
.tx:    ld de,0
        call ov_lang
        ld hl,tut_buf
.cp:    ld a,(de)
        or a
        jr z,.ce
        ld (hl),a
        inc hl
        inc de
        jr .cp
.ce:    ld a,(ul_h)
        and 0x7F
        call .p2
        ld (hl),':'
        inc hl
        ld a,(ul_m)
        call .p2
        ld (hl),' '
        inc hl
        push hl
.br:    ld hl,0
        call deg_str
        pop hl
        ld bc,6                 ; "050,3°"
        ex de,hl
        ldir
        ex de,hl
        ld (hl),' '
        inc hl
.km:    ld a,0
        call .p2
        ld de,ex_km
.ck:    ld a,(de)
        ld (hl),a
        inc hl
        inc de
        or a
        jr nz,.ck
        ld (time_scale),a
        inc a                   ; into the radio log as well
        ld (rl_frc),a
        ld de,tut_buf
        ld a,3
        call post_msg
        xor a
        ld (rl_frc),a
        ld hl,beep
        call xc_hl
        or a
        ret
.p2:    ld (hl),'0'-1           ; A = 0..99 -> two digits
.p1:    inc (hl)
        sub 10
        jr nc,.p1
        add a,'0'+10
        inc hl
        ld (hl),a
        inc hl
        ret
ex_km:  db " KM",0
