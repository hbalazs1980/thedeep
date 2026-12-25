; ---------------------------------------------------------------------
; enemy gunfire at a surfaced boat (IX = ship, every 8 s while we are surfaced:
; ships.asm ship_tick); page 0/1 since BUILD 299
enemy_gun:
        ld a,(title_mode)       ; not in the title demo
        or a
        ret nz
        ld a,(ix+SH_TYPE)
        cp T_SCHOON
        jr z,.sc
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
.sc:    bit SCB_GUN,(ix+SH_TIMER) ; an armed schooner that has shown her gun
        ret z
        bit SCB_FIRST,(ix+SH_TIMER) ; the first 8 seconds: time to read the message
        set SCB_FIRST,(ix+SH_TIMER)
        ret z
        ld hl,3000
        ld bc,5*256+26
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

