; =====================================================================
;  ships: convoys, escorts, torpedoes, depth charges
; =====================================================================
SH_TYPE  equ 0
SH_STATE equ 1
SH_X     equ 2      ; frac, lo, hi
SH_Y     equ 5
SH_HEAD  equ 8
SH_THEAD equ 9
SH_SPD   equ 10     ; kn 8.8
SH_HP    equ 32     ; hits it can take
SH_SINK  equ 12
SH_TX    equ 13     ; target x (m)
SH_TY    equ 15
SH_TIMER equ 17
SH_DROPS equ 18
SH_SEEN  equ 19
SH_DIST  equ 20     ; 16
SH_BRG   equ 22     ; 16
SH_OFFX  equ 24     ; station offset (signed m)
SH_OFFY  equ 26
SH_LOST  equ 28
SH_PING  equ 29
SH_TONS  equ 30
SH_GUN   equ 31     ; shell hits taken

T_FREIGHTER equ 1
T_TANKER    equ 2
T_DESTROYER equ 3
T_TORPBOAT  equ 4       ; Italian Spica-class torpedo boat (escort)
T_ALLYSUB   equ 5       ; own: U-class submarine of the 10th Flotilla
T_CRUISER   equ 6       ; own: Force K light cruiser
T_ALLYDD    equ 7       ; own: Force K destroyer
T_HOSP      equ 8       ; Italian hospital ship: protected, lit, sails alone
NTYPES      equ 8

; per-type data (8 bytes): turn/tick, accel (kn/256 per tick), hunt speed kn,
; depth-charge pattern, gun range (100 m), size (16 = destroyer-ish), hit points, flags
TY_TURN     equ 0
TY_ACC      equ 1
TY_HUNT     equ 2
TY_DCS      equ 3
TY_GUN      equ 4
TY_SIZE     equ 5
TY_HP       equ 6
TY_FLAGS    equ 7
TF_ESCORT   equ 1
TF_ALLY     equ 2
TF_HOSP     equ 4
ty_tab:
        db 2,0x10, 0,0,  0,16,1,0                 ; freighter (6-8000 GRT, ~9 kn)
        db 1,0x0C, 0,0,  0,18,2,0                 ; tanker (slow to turn and to speed up)
        db 5,0x40,32,6, 60,13,1,TF_ESCORT         ; destroyer (Soldati / Navigatori: 32+ kn)
        db 6,0x48,30,4, 45, 9,1,TF_ESCORT         ; torpedo boat (Spica: 34 kn design)
        db 2,0x20,10,0,  0, 7,1,TF_ALLY           ; U-class submarine
        db 3,0x30,30,0,110,19,3,TF_ALLY           ; Arethusa-class light cruiser
        db 5,0x40,32,0, 60,13,2,TF_ALLY           ; L-class destroyer
        db 2,0x10, 0,0,  0,20,2,TF_HOSP           ; hospital ship (converted liner, ~12 kn)

; IY = ship -> A = shell hits (12-pounder equivalents) that sink it
gun_limit:
        ld a,(iy+SH_TYPE)
        cp T_TORPBOAT
        ld a,3
        ret z
        ld a,(iy+SH_TYPE)
        cp T_DESTROYER
        ld a,5
        ret z
        ld a,(iy+SH_TYPE)
        cp T_CRUISER
        ld a,12
        ret z
        ld a,8
        ret

; A = field -> A = value for the ship at IX (preserves BC, DE, HL)
ty_get:
        push hl
        push de
        ld e,a
        ld a,(ix+SH_TYPE)
        dec a
        add a,a
        add a,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        ld hl,ty_tab
        add hl,de
        ld a,(hl)
        pop de
        pop hl
        ret
; Z flag set if the ship at IX has flag bit(s) A
ty_flag:
        push bc
        ld c,a
        ld a,TY_FLAGS
        call ty_get
        and c
        pop bc
        ret

ST_CRUISE   equ 0
ST_HUNT     equ 1
ST_SINK     equ 2

; patrol area: 64 x 64 km since 2026-12 (metres 0..64000, deltas via dsub)
PORT_X      equ 4000
PORT_Y      equ 61000


; ---------------------------------------------------------------------
; helpers
; IX = object: DE = obj.x - sub.x, HL = obj.y - sub.y (metres, signed)
obj_delta:
        ld l,(ix+3)
        ld h,(ix+4)
        ld de,(sub_x)
        call dsub
        push hl
        ld l,(ix+6)
        ld h,(ix+7)
        ld de,(sub_y)
        call dsub
        pop de
        ret

