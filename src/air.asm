; =====================================================================
;  enemy aircraft (in-game overlay, DAT entry airc, ORG mis_tab in code3)
;  mis_tab / txt_buf / pal16 / spr_buf are only used before a mission
;  starts (mission table, briefing), so air_load (mission.asm) loads this
;  code over them for the game.  Called from code2 through yc_hl:
;  air3 (sim_tick, once a game second), mg3 (J burst hit), dp3 (the plane
;  and the harbour bomb bursts in the bridge / binocular / periscope view).
;  Four types (Balázs, 2026-12-16): CANT Z.506B floatplane, SM.79
;  Sparviero, Ju 88, Ju 87 Stuka; the Germans from January 1941 (career
;  mission 3).  A plane goes for us, for a friendly ship (fleet missions)
;  or, near Malta, for the harbour.  gun_tick (gun.asm) copies pa_st ..
;  pa_dist to code2 air_st .. air_dist every loop for the charts / radar.
; =====================================================================
F_AIR       equ 16              ; mission flag: heavy air attacks (missions.py AIR)
AIR_SEE     equ 12000           ; lookouts spot a plane (6 km until 2026-12-22, Balázs: "szólj korábban", "még mindig nincs elég idő")
HB_COL      equ 1               ; bursts / smoke: dark, they show over sky and land
HB_TIME     equ 200             ; harbour raid: 20 s of bursts, then smoke

air3:
        ld hl,hb_t
        ld a,(hl)
        or a
        jr z,.h0
        dec (hl)
.h0:    ld a,(tut_air)          ; a lesson's plane comes at once
        rra
        jr c,.ns
        ld a,(pa_st)
        or a
        jr nz,ar_act
        ; ---- a new plane?
.ns:    ld a,(game_mode)
        cp GM_TUT
        jr nz,.nt
        ld hl,tut_air           ; KIKÉPZÉS: bit 0 = send one, bits 1-2 = type
        ld a,(hl)
        srl a
        ret nc
        ld (hl),0
        and 3
        ld (pa_typ),a
        ld hl,ar_us
        jr fc_hl
.nt:    ld hl,ap_nt             ; a new plane? (subp.asm)
        jr fc_hl                ; (fell into fq_hl = SEG_VA until 2026-12-17)
; call HL in the subp overlay (page 3 = SEG_PN) or, fq_hl, in subq (page 3
; = SEG_VA); page 2 stays code3 + airc.  B is lost.
fq_hl:  ld a,SEG_VA
        jr fc_go
fc_hl:  ld a,SEG_PN
fc_go:  ld b,a
        ld a,(cur_p3)
        push af
        ld a,b
        call .s
        call .j
        pop af
.s:     ld (cur_p3),a
        out (0xB3),a
        ret
.j:     jp (hl)

; ---- a plane in the air
ar_act:
        cp 4
        jr nz,.fly
        ld a,(pa_alt)           ; shot down: falling into the sea
        sub 4
        jr c,.sea
        ld (pa_alt),a
        ret
.sea:   ld hl,pa_lt             ; then it sinks (dp3): gone after 12 s
        inc (hl)
        ld a,(hl)
        dec a                   ; it hit the water: one more shot down (air_k:
        jr nz,.s2               ; debriefing, patrol log; Balazs 2026-12-17)
        call pl_brg             ; a tall column where it went in (Balázs)
        ld (sh_tb),hl
        ld hl,(pa_dist)
        call spl_pl
        jp ev_air               ; trail.asm
.s2:    cp 12
        ret c
        xor a
        ld (pa_st),a
        ret
.fly:   cp 3                    ; A = pa_st
        jr z,.lv
        ld a,60
        ld (pa_alt),a
        ld a,(sub_depth+1)      ; on the surface we hear it coming, over our
        cp 6                    ; own diesels (Balazs 2026-12-17); its voice
        jr nc,.nh               ; only if free (gun, Lewis go first)
        ld a,(pa_dist+1)        ; louder as it comes nearer (Balazs):
        neg                     ; 60 - km*4 (~24 at 9 km)
        add a,60
        ld (sc_plane+3),a
        ld b,PAN_C
        ld a,FX_PLANE
        call snd_amb
