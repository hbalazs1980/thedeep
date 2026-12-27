; =====================================================================
;  our torpedoes: run, hit, fire (code2; moved from ships.asm 2026-12-16
;  to make room in page 0/1).  Called from ships_tick / sp_fire with
;  code2 mapped.
; =====================================================================
; ---------------------------------------------------------------------
pm3:    ld a,3                  ; message DE in red
        jp post_msg

; torpedo IX runs on for a second -> NZ: on land
; its exact course is +8 and a fraction in +0 (never 0): with the range left
; as a phase, the right share of its seconds is run one step of 1.4 degrees on
tp_go:  ld hl,5933              ; Mk VIII: 45 kn
        ld a,(ix+9)
        add a,(ix+0)
        ld a,(ix+8)
        adc a,0
        call move_obj
        call land_obj
        or a
        ret
; its range -> carry: run out
tp_run: ld l,(ix+9)
        ld h,(ix+10)
        ld de,23
        or a
        sbc hl,de
        ret c
        ld (ix+9),l
        ld (ix+10),h
        ret

torps_tick:
        ld hl,tp_fired
        ld a,(hl)
        or a
        jr z,.nf
        dec (hl)
.nf:
        ld ix,torps
        ld b,MAX_TORP
.lp:    push bc
        ld a,(ix+0)
        or a
        call nz,torp_one
        pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .lp
        ret

; torpedo: +0 active (ours: the fraction of its course), +2..+7 pos, +8 heading, +9,10 range, +11 dud
torp_one:
        bit 7,(ix+11)           ; an enemy submarine's torpedo
        jp nz,etorp_one
        bit 1,(ix+11)           ; erratic runner: the course wanders
        jr z,.str
        call rnd
        and 15
        sub 7
        add a,(ix+8)
        ld (ix+8),a
        bit 3,(ix+11)
        jr nz,.str
        ld a,(ix+9+1)
        cp 4570/256-1
        jr nc,.str              ; tell after about 250 m
        set 3,(ix+11)
        xor a                   ; not to be missed (Balázs 2026-12-25): real
        ld (time_scale),a       ; time, a bell, an entry in the log of the H
        ld a,FX_BELL            ; page, and its own colour on the chart (tp_col)
        ld b,PAN_C
        call snd_play
        ld de,m_errat
        ld hl,rl_frc
        inc (hl)
        push hl
        call pm3
        pop hl
        dec (hl)
.str:   call tp_go
        jr z,.sea
        ld de,m_tshore          ; ran onto the shore
        jr .gone
.sea:
        call tp_run
        jr nc,.rok
        ld de,m_miss
.gone:  ld (ix+0),0
        ld hl,th_end3           ; for the analysis (subd.asm)
        call zc_hl
        jp pm3
.rok:   ; hit test
        ld iy,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(iy+SH_TYPE)
        or a
        jp z,.nx
        ld a,(iy+SH_STATE)
        cp ST_SINK
        jp z,.nx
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
        call approx_dist
        ld a,h                  ; its nearest point (subc.asm)
        cp 2
        push hl
        ex de,hl
        ld hl,th_near3
        call c,zc_hl
        pop hl
        ld a,h
        cp 2
        jr nc,.nw
        push hl
        ex de,hl
        ld hl,wake_see          ; does she see its track? (tpear.asm)
        call yc_hl
        call c,wk_seen
        pop hl
.nw:
        ld a,(iy+SH_TYPE)
        cp T_HOSP               ; a protected ship: hit like a merchant
        jr z,.dp
        cp T_ESUB               ; an enemy submarine: only when surfaced
        jr nz,.ne
        ld a,(iy+SH_LOST)
        or a
        jr nz,.nx
        jr .dp
.ne:    cp T_ALLYSUB            ; own torpedoes pass friendly units
        jr nc,.nx
        cp T_DESTROYER          ; set deep: runs under the shallow escorts
        jr c,.dp
        bit 2,(ix+11)
        jr z,.dp
        push hl
        ld de,60
        or a
        sbc hl,de
        pop hl
        jr nc,.nx
        bit 4,(ix+11)
        jr nz,.nx
        set 4,(ix+11)
        push bc
        ld de,m_under
        call pm3
        pop bc
        jr .nx
