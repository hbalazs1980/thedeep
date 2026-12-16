; =====================================================================
;  deck gun (12-pounder), bridge machine gun (Lewis .303), enemy aircraft,
;  enemy gunfire   (page 2 extension)
; =====================================================================
GUN_RANGE   equ 5500
AIR_SPD     equ 70              ; m per game second (~250 km/h)

; G: one round from the 12-pounder at the ship nearest to the line of sight
fire_gun:
        ld a,(sub_depth+1)
        cp 6
        jr nc,.nosurf
        ld a,(gun_ammo)
        or a
        jr z,.noammo
        dec a
        ld (gun_ammo),a
        ld a,FX_GUN
        ld b,PAN_C
        call snd_play
        ld a,40
        ld (fired_t),a          ; gunfire is heard by the escorts
        call sight_target
        jr nc,.miss
        ; hit chance falls with range
        ld l,(iy+SH_DIST)
        ld h,(iy+SH_DIST+1)
        ld de,GUN_RANGE
        or a
        sbc hl,de
        jr nc,.miss
        add hl,de
        ld de,24
        call div16
        ld a,l
        neg
        add a,230
        ld b,a
        call rnd
        cp b
        jr nc,.miss
        inc (iy+SH_GUN)
        call gun_limit
        cp (iy+SH_GUN)
        jr z,.sink
        jr c,.sink
        ld de,m_ghit
        ld a,1
        jp post_msg
.sink:  ld (iy+SH_STATE),ST_SINK
        ld (iy+SH_SINK),0
        ld e,(iy+SH_TONS)
        ld d,0
        ld hl,(score_t)
        add hl,de
        ld (score_t),hl
        ld a,1
        ld (conv_alert),a
        ld de,m_gsink
        ld a,2
        jp post_msg
.miss:  ld de,m_gmiss
        ld a,3
        jp post_msg
.nosurf:
        ld de,m_gsurf
        ld a,3
        jp post_msg
.noammo:
        ld de,m_gammo
        ld a,3
        jp post_msg

; nearest visible ship within 2 degrees of the line of sight -> IY, carry
sight_target:
        ld ix,ships
        ld b,MAX_SHIPS
        ld hl,0xFFFF
        ld (st_best),hl
        ld iy,0
.lp:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.nx
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.nx
        ld a,TF_ALLY
        call ty_flag
        jr nz,.nx
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,(cur_vis)
        or a
        sbc hl,de
        jr nc,.nx
        ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld de,(view_brg)
        or a
        sbc hl,de
        call abs_hl
        ld de,0x0170
        or a
        sbc hl,de
        jr nc,.nx
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,(st_best)
        or a
        sbc hl,de
        jr nc,.nx
        add hl,de
        ld (st_best),hl
        push ix
        pop iy
.nx:    ld de,SH_SIZE
        add ix,de
        pop bc
        djnz .lp
        push iy
        pop hl
        ld a,h
        or l
        ret z                   ; NC
        scf
        ret
st_best: dw 0

; J: a burst from the bridge machine gun - against aircraft
fire_mg:
        ld a,(sub_depth+1)
        cp 6
        jp nc,fire_gun.nosurf
        ld a,FX_MG
        ld b,PAN_C
        call snd_play
        ld a,(air_st)
        or a
        ret z
        cp 3
        ret nc
        ld hl,(air_dist)
        ld de,1500
        or a
        sbc hl,de
        ret nc
        call rnd
        cp 60
        ret nc
        ld a,4
        ld (air_st),a           ; shot down
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        ld de,m_airdown
        ld a,1
        jp post_msg

; ---------------------------------------------------------------------
; enemy aircraft: one patrol plane at a time, by day
; air_st: 0 none, 1 approaching, 2 bombing run, 3 leaving, 4 falling
air_tick:
        ld a,(air_st)
        or a
        jr nz,.act
        ; spawn: by day, once in a while, more often with better escorts
        ld a,(game_mode)
        cp GM_TUT
        jr nz,.nt
        ld hl,tut_air           ; KIKÉPZÉS weapons lesson asks for one
        srl (hl)
        ret nc
        jr .go
.nt:    ld a,(clk_sec)
        or a
        ret nz
        ld a,(clk_min)
        and 3
        ret nz
        ld a,(sea_state)
        cp 3
        ret z
        ld hl,(cur_vis)
        ld de,8000
        or a
        sbc hl,de
        ret c
        call eff_skill
        add a,a
        add a,a
        add a,6
        ld b,a
        call rnd
        and 63
        cp b
        ret nc
.go:    call rnd
        ld (air_brg),a          ; comes from this bearing (absolute)
        ld hl,9000
        ld (air_dist),hl
        ld a,1
        ld (air_st),a
        ret
.act:   cp 4
        jr nz,.fly
        ; falling into the sea
        ld a,(air_alt)
        sub 4
        ld (air_alt),a
        ret nc
        xor a
        ld (air_st),a
        ret
.fly:   cp 3
        jp z,.leave
        ; approach
        ld hl,(air_dist)
        ld de,AIR_SPD
        or a
        sbc hl,de
        jr nc,.ok
        ld hl,0