.nh:
        call ar_tpos            ; approach: steer for the target's position
        jr c,.gone              ; (the ship is gone: fly on)
        ld hl,(pa_tx)
        ld de,(pa_x)
        or a
        sbc hl,de
        push hl
        ld hl,(pa_ty)
        ld de,(pa_y)
        or a
        sbc hl,de
        pop de
        push de
        push hl
        call approx_dist
        ld (ar_d),hl
        pop hl
        pop de
        call atan2
        ld a,h
        ld (pa_hd),a
        call ar_spd
        ld hl,(ar_d)
        or a
        sbc hl,de
        jr nc,ar_mv
        ld a,3                  ; over the target: bombs away
        ld (pa_st),a
        call ar_bomb
        jr ar_rel
.gone:  ld a,3
        ld (pa_st),a
.lv:    ld hl,pa_lt             ; flying away
        inc (hl)
        ld a,(hl)
        cp 50
        jr nz,.l2
        ld a,(pa_pass)          ; the floatplane turns back after ~3.5 km
        or a
        jr z,.l2
        xor a
        ld (pa_pass),a
        ld (pa_lt),a
        inc a
        ld (pa_st),a
        ld a,(pa_seen)
        or a
        jr z,ar_mv
        ld de,y_aturn
        ld a,2
        call rad_msg
        jr ar_mv
.l2:    cp 130                  ; ~9 km off its target: gone
        jr c,ar_mv
        ld hl,(pa_dist)
        ld a,h
        cp 9000/256
        jr c,ar_mv              ; still near us: keep flying
        xor a
        ld (pa_st),a
        ld (pa_seen),a
        ret
ar_mv:  call ar_spd             ; one game second along pa_hd
        push de
        ld a,(pa_hd)
        call sin_a
        ex de,hl
        call mulsin
        ld de,(pa_x)
        add hl,de
        ld (pa_x),hl
        ld a,(pa_hd)
        call cos_a              ; (sin_a / cos_a use HL)
        pop hl
        call mulsin
        ex de,hl
        ld hl,(pa_y)
        or a
        sbc hl,de
        ld (pa_y),hl
; distance and bearing from us (pa_dist, pa_brg); the lookouts' alarm
ar_rel:
        ld hl,(pa_x)
        ld de,(sub_x)
        or a
        sbc hl,de
        push hl
        ld hl,(pa_y)
        ld de,(sub_y)
        or a
        sbc hl,de
        pop de
        push de
        push hl
        call approx_dist
        ld (pa_dist),hl
        pop hl
        pop de
        call atan2
        call pl_set             ; pa_brg (convrep.asm)
        ld a,(pa_seen)
        or a
        ret nz
        ld a,(pa_st)
        cp 3
        ret nc
        ld hl,(pa_dist)
        ld de,AIR_SEE
        or a
        sbc hl,de
        ret nc
        ld hl,ar_spot           ; spotted: alarm (subc.asm, page 3 = SEG_VB),
        ld a,SEG_VB             ; then the lookouts' report (subp.asm;
        call fc_go              ; moved out
        ld hl,ar_spmsg          ; 2026-12-17 for room)
        jp fc_hl

; ---- bombs on the target
ar_bomb:
        ld a,(pa_tgt)
        or a
        jr z,.us
        inc a
        jr z,.harb
        call ar_ship            ; a friendly ship
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jr z,.hit
        call rnd                ; Force K's anti-aircraft guns
        cp 50
        jr nc,.hit
        ld a,4
        ld (pa_st),a
        ld de,y_afk
        ld a,1
        jp rad_msg
.hit:   ld a,(pa_typ)
        ld e,a
        ld d,0
        ld hl,ar_hitc
        add hl,de
        ld b,(hl)
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB            ; a submarine may get under in time
        jr nz,.h1
        srl b
.h1:    call rnd
        cp b
        ret nc
        call ar_shit
        ld a,(ix+SH_GUN)
        cp (ix+SH_HP)
        ld de,y_abomb
        jr c,.msg
        ld a,(ix+SH_TYPE)
        cp T_CRUISER            ; a cruiser limps home, others sink
        jr nz,.sk
        ld (ix+SH_STATE),AS_HOME
        jr .msg
.sk:    ld (ix+SH_STATE),ST_SINK
        ld (ix+SH_SINK),0
        ld (ix+SH_LOST),0xA5
        ld de,y_asunk
.msg:   ld a,2
        jp rad_msg
.us:    ld a,(sub_depth+1)      ; it sees us above 15 m keel depth
        cp 15
        ret nc
        jr ar_dmg
.harb:  ld a,HB_TIME            ; bursts and smoke over the harbour
        ld (hb_t),a
        ld a,FX_BOMB
        ld b,PAN_C
        call snd_play
        ld hl,15000
        call ar_pd
        jr nc,.hm
        ld de,y_ahrb
        ld a,2
        call rad_msg
.hm:    ld hl,1500              ; our boat in the harbour: dived (keel 8 m
        call ar_pd              ; or more) the bombers do not see her
        ret nc
        ld a,(sub_depth+1)
        cp 8
        ret nc
        call rnd
        cp 150
        ret nc
        jr ar_dmg