.dp:    ld de,70
        ld a,(iy+SH_TYPE)
        cp T_DESTROYER
        jr c,.r
        cp T_HOSP
        jr z,.r
        cp T_DESTROYER          ; (until 2026-12-24 this test was missing: destroyers
        ld e,45                 ; had the torpedo boat's 35 m, hits near their ends ran by)
        jr z,.r
        ld e,35                 ; torpedo boat
.r:     ld a,e                  ; half the ship's length (hit_frac)
        ld (hf_r),a
        or a
        sbc hl,de
        jr nc,.nx
        pop bc
        call torp_hit
        ld hl,th_hit3
        call zc_hl
        ld hl,hit_alarm         ; the escorts search (tpear.asm)
        jp yc_hl
.nx:    pop bc
        ld de,SH_SIZE
        add iy,de
        dec b
        jp nz,.sl
        ret

wk_seen:                        ; IY = the escort that saw it
        push ix
        push iy
        pop ix
        call contact
        pop ix
        ret

; enemy torpedo (subd.asm es_fire): runs at 45 kn, hits us within 40 m
; if the keel is shallower than 15 m; the overlay tells what happened
etorp_one:
        call tp_go
        jr nz,.end
        call tp_run
        jr c,.end
        call obj_delta          ; DE = dx, HL = dy
        push de
        push hl
        call approx_dist
        ld (et_d),hl
        pop hl
        pop de
        res 6,(ix+11)           ; within 128 m: shown in the outside view
        push hl                 ; (Balazs: "lássuk a torpedót a külső nézetben")
        ld hl,(et_d)
        add hl,hl               ; within 128 m only: the along fits a byte
        ld a,h
        pop hl
        or a
        jr nz,.far
        call atan2              ; H = bearing
        ld a,(sub_head+1)
        neg
        add a,h
        call cos_a              ; along our hull: dist * cos(relative bearing)
        ld l,a
        ld a,(et_d)
        call smul8
        ld (ix+1),l             ; metres, + = ahead (|along| < 128)
        set 6,(ix+11)
        set 5,(ix+11)           ; has been close (lesson 10 waits for it)
.far:   ld hl,(et_d)
        ld de,40
        or a
        sbc hl,de
        ret nc
        ld a,(sub_depth+1)
        cp 15
        ret nc                  ; deep enough: it runs over the boat
        ld (ix+0),0
        ld hl,et_hit3
        jp zc_hl
.end:   ld (ix+0),0
        ld hl,et_pass3
        jp zc_hl

et_d:   dw 0

; IX = torpedo, IY = ship
torp_hit:
        ld (ix+0),0
        bit 0,(ix+11)
        jr z,.boom
        ld de,m_dud
        jp pm3
.boom:  push ix
        push iy
        pop ix
        call pan_of_ship
        ld a,FX_BOOM
        call snd_play
        pop ix
        ld (iy+SH_FLASH),30     ; flash + water column at the ship (land.asm ship_lights)
        ld hl,cld_bb            ; clouds and the column are grey beside the flash
        ld b,12                 ; from its first picture on (fire.asm fire_pal)
.g:     ld (hl),2
        inc hl
        djnz .g
        call hit_frac           ; where her hull and the track cross (below)
        call set_ping
        xor a
        ld (time_scale),a
        ld de,m_hit
        ld a,2
        call game_msg
        ; convoy scatters, escorts hunt
        ld a,1
        ld (conv_alert),a
        ld a,(iy+SH_TYPE)
        cp T_HOSP               ; a hospital ship: any hit is the end of the patrol
        jr z,.sunk
        ld c,(ix+11)            ; deep hit under a merchant's keel: breaks its back
        dec (iy+SH_HP)
        jr z,.sunk
        bit 2,c
        ret z
        ld a,(iy+SH_TYPE)
        cp T_DESTROYER
        ret nc
        dec (iy+SH_HP)
        ret nz
.sunk:  ld (iy+SH_STATE),ST_SINK
        ld (iy+SH_SINK),0
        ld e,(iy+SH_TONS)
        ld d,0
        ld hl,(score_t)
        add hl,de
        ld (score_t),hl
        ; she counts for the objective at once, like her tons (Balázs 2026-12-23:
        ; "még csak most írja, hogy keressem meg a konvojt": the last escort was
        ; still going down); in a lesson only when she is gone (ship_sinking)
        ld a,(game_mode)
        or a
        ret z
        ld a,(iy+SH_TYPE)
        cp T_ALLYSUB
        jr c,.ct
        cp T_ESUB
        ret c
        jr z,.ct
        ld a,T_HOSP             ; schooners in the place of the hospital ships
.ct:    ld e,a
        ld hl,kills
        add hl,de
        inc (hl)
        call ev_sunk            ; score_n
        ld (iy+SH_TX+1),0xFF    ; counted (never a real target position)
        ret

; our torpedo IX strikes ship IY -> A = the place on her hull, 1 = stern .. 128
; amidships .. 255 = bow: her centreline crossed with the torpedo's track, so
; it is right wherever we look from (Balázs 2026-12-24, PC: "nem a torpedó
; becsapódásának helyén van a robbanás"; it was the torpedo's course taken as
; a bearing from us, wrong as soon as the boat had moved since firing).
; P = ship -> torpedo, T = its course, H = the ship's: s = |P| sin(T-P) / sin(T-H)
hit_frac:
        call hf_dlt
        push de
        push hl
        call approx_dist
        ld a,l
        pop hl
        pop de
        push af
        call atan2
        ld b,h                  ; B = bearing of P
        jr hf_go
; ship IY -> torpedo IX: DE = dx, HL = dy
hf_dlt:
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(iy+3)
        ld d,(iy+4)
        call dsub
        push hl
        ld l,(ix+6)
        ld h,(ix+7)
        ld e,(iy+6)
        ld d,(iy+7)
        call dsub
        pop de
        ret
hf_go:  ld a,(ix+8)
        sub (iy+SH_HEAD)
        call sin_a
        ld c,a                  ; C = sin(T-H)
        ld a,(ix+8)
        sub b
        call sin_a
        ld e,a                  ; E = sin(T-P)
        call .abs
        ld d,a
        ld a,c
        call .abs
        cp 24
        jr c,.end               ; end on: the nearer end
        ld l,a
        ld a,c
        xor e
        ld c,a                  ; bit 7: aft
        pop af
        ld e,a
        push hl
        push bc
        call mul8x8_de          ; |P| * |sin|
        pop bc
        ex (sp),hl
        ld e,l
        ld a,(hf_r)             ; half length
        ld d,a
        push bc
        call mul8x8_de
        add hl,hl
        ld e,h                  ; |sin(T-H)| * half / 128
        ld d,0
        pop bc
        pop hl
        push bc                 ; (div16 loses BC)
        call div16              ; metres * 128 / half
        pop bc
        ld b,c
        ld a,h
        or a
        ld a,l
        jr nz,.cl
        cp 118
        jr c,.sg
.cl:    ld a,118
.sg:    bit 7,b
        jr z,.fw
        neg
.fw:    add a,128
        ret
.end:   pop af
        ld a,b
        sub (iy+SH_HEAD)
        add a,64                ; 0 .. 127: ahead of her middle
        ld b,a
        jr .cl
.abs:   or a
        ret p
        neg
        ret
hf_r:   db 70

; fire a torpedo (called from input)
fire_torpedo:
        ld a,(sub_depth+1)
        cp 21
        jr c,.dok
        ld de,m_toodeep
        jr .pm3
.dok:   ld hl,tubes
        ld b,4
.t:     ld a,(hl)
        cp 255
        jr z,.got
        inc hl
        djnz .t
        ld de,m_notube
.pm3:   jp pm3
.got:   ld (tube_ptr),hl
        ld ix,torps
        ld b,MAX_TORP
        ld de,TP_SIZE
.f:     ld a,(ix+0)
        or a
        jr z,.slot
        add ix,de
        djnz .f
        ret
.slot:  ld hl,(tube_ptr)
        ld (hl),0
        ld a,(reserve)
        or a
        jr z,.nores
        ld b,a
        ld a,(cr_rl)            ; reload time (s), by the crew (mex.asm)
        ld (hl),a
        ld a,(game_mode)        ; a lesson never runs out of torpedoes: 4 and 10
        cp GM_TUT               ; wait for a sinking, with all 8 gone they could
        jr z,.nores             ; not be finished (deep test 2026-12-24)
        ld a,b
        dec a
        ld (reserve),a
.nores: ld hl,sub_obj+2
        push ix
        pop de
        inc de
        inc de
        ld bc,6
        ldir
        ; direction: always the bow (Balázs 2026-12-21, his card "Igen, csak
        ; orrirányba": British boats fired ahead and aimed the whole boat)
        ld hl,0                 ; the view swings to the bow, so you see
        ld (peri_rel),hl        ; where it runs
        ld hl,(sub_head)
        ld (ix+8),h             ; exactly (tp_go; rounded to 1.4 degrees
        ld a,l                  ; until BUILD 315)
        or 1
        ld (ix+0),a
        ld (ix+9),low 4570      ; 5000 yards
        ld (ix+10),high 4570
        ld hl,tp_flags          ; train.asm (code3): dud, erratic, deep -> C
        call yc_hl
        ld (ix+11),c
        ld hl,th_fire3          ; subd.asm: for the analysis
        call zc_hl
        ld de,m_fire
        ld a,1
        call game_msg
        call ev_fire            ; who heard it; the route's event (trail.asm)
        ld a,FX_TORP
        ld b,PAN_C
        jp snd_play

; events for the replay (trail.asm).  Keep IX, IY.
; TAB chart: torpedo IX -> A = its colour (convrep.asm map_tp): an enemy's red,
; ours white (Balázs 2026-12-20), an erratic one sand once we know about it
tp_col: bit 7,(ix+11)
        ld a,3
        ret nz
        bit 3,(ix+11)
        ld a,1
        ret nz
        inc a
        ret

ev_fire:                        ; torp.asm: a torpedo left the tube
        ld a,60
        ld (tp_fired),a         ; lesson 4 (tut.asm)
        ld hl,1200              ; the escort that heard the tube (tpear.asm)
        call wx_sonar
        ex de,hl
        ld hl,ear_tube
        push ix
        call yc_hl
        call c,contact
        pop ix
        xor a
        jp rt_own

ev_sunk:                        ; IY = ship: counted as ours
        ld hl,score_n
        inc (hl)
        ld d,(iy+4)
        ld e,(iy+7)
        ld a,(iy+SH_TYPE)
        cp T_SCHOON
        jr z,.m
        cp T_DESTROYER
.m:     ld a,TE_MER
        jp z,rt_add
        jp c,rt_add
        inc a
        jp rt_add