.ok:    ld (air_dist),hl
        ld a,60
        ld (air_alt),a
        ; spotted the plane? (first time inside 6 km)
        ld a,(air_seen)
        or a
        jr nz,.sn
        ld de,6000
        or a
        sbc hl,de
        jr nc,.sn
        ld a,1
        ld (air_seen),a
        xor a
        ld (time_scale),a
        ld a,ALARM_T
        ld (alarm_t),a
        ld a,FX_PLANE
        ld b,PAN_C
        call snd_play
        ld de,m_plane
        ld a,2
        call game_msg
.sn:    ld hl,(air_dist)
        ld de,AIR_SPD
        or a
        sbc hl,de
        ret nc
        ; over the boat: bombs if it can still see us
        ld a,(sub_depth+1)
        cp 15
        jr nc,.lost
        ld a,FX_BOMB
        ld b,PAN_C
        call snd_play
        ld a,COL_RED
        ld (flash_col),a
        ld a,6
        ld (flash_t),a
        call rnd
        and 15
        ld b,a
        ld a,(sub_depth+1)
        cp 12
        ld a,b
        jr c,.shallow
        srl a
.shallow:
        add a,4
        call add_damage
        ld de,m_bombed
        ld a,2
        call game_msg
.lost:  ld a,3
        ld (air_st),a
        ret
.leave: ld hl,(air_dist)
        ld de,AIR_SPD
        add hl,de
        ld (air_dist),hl
        ld de,10000
        or a
        sbc hl,de
        ret c
        xor a
        ld (air_st),a
        ld (air_seen),a
        ret

; draw the plane in the periscope / bridge picture: code3 plane.asm
draw_plane:
        ld hl,dp3
        jp yc_hl

; the patrol plane's position once spotted, with the chart aids on:
; call air_pos: continues after the call with HL = x, DE = y; when it is
; not shown (or off the 64 km area) it returns from the caller instead
air_pos:
        pop ix                  ; continuation
        ld a,(aid_map)
        or a
        ret z
        ld a,(air_seen)
        or a
        ret z
        ld a,(air_st)
        dec a
        cp 3
        ret nc                  ; flying: 1..3
        ld a,(air_brg)
        call sin_a
        ld hl,(air_dist)
        call mulsin             ; dx
        ld de,(sub_x)
        call .wrap
        ret m
        push hl
        ld a,(air_brg)
        call cos_a
        neg
        ld hl,(air_dist)
        call mulsin             ; dy
        ld de,(sub_y)
        call .wrap
        ex de,hl
        pop hl
        ret m
        jp (ix)
.wrap:  ld a,h                  ; HL = DE + signed HL; S: off the 64 km area
        add hl,de
        rra                     ; bit 7 = carry, bit 6 = sign of the offset
        ld b,a
        rlca
        xor b                   ; bit 7 set: they differ = wrapped
        ret

; TAB chart: the plane as a red cross (his wish)
map_air:
        call air_pos
        call map_xy
        ret c
        ld (mk_x),de
        ld a,b
        ld (mk_y),a
        sub 2
        jr nc,.y
        xor a
.y:     ld c,5
        call ml_mark
        ld bc,0x0200            ; wings 5 x 1
        ld a,3
        call mk_box
        ld bc,0x0001            ; fuselage 1 x 3 (mk_box keeps A)
        jp mk_box

; cabin chart table (panel.asm draw_map): torpedoes as red dots, then the
; plane as a red 3 x 1 bar
map_torps:
        ld ix,torps
        ld b,MAX_TORP
.tl:    push bc
        ld a,(ix+0)
        or a
        jr z,.tn
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        call .dot
.tn:    pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .tl
        call air_pos
        call .dot
        jp map_bar3             ; panel.asm
.dot:   ld a,C_RED
        ld c,1
        jp map_plot

; ---------------------------------------------------------------------
; enemy gunfire at a surfaced boat (IX = ship, called each tick)
enemy_gun:
        ld a,(title_mode)       ; not in the title demo
        or a
        ret nz
        ld a,(sub_depth+1)
        cp 7
        ret nc
        ld a,(clk_sec)
        and 7
        ret nz
        ld a,TF_ESCORT
        call ty_flag
        jr nz,.dd
        ; merchants: only some carry a gun, and only once alarmed
        ld a,(ix+SH_TONS)
        and 1
        ret z
        ld a,(conv_alert)
        or a
        ret z
        ld hl,2500
        ld c,20                 ; hit chance /256
        ld b,3                  ; damage
        jr .rng
.dd:    ld a,(ix+SH_STATE)
        cp ST_HUNT
        ret nz
        ld hl,4500
        ld c,40
        ld b,6
.rng:   ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        or a
        sbc hl,de
        ret c
        push bc
        call pan_of_ship
        ld a,FX_FAR
        call snd_play
        ld (ix+SH_FLASH),6
        pop bc
        call rnd
        cp c
        jr nc,.splash
        ld a,b
        ld c,1
        call add_damage_z
        ld a,COL_ORANGE
        ld (flash_col),a
        ld a,4
        ld (flash_t),a
        ld de,m_shelled
        ld a,2
        jp post_msg
.splash:
        ld de,m_splash
        ld a,3
        jp post_msg

air_st:     db 0
air_seen:   db 0
air_brg:    db 0
air_alt:    db 0
air_dist:   dw 0