; IX = ship: DE = tx - x, HL = ty - y
tgt_delta:
        ld l,(ix+SH_TX)
        ld h,(ix+SH_TX+1)
        ld e,(ix+3)
        ld d,(ix+4)
        call dsub
        push hl
        ld l,(ix+SH_TY)
        ld h,(ix+SH_TY+1)
        ld e,(ix+6)
        ld d,(ix+7)
        call dsub
        pop de
        ret

; turn ship heading toward A by at most C per tick
turn_toward:
        ld b,a
        xor a                   ; TY_TURN = 0
        call ty_get
        ld c,a
        ld a,b
        sub (ix+SH_HEAD)        ; signed difference
        jr z,.done
        jp m,.neg
        cp c
        jr c,.add
        ld a,c
.add:   add a,(ix+SH_HEAD)
        ld (ix+SH_HEAD),a
.done:  ret
.neg:   neg
        cp c
        jr c,.sub
        ld a,c
.sub:   ld b,a
        ld a,(ix+SH_HEAD)
        sub b
        ld (ix+SH_HEAD),a
        ret

; approach speed: HL = target kn 8.8, step 0x40 per tick
speed_toward:
        ld (st_t),hl
        ld a,TY_ACC
        call ty_get
        ld c,a
        ld b,0
        ld e,(ix+SH_SPD)
        ld d,(ix+SH_SPD+1)
        or a
        sbc hl,de
        ret z
        bit 7,h
        jr nz,.dec
        inc bc
        or a
        sbc hl,bc
        jr c,.set
        dec bc
        ex de,hl
        add hl,bc
        jr .st
.dec:   add hl,bc
        bit 7,h
        jr z,.set
        ex de,hl
        or a
        sbc hl,bc
        jr .st
.set:   ld hl,(st_t)
.st:    ld (ix+SH_SPD),l
        ld (ix+SH_SPD+1),h
        ret

; move ship one tick: d88 = spd88 * 132 >> 8
ship_move:
        ld l,(ix+SH_SPD)
        ld h,(ix+SH_SPD+1)
        ld a,132
        call mulfrac
        ld a,(ix+SH_HEAD)
        call move_obj
        jp ship_land

; ---------------------------------------------------------------------
; spawn a convoy
convoy_spawn:
        ld hl,conv_num
        inc (hl)
        ld a,(mis_rec+MR_CFG)   ; free patrol setup: fixed convoy size
        and 7
        jr z,.grow
        dec a
        ld (hl),a
.grow:
        xor a
        ld (rep_on),a
        ld (atk_sig),a
        ld (conv_alert),a
        ld (conv_seen),a
        ; clear ships
        ld hl,ships
        ld bc,CONV_SLOTS*SH_SIZE
.clr:   ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.clr
        ; direction
        call rnd
        and 3
        ld b,a
        ld a,(mis_rec+MR_CDIR)
        cp 4
        jr c,.dm
        ld a,b
.dm:    ld (cs_dir),a
        call rnd
        and 31
        sub 16
        ld b,a                  ; heading variation
        call rnd
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; 0..32640
        ld de,16000
        add hl,de               ; cross position 16000..48640
        ex de,hl
        ld ix,conv_obj
        xor a
        ld (ix+2),a
        ld (ix+5),a
        ld a,(cs_dir)
        or a
        jr nz,.d1
        ; W -> E
        ld hl,2400
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld a,64
        jr .dset
.d1:    dec a
        jr nz,.d2
        ; E -> W
        ld hl,62600
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld a,192
        jr .dset
.d2:    dec a
        jr nz,.d3
        ; N -> S
        ld hl,2400
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+3),e
        ld (ix+4),d
        ld a,128
        jr .dset
.d3:    ; S -> N
        ld hl,62600
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+3),e
        ld (ix+4),d
        xor a
.dset:  add a,b
        ld (conv_head),a
        ld (cs_base),a
        call rnd
        and 3
        add a,7
        ld h,a
        ld l,0
        ld a,(mis_rec+MR_CSPD)
        or a
        jr z,.rs
        ld h,a
.rs:    ld (conv_spd),hl
        ld hl,500
        ld (conv_zig),hl
        ; number of merchants: 2 + conv_num (max 5)
        ld a,(conv_num)
        inc a
        cp 6
        jr c,.nm
        ld a,5
.nm:    ld (cs_nm),a
        ; escorts: 1 + conv_num/2 (max 3)
        ld a,(conv_num)
        srl a
        inc a
        cp 4
        jr c,.ne
        ld a,3
.ne:    ld (cs_ne),a
        ld a,(game_mode)
        cp GM_FREE
        jr z,.cnt
        ld a,(mis_rec+MR_NM)
        ld (cs_nm),a
        ld a,(mis_rec+MR_NE)
        ld (cs_ne),a
        xor a
        ld b,a
        ld a,(mis_rec+MR_TYPE)
        cp MT_TANK
        jr nz,.ft
        ld a,(mis_rec+MR_GOAL)
        ld b,a
.ft:    ld a,b
        ld (cs_ft),a
.cnt:   ; create ships
        ld ix,ships
        ld iy,form_merchant
        ld a,(cs_nm)
        or a
        jr z,.mkd
        ld b,a
.mk:    push bc
        ld a,(cs_ft)
        or a
        jr z,.nft
        dec a
        ld (cs_ft),a
        ld a,T_TANKER
        jr .tk
.nft:   call rnd
        cp 80
        ld a,T_TANKER
        jr c,.tk
        ld a,T_FREIGHTER
.tk:    call place_ship
        pop bc
        ld de,SH_SIZE
        add ix,de
        ld de,4
        add iy,de
        djnz .mk
.mkd:   ld iy,form_escort
        ld a,(cs_ne)
        or a
        ret z
        ld b,a
.me:    push bc
        ; the Italian escort forces relied heavily on torpedo boats
        call rnd
        cp 110
        ld a,T_TORPBOAT
        jr c,.mt
        ld a,T_DESTROYER
.mt:    call place_ship
        pop bc
        ld de,SH_SIZE
        add ix,de
        ld de,4
        add iy,de
        djnz .me
        ret

; A = type, IX = ship slot, IY -> (along, across) words
place_ship:
        ld (ix+SH_TYPE),a
        ld (ix+SH_STATE),ST_CRUISE
        ld c,a
        ld a,TY_HP
        call ty_get
        ld (ix+SH_HP),a
        ; tonnage (hundreds)
        ld a,c
        cp T_TORPBOAT
        ld a,7                  ; Spica: ~700 t
        jr z,.tn
        ld a,c
        cp T_DESTROYER
        ld a,17                 ; Soldati: ~1700 t
        jr z,.tn
        ld a,c
        cp T_TANKER
        jr z,.tt
        call rnd
        and 15
        add a,42
        jr .tn
.tt:    call rnd
        and 15
        add a,78
.tn:    ld (ix+SH_TONS),a
        ld a,(conv_head)
        ld (ix+SH_HEAD),a
        ld hl,(conv_spd)
        ld (ix+SH_SPD),l
        ld (ix+SH_SPD+1),h
        ; offset = rotate(along, across) by heading
        ld l,(iy+0)
        ld h,(iy+1)
        ld (ro_al),hl
        ld l,(iy+2)
        ld h,(iy+3)
        ld (ro_ac),hl
        ld a,(conv_head)
        call rot_off            ; DE = dx, HL = dy
        ld (ix+SH_OFFX),e
        ld (ix+SH_OFFX+1),d
        ld (ix+SH_OFFY),l
        ld (ix+SH_OFFY+1),h
        ; position = centre + offset
        push hl
        ld hl,(conv_obj+3)
        add hl,de
        ld (ix+3),l
        ld (ix+4),h
        pop de
        ld hl,(conv_obj+6)
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        xor a
        ld (ix+2),a
        ld (ix+5),a
        call rnd
        and 31
        ld (ix+SH_PING),a
        ret

; rotate (ro_al along, ro_ac across) by heading A -> DE = dx, HL = dy
; dx = al*sin + ac*cos ; dy = -al*cos + ac*sin
rot_off:
        ld (ro_h),a
        call sin_a
        ld hl,(ro_al)
        call smul               ; al*sin
        push hl
        ld a,(ro_h)
        call cos_a
        ld hl,(ro_ac)
        call smul               ; ac*cos
        pop de
        add hl,de
        push hl                 ; dx
        ld a,(ro_h)
        call sin_a
        ld hl,(ro_ac)
        call smul               ; ac*sin
        push hl
        ld a,(ro_h)
        call cos_a
        ld hl,(ro_al)
        call smul               ; al*cos
        pop de
        ex de,hl
        or a
        sbc hl,de
        pop de
        ret

; HL signed * A signed / 128 -> HL
smul:
        bit 7,h
        jr z,.p
        push af
        call neg_hl
        pop af
        call mulsin
        jp neg_hl
.p:     jp mulsin

form_merchant:
        dw 0,0, 0,-700, 0,700, -800,-350, -800,350
form_escort:
        dw 1600,0, -300,-1500, -300,1500, -1800,0

; ---------------------------------------------------------------------
; per tick
ships_tick:
        ld a,(fk_eng)           ; Force K action fades unless renewed
        or a
        jr z,.fk
        dec a
        ld (fk_eng),a
.fk:    ; convoy centre & zigzag
        call convoy_tick
        ld a,(fired_t)
        or a
        jr z,.nf
        dec a
        ld (fired_t),a
.nf:    ld ix,ships
        ld b,MAX_SHIPS
