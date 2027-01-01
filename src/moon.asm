; =====================================================================
;  The moon (BUILD 311, Balázs 2026-12-26 "1,2,3,4 utana melysegi teszt"):
;  her age gives when she is up, how much farther one sees at night (we and
;  they, everything that uses cur_vis) and her picture.  code3.
;  moon0 (saved) = age in days at the start of the mission + 1; 0 = not
;  known yet (new mission, save of an older build).
; =====================================================================
; clock_tod, once a game minute: DE = range by the clock -> HL = range,
; E = her place in the sky (0..254, 0xFF: not to be seen), D = shift of the
; dark disc (land.asm moon_draw)
mo_tod: call mo_rng
; fog cuts visibility to 2.5 km, a gale or rain to three quarters
        push de
        ld a,(fog)
        cp 3
        jr z,.q
        dec a
        jr nz,.g
        ld a,h
        cp 10
        jr c,.x
        ld hl,2500
        jr .x
.g:     ld a,(sea_state)
        cp 3
        jr nz,.x
.q:     ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        sbc hl,de
.x:     ld (cur_vis),hl
        pop de
        ret
mo_rng: push de
        call mo_age
        call mo_time            ; HL = minutes since she rose
        pop de
        push af
        push de
        ld de,720
        or a
        sbc hl,de
        jr nc,.no
        add hl,de
        ex de,hl
        ld a,91                 ; place = t * 256/720
        call mul16x8
        pop de
        pop af                  ; A = distance from full moon, carry: waning
        ld l,h                  ; L = place
        push hl
        push af
        push de
        call mo_tab
        ld de,mo_bon
        add hl,de
        ld a,(fog)              ; overcast, rain: half the light
        cp 2
        ld a,(hl)
        jr c,.cl
        srl a
.cl:    ld h,0                  ; * 64
        ld l,a
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,2500
        add hl,de
        pop de                  ; at dusk and dawn the brighter counts
        or a
        sbc hl,de
        add hl,de
        jr nc,.br
        ex de,hl
.br:    pop af
        pop de                  ; E = place
        ld d,0
        rl d                    ; waning?
        cp 14
        jr nc,.nw
        ld b,3
        cp 9
        jr nc,.ph
        ld b,5
        cp 6
        jr nc,.ph
        ld b,7
        cp 3
        jr nc,.ph
        ld b,0
.ph:    dec d                   ; waxing: the dark to the left
        ld a,b
        jr z,.wn
        neg
.wn:    ld d,a
        ret
.no:    pop hl                  ; she is down
        pop af
.nw:    ld e,0xFF
        ret
; A = 0..15 -> HL
mo_tab: ld l,a
        ld h,0
        ret
; -> C = age now, 0..29
mo_age: ld hl,moon0
        ld a,(hl)
        or a
        jr nz,.k
        ld a,(mis_rec+MR_TYPE)
        cp MT_MINE              ; special operations: after the career missions
        ld a,(game_mode)
        jr c,.m
        ld a,(mis_rec+MR_GOAL)
        add a,NMIS
        jr .t
.m:     or a                    ; training: new moon
        jr z,.s
        cp GM_CAREER
        ld a,(mis_no)
        jr z,.t
        ld de,(rnd_state)       ; random mission (seeded by its code), free patrol
        ld a,d
        xor e
        ld e,a
        ld d,0
        ld a,30
        push hl
        call mul16x8
        ld a,h
        pop hl
        jr .s
.t:     ld e,a
        ld d,0
        push hl
        ld hl,mo_ages
        add hl,de
        ld a,(hl)
        pop hl
        jr .k0
.s:     inc a
.k0:    ld (hl),a
.k:     dec a
        ld hl,clk_day
        add a,(hl)
.w:     sub 30
        jr nc,.w
        add a,30
        ld c,a
        ret
; C = age -> HL = minutes since the moon rose (0..1439), DE = when she rose
; (minute of the day), A = |age - 15|, carry: waning
mo_time:
        push bc
        ld a,c
        ld de,24
        call mul16x8            ; 48.8 minutes later every day
        ld a,(clk_hour)
        ld e,a
        ld d,0
        add hl,de
        add hl,hl
        ld de,360               ; new moon: with the sun
        add hl,de
        ld de,-1440
        add hl,de
        jr c,.r
        sbc hl,de
.r:     push hl
        ld a,(clk_hour)
        ld e,a
        ld d,0
        ld a,60
        call mul16x8
        ld a,(clk_min)
        ld e,a
        ld d,0
        add hl,de
        pop de
        or a
        sbc hl,de
        jr nc,.p
        ld bc,1440
        add hl,bc
.p:     pop bc
        ld a,15
        sub c
        ret nc
        neg
        scf
        ret
; range at night, + 64 m each, by the distance from full moon
mo_bon: db 55,52,45,39,33,27,22,17,13,9,7,5,3,2,0,0
; her age + 1 at the start of the 35 career missions and the six operations:
; the real moon of a real day (tools: melyseg/.wip/hold_ultra_szabalyok.md)
mo_ages: db 11,16,13,29,30,19,28,28,28,26,28,19,7,19,4,29,26,1,11,4,1,7,1,15,26,14,30,3,12,3,5,10,8,11,25,17,29,1,26,29,28

; H page, row 16 (help.asm): "MOON: 62%, 14:10-02:10"
mo_row: call wx_text
        ld de,mo_hu
        call ov_lang
        ld b,16
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        call mo_age
        call mo_time
        push de
        call mo_tab
        ld de,mo_lit
        add hl,de
        ld l,(hl)
        ld h,0
        ld a,l
        ld b,1                  ; as many digits as it has
        cp 10
        jr c,.d
        inc b
        cp 100
        jr c,.d
        inc b
.d:     call pnum
        ld de,mo_pc
        call pstr
        pop hl
        push hl
        call .t
        ld a,'-'
        call pchar
        pop hl
        ld de,720
        add hl,de
.t:     ld de,60                ; HL = minutes -> hh:mm
        ld a,-1
.h:     inc a
        or a
        sbc hl,de
        jr nc,.h
        add hl,de
        push hl
        cp 24
        jr c,.o
        sub 24
.o:     ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld a,':'
        call pchar
        pop hl
        ld b,2
        jp pnum0
mo_lit: db 100,99,96,91,84,75,65,55,45,35,25,16,9,4,1,0
mo_hu:  db "HOLD: ",0
        db "MOON: ",0
mo_pc:  db "%, ",0

; TAB chart (view2.asm ul_map): the time beside the mark of a reported convoy;
; B, E = its pixel
ul_lbl: ld a,b
        rrca
        rrca
        rrca
        and 31
        ld b,a
        ld a,e
        add a,12                ; clear of the cross
        rrca
        rrca
        rrca
        and 31
        cp 20                   ; 5 characters: left of it near the edge (they
        jr c,.c                 ; ran out of the chart and were never wiped)
        sub 7
.c:     ld c,a
        call at_panel
        ld a,2
        ld (txt_fg),a
        ld a,(ul_h)
        and 0x7F
        ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld a,':'
        call pchar
        ld hl,(ul_m)
        ld h,0
        ld b,2
        jp pnum0

; H page / minute 1: "WEATHER: ROUGH SEA, FOG"
wx_msg:
        ld de,h_wx
        ld a,1
        call post_msg
wx_text:
        ld a,(sea_state)
        add a,a
        ld l,a
        ld h,0
        ld de,wx_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        call pstr
        ld a,(fog)
        add a,a
        ret z
        ld e,a
        ld d,0
        ld hl,wx_ftab-2
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr
