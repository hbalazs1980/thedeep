; =====================================================================
;  Realism (BUILD 323, Balázs 2026-12-27 "A JATEK legyen annyira elethu
;  amennyire csak lehet", "Csinald meg mindet, de 5 es 6 legyen
;  kikapcsolhato. Alapbol ki, nagyobb nehezsegi szinten alapbol be"), page
;  0/1.  1 an escort hears badly at speed and after its own charges; 2 the
;  periscope's feather: our speed and the sea; 3 on the surface our side
;  shows farther than our bow; 4 a shot lightens the bow; 5 oil trail of a
;  damaged boat (oil_sw); 6 dead reckoning (dr_sw).
;  The same numbers in the PC and Amiga versions.
; =====================================================================
HUNT_SLOW   equ 15              ; knots of a searching escort (its ASDIC works)
HUNT_RUN    equ 24              ; the run over us and away from the charges

; rows of the palettes: A = tod_idx / level -> HL (gen.py palix)
pal_row:
        ld hl,pal_tod_ix
        call .i
        ld de,PAL_STRIDE
        call mul_hl_de
        ld de,pal_tod
        add hl,de
        ret
.i:     add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld l,(hl)
        ld h,0
        ret
; the pictures under water are symmetrical: black, blue-green, green towards the
; middle.  A = level -> HL = its NB_VIEW colours, spread out at the end of
; pal_buf, from where set_view_palette can go on (it never catches up)
pal_urow:
        ld hl,pal_uw
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld c,(hl)               ; number of black * 16 + number of blue-green ones
        xor a
        ld (pal_req),a          ; not into the LPT half ready
        ld hl,pal_buf+NB_VIEW*3
        push hl
        ld de,pal_buf+NB_VIEW*4-1
        ld b,NB_VIEW/2
.l:     ld a,c
        sub 16
        jr c,.n
        ld c,a
        xor a
        jr .p
.n:     ld a,c
        or a
        ld a,PAL_UWC
        jr z,.p
        dec c
        ld a,PAL_UWE
.p:     ld (hl),a
        ld (de),a
        inc hl
        dec de
        djnz .l
        pop hl
        ret

; tx_load: the switches of the SETTINGS to where the game looks at them.  NZ: every
; mission but the lessons 1..10 (11..18 have their texts elsewhere, lescom.asm)
tx_sw:  ld hl,sw_aim
        ld de,aid_aim
        ld bc,SW_N
        ldir
        ld a,(tut_ov)
        ld hl,game_mode
        or (hl)
        ld (de),a               ; mx_on
        ret
        ASSERT mx_on == aid_aim+SW_N

; the switches as the difficulty wants them: 5, 6 on at the hard level only, 4 at
; the normal one too (Balázs 2026-12-27)
sw_def: ld a,(difficulty)
        and 2
        add a,a
        add a,a
        ld hl,sw_oil
        ld (hl),a               ; 8
        inc hl
        add a,a
        ld (hl),a               ; sw_dr: 16
        inc hl
        ld a,(difficulty)
        neg
        sbc a,a
        and 32
        ld (hl),a               ; sw_bow: 32
        ret

; "Az 1-3 valoszinusege is fuggjon a nehezsegi szinttol": A = row -> carry: this
; look (every 4 s) finds us, as often as the row says at this difficulty
LK_EAR      equ 0
LK_PERI     equ 3
LK_SURF     equ 6
look:   push hl
        ld hl,difficulty
        add a,(hl)
        ld hl,.t
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        call rnd                ; (HL kept)
        cp (hl)
        pop hl
        ret
.t:     db 64,128,192           ; a deafened hydrophone: 25 / 50 / 75 %
        db 16,32,64             ; the periscope: 6 / 12 / 25 %
        db 64,128,255           ; a boat on the surface: 25 / 50 / 100 %

rl_new: ld hl,rl_v
        ld b,RL_V
.z:     ld (hl),0
        inc hl
        djnz .z
        ret

; ---------------------------------------------------------------------
; IX = hunting escort -> A = its speed: full until 2 km from the place it
; looks at, then slow enough for its ASDIC, faster again for the run over
; us.  A boat on the surface is seen: full speed.  pr_v = in a pair.
hunt_kn:
        ld a,(pr_v)
        or a
        ret nz
        ld a,(sub_depth+1)
        cp 6
        jr c,.full
        ld a,(ix+SH_TIMER)
        or a
        jr nz,.run
        ld hl,(dt_d)
        ld a,h
        cp 2000/256
        jr nc,.full
        dec a                   ; under 256 m
        ld a,HUNT_SLOW
        ret p
.run:   ld a,HUNT_RUN
        ret
.full:  ld a,TY_HUNT
        jp ty_get

; HL = detection range (m) of the sub for the escort at IX
ECHO_HEAR   equ 2500
detect_range:
        call dt_base
        call eff_skill
        or a
        jr z,.o
        ld b,a
        push hl
        srl h
        rr l
        srl h
        rr l                    ; range/4
        ex de,hl
        pop hl
.sk:    add hl,de
        djnz .sk
.o:     ld a,(oil_on)           ; our oil on the water, by day, no high sea: the
        or a                    ; one that hunts us comes across it, about once
        ret z                   ; in four minutes
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        ret nz
        call rnd
        and 63
        ret nz
        call is_dark
        ret c
        ld a,(sea_state)
        cp 2
        ret nc
        ld hl,3000
        ret
; carry: night, as is_night in land.asm
is_dark:
        ld a,(tod_idx)
        cp 10
        ret c
        cp 41
        ccf
        ret

dt_base:
        ld a,(fired_t)
        or a
        ld hl,5000
        ret nz
        ld a,(sub_depth+1)
        cp 8                    ; the tower is out (7.4 m)
        jr nc,.sub
        push af
        ld a,LK_SURF
        call look
        jr c,.seen
        pop af
        jp dt_ear
.seen:  ld hl,(cur_vis)         ; surfaced: how much of our side they see
        srl h
        rr l
        ld de,800
        add hl,de
        ld a,(ix+SH_BRG+1)
        ld de,sub_head+1
        ex de,hl
        sub (hl)
        ex de,hl
        jp p,.a1
        neg
.a1:    cp 65                   ; 0 = from ahead or astern .. 64 = abeam
        jr c,.a2
        neg
        add a,128
.a2:    rrca
        rrca
        rrca
        rrca
        and 7
        add a,2                 ; 2/4 (up to 22 degrees), 3/4, 4/4, 5/4 (from 67)
        cp 6
        jr c,.a3
        dec a
.a3:    call quart
        pop af
        cp 6
        ret c
        srl h                   ; only the tower
        rr l
        ret
.sub:   call dt_ear
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(peri_up)
        or a
        ret z
        ld a,LK_PERI
        call look
        ret nc
        ; the periscope: vis/8 + 300 m at 3 - 5 knots and a slight sea
        push hl
        ld hl,(cur_vis)
        ld b,3
.v:     srl h
        rr l
        djnz .v
        ld de,300
        add hl,de
        call spd_abs
        ld b,2                  ; its feather: 2/4 to 2 knots, 4/4, 6/4 from 6
        cp 3
        jr c,.f
        ld b,4
        cp 6
        jr c,.f
        ld b,6
.f:     ld a,(sea_state)        ; calm +1/4, moderate -1/4, gale -2/4, at least 1/4
        cpl
        add a,2                 ; 1 - sea
        add a,b
        jr z,.o1
        jp p,.f1
.o1:    ld a,1
.f1:    call quart
        pop de                  ; whichever is more
        or a
        sbc hl,de
        add hl,de
        ret nc
        ex de,hl
        ret

; HL = HL / 4 * A (A > 0)
quart:  srl h
        rr l
        srl h
        rr l
        ex de,hl
        ld hl,0
        ld b,a
.l:     add hl,de
        djnz .l
        ret
spd_abs:
        ld a,(sub_spd+1)        ; knots
        bit 7,a
        ret z
        neg
        ret

; the escort's hydrophone and ASDIC: 350 + 160 * our knots (+700 hunting)
dt_ear: call spd_abs
        ld e,a
        ld d,0
        ld a,160
        call mul16x8
        ld de,350
        add hl,de
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.nh
        ld de,700
        add hl,de
.nh:    ld a,(echo_on)
        or a
        jr z,.ne
        ld de,ECHO_HEAR         ; the sounder's pings carry far
        add hl,de
.ne:    ld c,0                  ; C > 0: deafened, it does not hear us at every look
        ld a,(ix+SH_SPD+1)      ; its own noise: half from 18 knots, a quarter
        cp 18                   ; from 24
        jr c,.q
        inc c
        call .half
        cp 24
        call nc,.half
.q:     ld a,(dc_q)             ; its charges stirred up the water
        or a
        jr z,.d
        inc c
        call .half
.d:     ld a,c
        or a
        ld a,LK_EAR
        call nz,look
        jr c,.w
        inc c
        dec c
        jr z,.w
        ld hl,0
        ret
.w:
        call wx_sonar
        ld a,(sub_depth+1)
        cp 80
        ret c
.half:  srl h                   ; below the thermocline: half
        rr l
        ret

; HL = asdic range -> rough sea: x3/4, gale: x1/2
wx_sonar:
        ld a,(bt_on)            ; silent on the bottom (mex.asm): a quarter
        dec a
        jr nz,.w
        srl h
        rr l
        srl h
        rr l
.w:     ld a,(sea_state)
        cp 2
        ret c
        ld d,h
        ld e,l
        srl d
        rr e
        cp 3
        jr z,.half
        srl d
        rr e
        or a
        sbc hl,de
        ret
.half:  ex de,hl
        ret


; ---------------------------------------------------------------------
; a torpedo left the tube: every one lightens the bow for 8 s; the boat
; rises about 1 m each time unless it is flooded or dived against
rl_fire:
        ld a,(bow_sw)
        or a
        ret z
        ld a,(sub_depth+1)
        cp 6
        ret c
        ld a,(bt_on)            ; on the bottom
        or a
        ret nz
        ld hl,trim_t
        ld a,(hl)
        add a,8
        ld (hl),a
        ret
; HL = the target of the vertical speed (sim.asm), + = down
rl_vz:  ld a,(trim_t)
        or a
        ret z
        ld de,-32               ; m/256 s
        add hl,de
        ret

; once a game second (sim_tick)
rl_tick:
        ld hl,dc_q
        ld a,(hl)
        or a
        jr z,.t
        dec (hl)
.t:     ld hl,trim_t
        ld a,(hl)
        or a
        jr z,.t0
        dec (hl)
        cp 9                    ; two or more; TORPEDO AWAY stays for a second
        jr c,.oil               ; (300 frames, then its high byte is 0)
        ld a,(msg_timer+1)
        or a
        jr nz,.oil
        inc hl
        ld a,(hl)
        or a
        jr nz,.oil
        inc (hl)
        ld de,rl_bow_hu
        call .say
        jr .oil
.t0:    inc hl
        ld (hl),a
        ; oil: engine room or pressure hull under 50 per cent, until the repair
.oil:   ld a,(oil_sw)
        or a
        jr z,.o0
        ld a,(sec_cond+3)
        cp 50
        sbc a,a
        ld b,a
        ld a,(sec_cond+5)
        cp 50
        sbc a,a
        or b
        and 1
.o0:    ld hl,oil_on
        cp (hl)
        ld (hl),a
        jr z,.dr
        ld de,rl_oilx_hu
        or a
        jr z,.o1
        ld de,rl_oil_hu
.o1:    call .say
.dr:    ld a,(clk_sec)
        or a
        ret nz
        jp dr_min
.say:   call ov_lang
        ld a,2
        jp game_msg

; outside view -> A = seconds of the rising cloud (view2.asm .nb), 0 = none:
; the decoy, or the leak: always a few drops on their way
oil_look:
        ld a,(oil_t)
        or a
        ret nz
        ld a,(oil_on)
        or a
        ret z
        ld a,(clk_sec)
        and 7
        add a,2
        ret

; ---------------------------------------------------------------------
; Dead reckoning.  dr_x, dr_y = the place on our chart minus the true one.
; Every minute without a sight the current takes us 16 + 2 * knots metres
; the way dr_c, which swings slowly; at most 8 km.  A fix after 3 minutes:
; on the surface under an open sky and not in a gale, or with the coast
; near (seabed under 90 m) from the surface or through the periscope, not
; in fog.
dr_min: ld a,(dr_sw)
        or a
        jr nz,.on
        ld l,a
        ld h,a
        ld (dr_x),hl
        ld (dr_y),hl
        ret
.on:    ld a,(sub_depth+1)
        cp 6
        jr c,.up
        cp 15
        jr nc,.no
        ld a,(peri_up)
        or a
        jr z,.no
        ld a,(fog)
        dec a
        jr z,.no
        jr .land
.up:    ld a,(fog)
        dec a
        jr z,.no                ; fog
        inc a
        jr nz,.land             ; overcast, rain: no stars
        ld a,(sea_state)
        cp 3
        jr c,.yes
.land:  ld a,(floor_d)
        cp 90
        jr nc,.no
.yes:   ld hl,dr_n
        ld a,(hl)
        cp 3
        ret nc
        inc (hl)
        cp 2
        ret nz
        ld hl,(dr_x)
        ld de,(dr_y)
        push hl
        push de
        ld bc,0
        ld (dr_x),bc
        ld (dr_y),bc
        pop hl
        pop de
        call approx_dist
        ld a,h
        cp 2                    ; under 512 m: nothing to tell
        ret c
        push hl
        ld de,rl_fix_hu
        call rl_tick.say
        pop hl
        ld b,5
        call pnum
        ld de,rl_m
        jp pstr
.no:    xor a
        ld (dr_n),a
        call rnd
        and 15
        sub 8
        ld hl,dr_c
        add a,(hl)
        ld (hl),a
        call sin_a
        ld de,dr_x
        call .add
        ld a,(dr_c)
        call cos_a
        ld de,dr_y
; A = sine, DE = variable
.add:   push de
        push af
        call spd_abs
        add a,8
        add a,a
        ld l,a
        ld h,0
        pop af
        call mulsin
        pop de
        ex de,hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        ex de,hl
        add hl,bc               ; HL = new, DE = variable + 1
        ld a,h
        add a,8000/256
        cp 2*(8000/256)
        ret nc
        ex de,hl
        ld (hl),d
        dec hl
        ld (hl),e
        ret
rl_m:   db " M",0
; TAB chart: ESTIMATED while our place is only reckoned (black = gone)
dr_lbl: ld a,(dr_sw)
        or a
        ret z
        ld a,(dr_n)
        cp 3
        sbc a,a
        and 2
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld bc,12*256+27
        call at_panel
        ld de,rl_est_hu
        call ov_lang
        jp pstr

; HL = x, DE = y of what we see or are -> its place on our chart
dr_add: ld bc,(dr_x)
        add hl,bc
        ex de,hl
        ld bc,(dr_y)
        add hl,bc
        ex de,hl
        ret
; the other way: a place of the chart as seen from the true one
dr_sub: ld bc,(dr_x)
        or a
        sbc hl,bc
        ex de,hl
        ld bc,(dr_y)
        or a
        sbc hl,bc
        ex de,hl
        ret
; TAB chart: its origin (2 m units) moved while the ships are drawn, and back
dr_org: ld a,0xFF
        jr dr_orgx.f
dr_orgx:
        xor a
.f:     push af
        push bc
        push de
        push hl
        ld c,a
        ld hl,(dr_x)
        ld de,map_ox
        call .o
        ld hl,(dr_y)
        ld de,map_oy
        call .o
        pop hl
        pop de
        pop bc
        pop af
        ret
.o:     sra h
        rr l
        bit 0,c
        call nz,neg_hl
        push de
        ex de,hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        add hl,de
        ex de,hl
        pop hl
        ld (hl),e
        inc hl
        ld (hl),d
        ret
        INCLUDE "gen/ovs_real.inc"