.lp:    push bc
        ld a,(ix+SH_TYPE)
        or a
        call nz,ship_tick
        pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .lp
        call torps_tick
        jp dcs_tick

convoy_tick:
        ; any convoy ship alive?
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.any:   ld a,(ix+SH_TYPE)
        or a
        jr nz,.alive
        add ix,de
        djnz .any
        ; none: wait then spawn
        ld hl,(conv_wait)
        ld a,h
        or l
        jr z,.spawn
        dec hl
        ld (conv_wait),hl
        ret
.spawn: ld hl,900
        ld (conv_wait),hl
        call convoy_spawn
        jr msg_convoy
.alive: ; move centre
        ld ix,conv_obj
        ld hl,(conv_spd)
        ld a,132
        call mulfrac
        ld a,(conv_head)
        call move_obj
        call conv_land
        ld ix,conv_obj
        ; zigzag
        ld hl,(conv_zig)
        dec hl
        ld (conv_zig),hl
        ld a,h
        or l
        ret nz
        ld hl,420
        ld (conv_zig),hl
        call rnd
        and 31
        sub 16
        ld b,a
        ld a,(cs_base)
        add a,b
        ld (conv_head),a
        ret

msg_convoy:
        ld ix,conv_obj
        call obj_delta
        call atan2
        ld a,h
        call deg_from_byte      ; HL = degrees
        push hl
        ld de,m_convoy
        ld a,1
        call game_msg
        ld a,' '
        call pchar
        pop hl
        ld b,3
        call pnum0
        ld a,CH_DEG
        call pchar
        xor a
        ld (time_scale),a
        ld a,FX_BEEP
        ld b,PAN_C
        jp snd_play

; A = byte angle -> HL = degrees 0..359  (A*360/256)
deg_from_byte:
        ld e,a
        ld d,0
        ld a,180
        call mul16x8
        add hl,hl
        ld l,h
        ld h,0
        ret nc
        inc h
        ret

; ---------------------------------------------------------------------
; IX = ship
ship_tick:
        ; delta to sub, distance, bearing cache (bearing for map/hydrophone)
        ; under strong time warp only every 4th second (saves CPU time)
        ld a,(time_scale)
        cp 3
        jr c,.ts
        ld a,(clk_sec)
        and 3
        jr nz,.cached
        jr .full
.ts:    ; ships beyond 4 km: every other second (odd/even slots alternate)
        ld a,(ix+SH_DIST+1)
        cp 16
        jr c,.full
        ld a,ixl
        rrca
        ld b,a
        ld a,(clk_sec)
        xor b
        and 1
        jr nz,.cached
.full:  call obj_delta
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
.cached:
        call ship_seen_check
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jp z,ship_sinking
        ; out of map?
        ld l,(ix+3)
        ld h,(ix+4)
        call .outchk
        jr c,.gone
        ld l,(ix+6)
        ld h,(ix+7)
        call .outchk
        jr c,.gone
        ld a,TF_ALLY
        call ty_flag
        jp nz,ally_tick
        ld a,(ix+SH_TYPE)
        cp T_HOSP
        jp z,hosp_tick
        call enemy_gun
        ld a,TF_ESCORT
        call ty_flag
        jp nz,destroyer_tick
        jp merchant_tick
.gone:  ld (ix+SH_TYPE),0
        ; last ship leaving?
        ret
.outchk: ; carry if HL outside 600..65400
        ld de,600
        or a
        sbc hl,de
        ret c
        ld de,65400-600
        or a
        sbc hl,de
        ccf
        ret

ship_seen_check:
        ld (ix+SH_SEEN),0
        ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        ; visual?
        call can_see
        jr z,.hyd
        call ship_vis
        or a
        sbc hl,de
        jr c,.hyd
        ld (ix+SH_SEEN),1
        ret
.hyd:   ld hl,7000
        or a
        sbc hl,de
        ret c
        ld (ix+SH_SEEN),2
        ret

; NZ if periscope/bridge view available
can_see:
        ld a,(sub_depth+1)
        cp 6
        jr c,.yes
        cp 15
        jr nc,.no
        ld a,(peri_up)
        or a
        ret
.yes:   or 1
        ret
.no:    xor a
        ret

ship_sinking:
        ; slow down
        ld hl,0
        call speed_toward
        call ship_move
        ld a,(ix+SH_SINK)
        add a,2
        ld (ix+SH_SINK),a
        cp 250
        ret c
        ld a,TF_ALLY
        call ty_flag
        jr nz,.ally
        ld a,(ix+SH_LOST)
        cp 0xA5                 ; sunk by a friendly unit
        jr z,.team
        ld a,(ix+SH_TYPE)
        cp T_HOSP
        jr z,.hosp
        ld e,(ix+SH_TYPE)
        ld d,0
        ld hl,kills
        add hl,de
        inc (hl)
        ld (ix+SH_TYPE),0
        ld hl,score_n
        inc (hl)
        ld de,m_sunk
        ld a,2
        jp post_msg