; a bomb hit on ship IX: flash, explosion (the big bombers' 2 hits)
ar_shit:
        ld (ix+SH_FLASH),20
        inc (ix+SH_GUN)
        ld a,(pa_typ)
        cp 2
        jr c,.s
        inc (ix+SH_GUN)
.s:     call pan_of_ship
        ld a,FX_BOMB
        jp snd_play

; our boat bombed (subq.asm q_dmg)
ar_dmg: ld hl,q_dmg
        jp fq_hl

; DE = speed of the type (m per game second)
ar_spd:
        ld a,(pa_typ)
        ld e,a
        ld d,0
        ld hl,ar_spds
        add hl,de
        ld e,(hl)
        ret

; pa_tx / pa_ty = the target's position now; carry: the ship is gone
ar_tpos:
        ld a,(pa_tgt)
        ld hl,(sub_x)
        ld de,(sub_y)
        or a
        jr z,.s
        inc a
        ld hl,PORT_X
        ld de,PORT_Y
        jr z,.s
        call ar_ship
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        ret c                   ; carry: empty slot or not a friend any more
        cp T_ALLYDD+1
        ccf
        ret c
        ld a,(ix+SH_STATE)
        cp ST_SINK
        scf
        ret z
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
.s:     ld (pa_tx),hl
        ld (pa_ty),de
        or a
        ret

; IX = ship slot pa_tgt - 1
ar_ship:
        ld a,(pa_tgt)
        dec a
        ld ix,ships
        ld de,SH_SIZE
        or a
.l:     ret z
        add ix,de
        dec a
        jr .l

; a friendly ship at sea within 20 km of us -> A = slot + 1 (NZ), Z: none.
; Force K waiting in the harbour is left to the harbour raids.
; a friend for the plane to bomb: subr.asm ar_pk (page 3 = SEG_VA; the
; trampoline loses A and the flags) -> A = pa_tgt, Z = none
ar_pick:
        ld hl,ar_pk
        call fq_hl
        ld a,(pa_tgt)
        or a
        ret

ar_n20: ld bc,20000             ; carry: |HL - DE| < BC
ar_nb:  or a
        sbc hl,de
        call abs_hl
        or a
        sbc hl,bc
        ret

; carry: we are within 8 km of the harbour
ar_near:
        ld hl,8000
; carry: we are within HL metres of the harbour
ar_pd:  push hl
        ld hl,(sub_x)
        ld de,PORT_X
        or a
        sbc hl,de
        push hl
        ld hl,(sub_y)
        ld de,PORT_Y
        or a
        sbc hl,de
        pop de
        call approx_dist
        pop de
        or a
        sbc hl,de
        ret

; SPACE in the Lewis-gun sight: the burst (subq.asm mq)
mg3:    ld hl,mq
        jp fq_hl

; Lewis sight, aiming aid on: the plane's range and bearing once the
; lookouts have it (gun.asm gs_draw; Balazs 2026-12-17: "az irányát is")
mt_air: ld a,(aid_aim)
        or a
        ret z
        ld a,(pa_st)
        dec a
        cp 2
        ret nc
        ld a,(pa_seen)
        or a
        ret z
        ld hl,(pa_dist)
        call gs_draw.pd
        call gs_draw.rl
        ld de,y_gbrg            ; "IRÁNY"
        call pstr
        ld a,(pa_brg)
        call deg_from_byte
        ld b,4
        call pnum
        ld a,CH_DEG
        jp pchar

; the plane in the picture (from plane.asm, 2026-12-17)
dp3:
        call hb_draw
        xor a                   ; pl_y 0: not in the picture (subq.asm mq)
        ld (pl_y),a
        inc a
        ld (pl_col),a
        ld a,(pa_st)
        or a
        ret z
        ld hl,(pa_dist)
        ld de,(cur_vis)
        or a
        sbc hl,de
        ret nc
        call pl_brg             ; relative bearing (16 bit, convrep.asm)
        ld de,(view_brg)
        or a
        sbc hl,de
        push hl                 ; x = 160 + rel/42 (x1) or rel/10 (x4)
        call abs_hl
        ld de,42
        ld a,(zoom)
        or a
        jr z,.z
        ld de,10
.z:     call div16
        ld de,170
        push hl
        or a
        sbc hl,de
        pop hl
        pop de
        ret nc                  ; outside the picture
        bit 7,d
        jr z,.r
        call neg_hl
.r:     ld de,160
        add hl,de
        ld (pl_x),hl
        ld hl,(pa_dist)         ; height above the horizon: grows closer
        ld de,250
        call div16
        ld a,l                  ; (rows 40 .. 52: at Lewis range the taller
        cp 12                   ; outlines clear the sight's text rows 12 .. 31,
        jr c,.y                 ; 2026-12-17 / 2026-12-21)
        ld a,12
.y:     ld b,a
        ld a,(pa_alt)
        cp 60
        jr nc,.al
        ld c,a                  ; falling: below the normal height
        ld a,60
        sub c
        srl a
        add a,b
        ld b,a
.al:    ld a,HORIZON-4-12
        add a,b
        cp HORIZON-1
        jr c,.y2
        ld a,(pa_lt)            ; in the sea: it goes down behind the column,
        add a,a                 ; two rows a second (Balázs 2026-12-27: "ráül
        add a,HORIZON-1         ; a vízre"; it was a row every 2 s)
.y2:    ld (pl_y),a
        ld hl,(pa_dist)         ; DE = d/8 + 1
        ld b,3
.d8:    srl h
        rr l
        djnz .d8
        inc hl
        ex de,hl
        ld a,(pa_typ)           ; half span in pixels at X1 = span*163/d
        add a,a
        ld c,a
        ld b,0
        ld hl,ar_span
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(zoom)
        or a
        jr z,.zs
        add hl,hl
        add hl,hl
.zs:    call div16
        ld a,h
        or a
        ld a,l
        jr z,.s3
        ld a,255                ; very close: it fills the view
.s3:    ld (pl_w),a
        ld hl,ar_shape          ; the entries of its outline
        ld a,(pa_typ)
        or a
        jr z,.row
        ld b,a
.sk:    ld a,(hl)               ; skip the earlier types
        inc hl
        cp 0x80
        jr nz,.sk
        djnz .sk
.row:   ld a,(hl)
        cp 0x80
        jp z,.fire
        inc hl
        ld c,a                  ; dy; the outline grows as it comes closer
        ld a,(pl_w)             ; (Balazs: "only a line"): K = (pl_w/16+1)/2,
        rlca                    ; so the outline shows from 16 px half span;
        rlca                    ; farther (K 0) only the one-unit bars, a
        rlca                    ; pixel high: the wing line
        rlca
        and 15
        inc a
        srl a
        ld e,a
        call pl_k
        ld d,a
        ld a,(pl_y)
        add a,d
        ld d,a                  ; the row
        ld c,(hl)               ; rows
        inc hl
        call pl_k               ; (Z: K 0)
        jr nz,.hk
        dec c
        jr nz,.skp
        inc a
.hk:    ld (pl_hl+1),a          ; rows * K pixels high
        ld a,d
        ld b,a
        cp HORIZON              ; under water: not drawn
        jr c,.dr
.skp:   inc hl
        inc hl
        jr .row
.dr:        ld c,(hl)               ; inner (eighths of the half span)
        inc hl
        push hl
        call pl_mul
        ld (pl_in),a
        pop hl
        ld c,(hl)               ; outer
        inc hl
        push hl
        call pl_mul
        ld (pl_out),a
        ld a,(pl_in)
        or a
        ld a,(pl_out)
        jr nz,.two
        call pl_bar             ; one bar x-o .. x+o
        jr .nx
.two:   ld hl,(pl_x)            ; two bars: x-o .. x-i and x+i .. x+o
        call pl_sub
        ex de,hl
        ld hl,(pl_x)
        ld a,(pl_in)
        call pl_sub
        inc hl
        push bc
        call pl_hl
        pop bc
        ld hl,(pl_x)
        ld a,(pl_in)
        call pl_add
        ex de,hl
        ld hl,(pl_x)
        ld a,(pl_out)
        call pl_add
        inc hl
        call pl_hl
.nx:    pop hl
        jp .row

; shot down (pa_st 4): flames and smoke as on a burning ship (fire.asm
; sf_one, Balázs: "lángoljon és füstöljön ... mint a hajók"): a hull of the
; plane's span, its "waterline" the horizon, its deck at the plane; once
; it is in the sea the flames go under with it and only smoke rises
.fire:
        ld a,(pa_st)
        cp 4
        ret nz
        ld a,(pl_w)
        ld c,a
        ld b,0
        ld hl,(pl_x)
        or a
        sbc hl,bc
        ld (rs_left),hl
        add a,a
        ld (rs_l),a
        ld a,12                 ; flames 4 rows, tongues 2 wide
        ld (rs_h),a
        ld a,HORIZON+1
        ld (rs_wl),a
        ld a,(pl_y)
        add a,5-HORIZON         ; deck = pl_y + 1
        ld (rs_off),a
        ld a,(pa_lt)            ; (not a ship: flames until it is in the sea)
        sub 1
        sbc a,a
        ld (sf_on),a
        ld ix,ar_spds+1         ; "type" >= T_DESTROYER: fixed fire places
        ld b,2
        jp sf_one.go

; A = K x C (K = E, 0 .. 8); Z if 0.  K 0 must not loop: djnz from
; B 0 ran 256 times per bar, and far planes made the game crawl
; (2026-12-22, Balázs: "nem reagál semmire és szaggat")
pl_k:   ld b,e
        inc b
        xor a
        jr .kz
.kl:    add a,c
.kz:    djnz .kl
        ret

; bomb bursts (first 20 s), then a smoke column over the harbour
hb_draw:
        ld a,(hb_t)
        or a
        ret z
        ld a,(title_mode)
        or a
        ret nz
        ld hl,PORT_X
        ld de,(sub_x)
        or a
        sbc hl,de
        push hl
        ld hl,PORT_Y
        ld de,(sub_y)
        or a
        sbc hl,de
        pop de
        push de
        push hl
        call approx_dist
        ld (ar_d),hl
        ld de,(cur_vis)
        or a
        sbc hl,de
        ccf
        jr c,.out               ; too far to see
        add hl,de
        ld de,300
        sbc hl,de               ; we are in it
.out:   pop hl
        pop de
        ret c
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de
        ld a,h
        add a,0x30
        cp 0x60
        ret nc                  ; not within +-67 degrees
        ld b,5                  ; X1: >> 5, X4: >> 3
        ld a,(zoom)
        or a
        jr z,.sh
        ld b,3
.sh:    sra h
        rr l
        djnz .sh
        ld de,160
        add hl,de
        ld (pl_x),hl
        ld hl,(ar_d)            ; height: 200 m seen from d, x4 zoomed
        ld b,3
.s8:    srl h
        rr l
        djnz .s8
        ex de,hl
        ld hl,6250              ; 200 m of smoke and dust
        ld a,(zoom)
        or a
        jr z,.z
        ld hl,25000
.z:     call div16
        ld a,h
        or a
        ld a,l
        jr z,.h
        ld a,60
.h:     cp 60
        jr c,.h1
        ld a,60
.h1:    cp 3
        jr nc,.h2
        ld a,3
.h2:    ld (pl_w),a             ; full height
        ld a,(hb_t)             ; first 20 s: bursts flicker up to it
        cp HB_TIME-20
        ld a,(pl_w)
        jr c,.s
        ld c,a
        srl c
        call rnd
        and c
        ld c,a
        ld a,(pl_w)
        sub c
.s:     ld c,a                  ; height
        ld a,(pl_w)             ; half width a quarter of it
        srl a
        srl a
        ld hl,(pl_x)
        jp hb_col               ; plane.asm

; ---- tables, by type: 0 CANT Z.506B, 1 SM.79, 2 Ju 88, 3 Ju 87
; outline seen nose on: entries (dy, rows, inner, outer); dy and rows in
; units of K = pl_w/32+1 pixels, inner/outer in 16ths of the half span
; (inner 0 = one bar), 0x80 ends each type (Balazs 2026-12-21: "ilyen
; bénán néz ki?" - was 5 one-unit bars in eighths)
ar_shape:
        ; CANT Z.506B: high wing, three engines, struts, two floats, fin
        db 0,1,0,16,  -1,3,0,2,  -1,3,5,7,  1,4,4,4,  5,2,3,7,  -6,5,0,0,  0x80
        ; SM.79: wing thick at the root, three engines, the hump, fin
        db 0,1,0,16,  1,1,0,9,  -1,3,5,7,  -1,4,0,2,  -3,2,0,1,  -7,4,0,0,  0x80
        ; Ju 88: wing, two big nacelles, glazed nose, tailplane, fin
        db 0,1,0,16,  -1,3,4,6,  -1,3,0,2,  1,1,0,7,  -2,1,0,3,  -7,5,0,0,  0x80
        ; Ju 87: inverted gull wing, spatted legs, fin
        db 1,1,0,6,  0,1,6,16,  -1,3,0,2,  2,3,4,5,  5,1,3,6,  -5,4,0,0,  0x80
pl_x:   dw 0
pl_y:   db 0
pl_w:   db 0
pl_in:  db 0
pl_col: db 1
ar_d:   dw 0
; the plane: pa_st .. pa_dist are copied to code2 (gun_tick)
pa_st:  db 0                    ; 0 none, 1 approaching, 3 leaving, 4 falling
pa_seen: db 0
pa_brg: db 0                    ; bearing from us
pa_alt: db 0
pa_dist: dw 0                   ; distance from us (m)
pa_typ: db 0
pa_tgt: db 0                    ; 0 us, 0xFF the harbour, else ship slot + 1
pa_hd:  db 0                    ; its course
pa_pass: db 0
pa_lt:  db 0                    ; seconds since it bombed
pa_x:   dw 0
pa_y:   dw 0
pa_tx:  dw 0
pa_ty:  dw 0
hb_t:   db 0                    ; harbour raid: bursts / smoke seconds left

