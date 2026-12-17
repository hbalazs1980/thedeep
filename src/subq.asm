; =====================================================================
;  subq: in-game overlay in SEG_VA after LPT A (page 3 WIN+0x3950 ..
;  0x39FF; video_init clears FC only up to 0x394F).  DAT entry subq,
;  loaded with subc (subc_load), run only through air.asm fq_hl: page 2
;  = code3 with the airc overlay, page 3 = SEG_VA.  post_msg only as a
;  tail jump (it maps page 3 away); no drawing here.
; =====================================================================
MG_BURST    equ 5               ; rounds each time while SPACE is held (~10 a second)

; SPACE in the Lewis-gun sight (Balázs 2026-12-17): weapons.asm fire_mg ->
; air.asm mg3 -> here, again and again while SPACE is held, 5 rounds each (470 = 94 times); the plane comes down only if
; it was in the ring sight (dp3 left its place in pl_x / pl_y, pl_y 0 =
; not in the picture), within 1.5 km, and then 33 % each time (about 55 % for 10 rounds).
mq:
        ld hl,(mg_rnd)
        ld de,MG_BURST
        or a
        sbc hl,de
        jr nc,.am
        ld de,m_gammo           ; no rounds left (refilled in the dock)
        ld a,3
        jp post_msg
.am:    ld (mg_rnd),hl
        ld a,FX_MG
        ld b,PAN_C
        call snd_play
        ld a,5
        ld (mg_fl),a            ; muzzle flash and tracers (gun.asm)
        ld a,(pa_st)            ; a plane coming on (1 .. 2)
        dec a
        cp 2
        ret nc
        ld hl,(pa_dist)
        ld de,1500
        or a
        sbc hl,de
        ret nc
        ld a,(pl_y)
        or a
        ret z
        ld hl,mg_ay             ; its row within 4 of the ring's centre
        sub (hl)
        add a,4
        cp 9
        ret nc
        ld hl,(pl_x)            ; and its wings over the centre
        ld de,160
        or a
        sbc hl,de
        call abs_hl
        ld a,(pl_w)
        add a,4
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ret nc
        call rnd
        cp 85
        ret nc
        ld a,4                  ; hit: burning, it falls into the sea
        ld (pa_st),a
        xor a
        ld (pa_lt),a
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        ld de,m_airdown
        ld a,1
        jp post_msg

; our boat bombed (from air.asm ar_dmg, 2026-12-17 for room): damage by type, half as much below 12 m
q_dmg:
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
        ld a,(pa_typ)
        ld e,a
        ld d,0
        ld hl,ar_dmgb
        add hl,de
        ld a,b
        add a,(hl)
        ld b,a
        ld a,(sub_depth+1)
        cp 12
        ld a,b
        jr c,.s
        srl a
.s:     call add_damage
        ld de,m_bombed
        ld a,2
        jp game_msg