.team:  ld (ix+SH_TYPE),0
        ld e,(ix+SH_TONS)
        ld d,0
        ld hl,(team_t)
        add hl,de
        ld (team_t),hl
        ret
.hosp:  ld (ix+SH_TYPE),0       ; a hospital ship sunk: court martial
        ld a,4
        ld (mis_result),a
        ld de,m_hosp
        ld a,2
        jp game_msg
.ally:  ld (ix+SH_TYPE),0
        ld de,m_fsunk
        ld a,2
        jp game_msg

merchant_tick:
        ld a,(conv_alert)
        or a
        jr nz,.flee
        ; station = centre + offset
        ld hl,(conv_obj+3)
        ld e,(ix+SH_OFFX)
        ld d,(ix+SH_OFFX+1)
        add hl,de
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld hl,(conv_obj+6)
        ld e,(ix+SH_OFFY)
        ld d,(ix+SH_OFFY+1)
        add hl,de
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        call tgt_delta
        push de
        push hl
        call approx_dist
        ld de,200
        or a
        sbc hl,de
        pop hl
        pop de
        jr c,.onst
        call atan2
        ld a,h
        ld c,2
        call turn_toward
        ld hl,(conv_spd)
        ld de,0x200
        add hl,de
        jr .spd
.onst:  ld a,(conv_head)
        ld c,2
        call turn_toward
        ld hl,(conv_spd)
.spd:   call speed_toward
        jp ship_move
.flee:  ; scattered: keep own heading, full speed
        ld hl,(conv_spd)
        ld de,0x300
        add hl,de
        call speed_toward
        jp ship_move

; ---------------------------------------------------------------------
destroyer_tick:
        ; ramming
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,45
        or a
        sbc hl,de
        jr nc,.noram
        ld a,(sub_depth+1)
        cp 12
        jr nc,.noram
        ld a,(clk_sec)          ; at most every 4 game s (also during a depth-charge run)
        and 3
        jr nz,.noram
        ld c,1                  ; the tower: periscope (<25%) and radio go first
        ld a,30
        call add_damage_z
        ld a,12                 ; the blow forces the boat under the keel (one hit per pass)
        ld (sub_depth+1),a
        ld de,m_ram
        ld a,2
        call game_msg
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
.noram:
        ; detection every 4 ticks (staggered)
        ld a,(clk_sec)
        add a,(ix+SH_PING)
        and 3
        jr nz,.nodet
        call detect_range       ; HL = range
        ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        or a
        sbc hl,de
        jr c,.nocontact
        call contact
        jr .nodet
.nocontact:
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.nodet
        inc (ix+SH_LOST)
        ld a,(ix+SH_LOST)
        cp 50
        jr c,.nodet
        ld (ix+SH_STATE),ST_CRUISE
        ld de,m_lost
        ld a,3
        call game_msg
.nodet:
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jp nz,.cruise
        ; ---- hunting ----
        ; asdic ping
        dec (ix+SH_PING)
        jp p,.np
        ld (ix+SH_PING),30
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,7000
        or a
        sbc hl,de
        jr nc,.np
        call pan_of_ship
        xor a                   ; FX_PING = 0
        call snd_play
.np:    ld a,(ix+SH_TIMER)
        or a
        jr z,.steer
        dec (ix+SH_TIMER)
        cp 25
        jr nc,.drop             ; run straight while dropping/passing
.steer: call tgt_delta
        push de
        push hl
        call approx_dist
        ld (dt_d),hl
        pop hl
        pop de
        call atan2
        ld a,h
        ld c,5
        call turn_toward
        ; close to target: start a pattern
        ld hl,(dt_d)
        ld de,140
        or a
        sbc hl,de
        jr nc,.drop
        ld a,(ix+SH_TIMER)
        or a
        jr nz,.drop
        ld a,TY_DCS
        call ty_get
        ld (ix+SH_DROPS),a
        ld (ix+SH_TIMER),50
.drop:  ld a,(ix+SH_DROPS)
        or a
        jr z,.fast
        ld a,(clk_sec)
        and 1
        jr nz,.fast
        dec (ix+SH_DROPS)
        call drop_charge
.fast:  ld a,TY_HUNT
        call ty_get
        ld h,a
        ld l,0
        call speed_toward
        jp ship_move
.cruise:
        ; Force K in action: the escorts turn against it
        ld a,(fk_eng)
        or a
        jr z,.nofk
        ld hl,(fk_x)
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld hl,(fk_y)
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        call tgt_delta
        call atan2
        ld a,h
        call turn_toward
        ld a,TY_HUNT
        call ty_get
        ld h,a
        ld l,0
        call speed_toward
        jp ship_move
