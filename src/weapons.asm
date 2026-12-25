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
        jp nc,.nosurf
        ld a,(gun_ammo)
        or a
        jp z,.noammo
        dec a
        jr nz,.st
        ld a,(game_mode)        ; lesson 6 waits for a sinking by gun: a lesson
        sub GM_TUT              ; keeps its last shell (deep test 2026-12-24)
        jr z,.kp
        xor a
.st:    ld (gun_ammo),a
.kp:
        ld a,FX_GUN
        ld b,PAN_C
        call snd_play
        ld a,40
        ld (fired_t),a          ; gunfire is heard by the escorts
        ld a,4
        ld (gd_fl),a            ; muzzle flash (gund.asm)
        ld a,(sh_t)             ; a shell still in the air lands now
        or a
        call nz,sh_land
        call sight_target       ; shell.asm: the result lands on arrival
        jr c,.tg
        ld hl,0
        ld (sh_tgt),hl
        xor a
        ld (gs_res),a
        ld hl,mx_fire           ; no ship there: a target on the coast (mex.asm)
        call mx_go              ; or it falls at the set range
        xor a
        jr .fly
.tg:    ld (sh_tgt),iy
        ld hl,gs_chk            ; subc.asm: set range against her range
        call zc_hl
        ld a,(gs_res)
        or a
        jr z,.rok
        ld hl,(gs_rng)          ; short / over: it falls at the set range
        xor a
        jr .fly
.rok:
        ; hit chance falls with range
        ld l,(iy+SH_DIST)
        ld h,(iy+SH_DIST+1)
        ld de,GUN_RANGE
        or a
        sbc hl,de
        jr nc,.far
        add hl,de
        push hl
        ld de,24
        call div16
        ld a,l
        neg
        add a,230
        ld b,a
        call rnd
        cp b
        sbc a,a                 ; FF: hit
        pop hl
        jr .fly
.far:   add hl,de
        xor a
.fly:   ld (sh_hit),a
        ld (sh_d),hl
        ld de,40                ; flight: range / 40 + 4 frames
        call div16
        ld a,l
        add a,4
        ld (sh_n),a
        ld (sh_t),a
        ld hl,(view_brg)
        ld (sh_tb),hl
        ld a,(frame_cnt)
        ld (sh_lf),a
        ret
.hit:   ld (iy+SH_FLASH),8      ; hit (on arrival): flash on the hull, then it burns
        ld a,(iy+SH_TYPE)       ; merchants burn where the shell struck: the aim
        cp T_DESTROYER          ; bearing (sh_tb) is turned into a place on the hull
        jr nc,.he               ; by fire.asm imp_x on the first frame (40)
        ld a,128                ; (amidships until it is drawn)
        call set_ping
        ld (iy+SH_FLASH),40
.he:    inc (iy+SH_GUN)
        call gun_limit
        cp (iy+SH_GUN)
        jr z,.sink
        jr c,.sink
        ld de,m_ghit
        ld a,1
        jp post_msg
.sink:  call torp_hit.sunk      ; sinking, her tons into the score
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
        ld de,0x02D8            ; within 4 degrees (was 2: too hard to lay)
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

; SPACE held in the Lewis-gun sight (sim.asm)
; a burst from the bridge Lewis gun - against aircraft (subq.asm mq)
fire_mg:
        ld hl,mg3
        jp yc_hl

; draw the plane in the periscope / bridge picture: air.asm dp3 (code3 overlay)
draw_plane:
        ld a,(title_mode)       ; the title picture has no plane (air.asm may
        or a                    ; not be loaded)
        ret nz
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
        call mk_at
        ret c
        ld c,2
        call mk_rows
        ld bc,0x0200            ; wings 5 x 1
        ld a,3
        call mk_box
        ld bc,0x0001            ; fuselage 1 x 3 (fill_box loses A: the cross
        ld a,3                  ; showed as "- -" until 2026-12-20)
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
        call obj_xy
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

; IY = ship hit, A = new impact (SH_PING): a ship already hit keeps the
; old impact in SH_DROPS (unused on merchants), so both fires burn
set_ping:
        ld c,a
        ld a,(iy+SH_GUN)
        or a
        jr z,.f
        ld a,(iy+SH_PING)
.f:     ld (iy+SH_DROPS),a
        ld a,(iy+SH_TYPE)       ; the others go down at the first torpedo: 0xFF =
        cp T_DESTROYER          ; SH_PING is the impact, not the ASDIC timer
        jr c,.m
        ld (iy+SH_DROPS),0xFF
.m:
        ld (iy+SH_PING),c
        ret
