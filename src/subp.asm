; =====================================================================
;  subp: in-game overlay in SEG_PN below the panel (page 3 WIN+0x3EC0 ..
;  0x3FFF; the shown panel / pages end at 0x3E7F, ml_dirty 0x3E80..0x3EBF,
;  clear_seg keeps it).  DAT entry subp, loaded with subc (subc_load),
;  run only through air.asm fc_hl: page 2 = code3 with the airc overlay,
;  page 3 = SEG_PN.  Never call post_msg / pchar / drawing here.
;  (2026-12-17: the plane spawning moved here from air.asm for room)
; =====================================================================
ap_nt:  ld a,(clk_min)          ; once a game minute (also at time warp,
        ld hl,ar_lm             ; where a whole minute may pass between
        cp (hl)                 ; two calls with clk_sec never 0)
        ret z
        ld (hl),a
        ld a,(sea_state)
        cp 3
        ret z
        ld hl,(cur_vis)         ; by day in good visibility only
        ld de,8000
        or a
        sbc hl,de
        ret c
        ld a,(game_mode)        ; free patrol: rates from the setup menu
        cp GM_FREE
        jp z,ar_free
        ld a,(mis_rec+MR_FLAGS)
        and F_AIR
        ld c,3                  ; a chance every 4 game minutes,
        jr z,.m
        ld c,1                  ; every 2 in an air-raid mission
.m:     ld a,(clk_min)
        and c
        ret nz
        call eff_skill
        add a,a
        add a,a
        add a,6
        ld b,a                  ; 6..26 of 64
        ld a,(mis_rec+MR_FLAGS)
        and F_AIR
        jr nz,.air
        call ar_near            ; Malta is raided all day
        jr nc,.r
        ld a,b
        add a,16
        ld b,a
        jr .r
.air:   ld a,b                  ; air-raid mission: x1.25 every 2 minutes,
        srl a                   ; everywhere (normal: ~6 an hour, Balázs)
        srl a
        add a,b
        ld b,a
.r:     call rnd
        and 63
        cp b
        ret nc
        call rnd                ; the type: Italians only in 1940
        and 3
        ld c,a
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.ty
        ld a,(mis_no)
        cp 2
        jr nc,.ty
        res 1,c
.ty:    ld a,c
ar_go:  ld (pa_typ),a
        call ar_near            ; target: the harbour (when we are near it),
        jr nc,.nh
        call rnd
        cp 128
        jr nc,.nh
        ld a,0xFF
        ld (pa_tgt),a
        call ar_tpos
        call rnd                ; from the north: the airfields of Sicily
        and 63
        sub 32
        jr ar_spawn
.nh:    call rnd                ; a friendly ship,
        cp 100
        jr nc,ar_us
        call ar_pick
        jr z,ar_us
        ld (pa_tgt),a
        call ar_tpos
        call rnd
        jr ar_spawn
ar_us:  xor a                   ; or us
        ld (pa_tgt),a
        call ar_tpos
        call rnd
; A = bearing from the target where the plane appears, 12 km out (9 km until 2026-12-22)
ar_spawn:
        push af
        call sin_a
        ld hl,12000
        call mulsin
        ld de,(pa_tx)
        add hl,de
        ld (pa_x),hl
        pop af
        call cos_a
        ld hl,12000
        call mulsin
        ex de,hl
        ld hl,(pa_ty)
        or a
        sbc hl,de
        ld (pa_y),hl
        xor a
        ld (pa_seen),a
        ld (pa_lt),a
        ld a,(game_mode)        ; the floatplane circles back once
        or a                    ; (not in the lesson)
        jr z,.p
        ld a,(pa_typ)
        or a
        ld a,1
        jr z,.p
        xor a
.p:     ld (pa_pass),a
        ld a,1
        ld (pa_st),a
        jp ar_rel

; SZABAD ŐRJÁRAT (Balázs): scouts (CANT) and bombers (SM.79, Ju 88, Ju 87)
; at about 0/1/2/4/8 an hour each (fp_cfg+5 / +6), rolled once a game
; minute by day in good visibility
ar_free:
        ld a,(fp_cfg+6)
        call .rate
        jr nc,.sc
        call rnd                ; bomber: 1..3
        and 3
        jp nz,ar_go
        inc a
        jp ar_go
.sc:    ld a,(fp_cfg+5)
        call .rate
        ret nc
        xor a                   ; scout
        jp ar_go
; A = rate index -> carry with that chance per game minute (n/60 in 256ths)
.rate:  ld hl,ar_rt
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld b,(hl)
        call rnd
        cp b
        ret
ar_rt:  db 0, 4, 9, 17, 34
ar_lm:  db 0xFF

; the lookouts report a plane (from air.asm ar_rel; moved here for room)
ar_spmsg:
        ld a,(pa_typ)
        add a,a
        ld l,a
        ld h,0
        ld de,ar_msgs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,2
        jp rad_msg