.nofk:  ; station keeping like merchants
        ld hl,(conv_obj+3)
        ld e,(ix+SH_OFFX)
        ld d,(ix+SH_OFFX+1)
        add hl,de
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld hl,(conv_obj+6)
        ld e,(ix+SH_OFFY)
        ld d,(ix+SH_OFFY+1)
        add hl,de
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        call tgt_delta
        push de
        push hl
        call approx_dist
        ld de,300
        or a
        sbc hl,de
        pop hl
        pop de
        jr c,.onst
        call atan2
        ld a,h
        ld c,4
        call turn_toward
        ld hl,(conv_spd)
        ld de,0x800
        add hl,de
        jr .cspd
.onst:  ld a,(conv_head)
        ld c,3
        call turn_toward
        ld hl,(conv_spd)
.cspd:  call speed_toward
        jp ship_move

; contact with the sub: set target with error
contact:
        ld (ix+SH_LOST),0
        ; error = rnd signed * dist/512
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l                    ; dist/16
        call rnd
        and 7
        sub 4
        ld b,a
        call .err
        ld de,(sub_x)
        add hl,de
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        call rnd
        and 7
        sub 4
        ld b,a
        call .err
        ld de,(sub_y)
        add hl,de
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        ret z
        ld (ix+SH_STATE),ST_HUNT
        ld (ix+SH_TIMER),0
        ld a,(conv_alert)
        or a
        jr nz,.nomsg
        ld de,m_detected
        ld a,2
        call game_msg
        xor a
        ld (time_scale),a
.nomsg: ret
; HL = magnitude, B = signed small factor -> HL = HL*B/4 (signed)
.err:   ld a,b
        or a
        jr z,.zero
        ld d,h
        ld e,l
        ld hl,0
        bit 7,b
        jr nz,.neg
.pl:    add hl,de
        djnz .pl
        jr .q
.neg:   ld a,b
        neg
        ld b,a
.nl:    or a
        sbc hl,de
        djnz .nl
.q:     sra h
        rr l
        sra h
        rr l
        ret
.zero:  ld hl,0
        ret

; HL = detection range (m) of the sub for the escort at IX
detect_range:
        call detect_range0
        call eff_skill
        or a
        ret z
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
        ret
; enemy skill of the mission, shifted by the difficulty (-1 / 0 / +1), 0..5
eff_skill:
        ld a,(difficulty)
        dec a
        ld b,a
        ld a,(mis_rec+MR_SKILL)
        add a,b
        jp p,.p
        xor a
.p:     cp 6
        ret c
        ld a,5
        ret
detect_range0:
        ld a,(fired_t)
        or a
        jr z,.nf
        ld hl,5000
        ret
.nf:    ld a,(sub_depth+1)
        cp 6
        jr nc,.sub
        ; surfaced
        ld hl,(cur_vis)
        srl h
        rr l
        ld de,800
        add hl,de
        ret
.sub:   cp 15
        jr nc,.deep
        ld a,(peri_up)
        or a
        jr z,.deep
        ld hl,(cur_vis)
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l                    ; vis/8
        ld de,300
        add hl,de
        ret
.deep:  ; sonar: 350 + 160*speed_kn (+700 when hunting: active asdic)
        ld a,(sub_spd+1)
        bit 7,a
        jr z,.ps
        neg
.ps:    ld e,a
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
.ne:    call wx_sonar
        ld a,(sub_depth+1)
        cp 80
        ret c
        srl h                   ; below the thermocline: half
        rr l
        ret

; B = pan for ship IX relative to the sub heading
ECHO_HEAR equ 2500
pan_of_ship:
        ld a,(ix+SH_BRG+1)
        ld hl,sub_head+1
        sub (hl)
        ld b,PAN_C
        cp 16
        ret c
        cp 240
        ret nc
        ld b,PAN_R
        cp 128
        ret c
        ld b,PAN_L
        ret

; escort IX drops a depth charge at its position
drop_charge:
        ld iy,dcs
        ld b,MAX_DC
        ld de,DC_SIZE
.f:     ld a,(iy+0)
        or a
        jr z,.got
        add iy,de
        djnz .f
        ret
.got:   ld (iy+0),1
        ld a,(ix+3)
        ld (iy+1),a
        ld a,(ix+4)
        ld (iy+2),a
        ld a,(ix+6)
        ld (iy+3),a
        ld a,(ix+7)
        ld (iy+4),a
        ld (iy+5),0             ; current depth
        ; set depth: actual sub depth +- error if contact fresh
        ld a,(ix+SH_LOST)
        cp 4
        jr nc,.guess
        call rnd
        and 31
        sub 16
        ld b,a
        ld a,(sub_depth+1)
        add a,b
        jr .sd
.guess: call rnd
        and 127
        add a,20
.sd:    cp 12
        jr nc,.ok
        ld a,12
.ok:    cp 240
        jr c,.ok2
        ld a,240
.ok2:   ld (iy+6),a
        ld a,(dc_msg_t)
        or a
        ret nz
        ld a,60
        ld (dc_msg_t),a
        ld de,m_dc
        ld a,2
        call game_msg
        call pan_of_ship
        ld a,FX_SPLASH
        jp snd_play

; ---------------------------------------------------------------------
dcs_tick:
        ld a,(dc_msg_t)
        or a
        jr z,.nm
        dec a
        ld (dc_msg_t),a
.nm:    ld iy,dcs
        ld b,MAX_DC
.lp:    push bc
        ld a,(iy+0)
        or a
        call nz,dc_one
        pop bc
        ld de,DC_SIZE
        add iy,de
        djnz .lp
        ret

dc_one:
        ld a,(iy+5)
        add a,5
        ld (iy+5),a
        cp (iy+6)
        ret c
        ; explode
        ld (iy+0),0
        ld l,(iy+1)
        ld h,(iy+2)
        ld de,(sub_x)
        call dsub
        push hl
        ld l,(iy+3)
        ld h,(iy+4)
        ld de,(sub_y)
        call dsub
        pop de
        push de
        push hl
        call approx_dist        ; horizontal
        ld (dc_hd),hl
        pop hl
        pop de
        call atan2
        ld a,h
        ld hl,sub_head+1
        sub (hl)
        ld b,PAN_C
        cp 16
        jr c,.pn
        cp 240
        jr nc,.pn
        ld b,PAN_R
        cp 128
        jr c,.pn
        ld b,PAN_L
.pn:    push bc
        ; vertical distance
        ld a,(sub_depth+1)
        sub (iy+6)
        jr nc,.dz
        neg
.dz:    ld l,a
        ld h,0
        ld de,(dc_hd)
        call approx_dist        ; 3d approx
        pop bc
        ld (dc_hd),hl
        ld de,500
        or a
        sbc hl,de
        jr c,.near
        ld a,FX_FAR
        jp snd_play
.near:  ld a,FX_DCHG
        call snd_play
        ld a,ALARM_T
        ld (alarm_t),a
        ld a,1
        ld (shake),a
        ld hl,(dc_hd)
        ld de,75
        or a
        sbc hl,de
        ret nc
        ; damage = (75 - d)/4 + 2
        ld a,l
        neg
        ld b,0
.dv:    sub 4
        jr c,.dd
        inc b
        jr .dv
.dd:    ld a,b
        add a,2
        call add_damage
        ld a,COL_RED
        ld (flash_col),a
        ld a,6
        ld (flash_t),a
        ld de,m_dcdmg
        ld a,2
        jp post_msg

; A = damage points (C = section 0..5 with add_damage_z, else random)
; a section loses 3x the points; what it cannot take goes to the hull
add_damage:
        ld c,0xFF
add_damage_z:
        ld hl,alarm_t
        ld (hl),ALARM_T
        ; difficulty: easy half damage, hard one and a half
        ld b,a
        ld a,(difficulty)
        or a
        jr nz,.n0
        srl b
        jr nz,.dm
        inc b
        jr .dm
.n0:    cp 2
        jr c,.dm
        ld a,b
        srl a
        add a,b
        jr nc,.dmx
        ld a,0xFF
.dmx:   ld b,a
.dm:    ld a,c
        cp 6
        jr c,.zk
        call rnd
.m6:    sub 6
        jr nc,.m6
        add a,6
.zk:    ld e,a
        ld a,b
        cp 85
        ld a,0xFF
        jr nc,.n2
        ld a,b
        add a,a
        add a,b
.n2:    ld c,a
.app:   ld d,0
        ld hl,sec_cond
        add hl,de
        ld a,(hl)
        sub c
        jr nc,.st
        neg
        ld c,a
        ld (hl),0
        ld a,e
        cp 5
        jr z,.rec
        ld e,5
        jr .app
.st:    ld (hl),a
.rec:   call dmg_recalc
        ld a,(sec_cond+1)       ; tower wrecked: periscope gone
        cp 25
        ret nc
        xor a
        ld (peri_up),a
        ret

; damage = min(100, sum of (100 - section condition) / 3)
dmg_recalc:
        ld hl,sec_cond
        ld b,6
        ld de,0
.l:     ld a,100
        sub (hl)
        add a,e
        ld e,a
        jr nc,.nc
        inc d
.nc:    inc hl
        djnz .l
        srl d
        rr e
        ld a,d
        or a
        jr nz,.cap
        ld a,e
        cp 100
        jr c,.ok
.cap:   ld a,100
.ok:    ld (damage),a
        ret

; ---------------------------------------------------------------------
torps_tick:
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

; torpedo: +0 active, +2..+7 pos, +8 heading, +9,10 range, +11 dud
torp_one:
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
        ld de,m_errat
        ld a,3
        call post_msg
.str:   ld hl,5933              ; Mk VIII: 45 kn
        ld a,(ix+8)
        call move_obj
        call land_obj
        or a
        jr z,.sea
        ld (ix+0),0             ; ran onto the shore
        ld de,m_tshore
        ld a,3
        jp post_msg
.sea:
        ld l,(ix+9)
        ld h,(ix+10)
        ld de,23
        or a
        sbc hl,de
        jr nc,.rok
        ld (ix+0),0
        ld de,m_miss
        ld a,3
        jp post_msg
.rok:   ld (ix+9),l
        ld (ix+10),h
        ; hit test
        ld iy,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(iy+SH_TYPE)
        or a
        jp z,.nx
        ld a,(iy+SH_STATE)
        cp ST_SINK
        jr z,.nx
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
        ld de,70
        ld a,(iy+SH_TYPE)
        cp T_HOSP               ; a protected ship: hit like a merchant
        jr z,.dp
        cp T_ALLYSUB            ; own torpedoes pass friendly units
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
        ld a,3
        call post_msg
        pop bc
        jr .nx
.dp:    ld de,70
        ld a,(iy+SH_TYPE)
        cp T_DESTROYER
        jr c,.r
        cp T_HOSP
        jr z,.r
        ld de,45
        jr z,.r
        ld de,35                ; torpedo boat
.r:     or a
        sbc hl,de
        jr nc,.nx
        pop bc
        jr torp_hit
.nx:    pop bc
        ld de,SH_SIZE
        add iy,de
        dec b
        jp nz,.sl
        ret

; IX = torpedo, IY = ship
torp_hit:
        ld (ix+0),0
        bit 0,(ix+11)
        jr z,.boom
        ld de,m_dud
        ld a,3
        jp post_msg
.boom:  push ix
        push iy
        pop ix
        call pan_of_ship
        ld a,FX_BOOM
        call snd_play
        pop ix
        ld (iy+SH_FLASH),30     ; flash + water column at the ship (land.asm ship_lights)
        ld a,(ix+8)
        ld (iy+SH_PING),a       ; torpedo heading = bearing of the impact (flash_x)
        xor a
        ld (time_scale),a
        ld de,m_hit
        ld a,2
        call game_msg
        ; convoy scatters, escorts hunt
        ld a,1
        ld (conv_alert),a
        ld a,30
        ld (fired_t),a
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
        ret

; fire a torpedo (called from input)
fire_torpedo:
        ld a,(sub_depth+1)
        cp 21
        jr c,.dok
        ld de,m_toodeep
        ld a,3
        jp post_msg
.dok:   ld hl,tubes
        ld b,4
.t:     ld a,(hl)
        cp 255
        jr z,.got
        inc hl
        djnz .t
        ld de,m_notube
        ld a,3
        jp post_msg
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
        dec a
        ld (reserve),a
        ld (hl),180             ; reload time (s)
.nores: ld (ix+0),1
        ld hl,sub_obj+2
        push ix
        pop de
        inc de
        inc de
        ld bc,6
        ldir
        ; direction
        ld a,(view_mode)
        or a
        ld a,(view_brg+1)
        jr z,.dir
        ld a,(sub_head+1)
.dir:   ld (ix+8),a
        ld hl,4570              ; 5000 yards
        ld (ix+9),l
        ld (ix+10),h
        ; flags: bit0 dud (10%), bit1 erratic (3%, + 3% per sea state if shallow), bit2 deep
        ld c,0
        call rnd
        cp 26
        jr nc,.nd
        set 0,c
.nd:    ld a,(tdepth)
        or a
        ld b,8
        jr z,.sh
        set 2,c
        jr .er
.sh:    ld a,(sea_state)
        add a,a
        add a,a
        add a,a
        add a,b
        ld b,a
.er:    call rnd
        cp b
        jr nc,.ne
        set 1,c
.ne:    ld (ix+11),c
        ld a,60
        ld (fired_t),a
        ld de,m_fire
        ld a,1
        call game_msg
        ld a,FX_TORP
        ld b,PAN_C
        jp snd_play


; messages from the simulation: silent in the title demo
game_msg:
        push af
        ld a,(title_mode)
        or a
        jr nz,.no
        pop af
        jp post_msg
.no:    pop af
        ret
