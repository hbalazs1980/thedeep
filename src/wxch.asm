; =====================================================================
;  The weather changes during a mission (BUILD 296, Balázs 2026-12-25: "A
;  változó időjárást tedd bele"): DAT overlay wxc over tx_block, stub wx_go in
;  trail.asm, called by rt_tick when the counter wx_t (minutes) runs out: 90
;  after the start (brfl.asm wx_w), then every 60..187.
;  Then the sea OR the sky may go one step: sea 0-1-2-3, sky fog - clear -
;  overcast - rain.  The chances keep the shares of the start weather (brfl.asm
;  wx_w) over a long patrol (tesztrobot wxm.py = the same rules in Python).
;  Fog only over sea 0..1; in a gale the sky is at least overcast.
;  Never in the lessons (rt_tick), career mission 1, or a free patrol with a
;  chosen weather.  A random mission draws from its code's seed and the
;  minute, so the same code gives the same weather to the end.
; =====================================================================
wc_entry:
        ld hl,(rnd_state)
        push hl
        ld a,(game_mode)
        cp GM_RAND
        jr nz,.r
        ld hl,(rn_seed)
        ld de,(mis_elapsed)
        add hl,de
        ld a,h
        or l
        jr nz,.sd
        inc l
.sd:    ld (rnd_state),hl
        ld b,16                 ; neighbouring seeds part
.mx:    call rnd
        djnz .mx
.r:     call .go
        pop hl
        ld a,(game_mode)
        cp GM_RAND
        ret nz
        ld (rnd_state),hl
        ret

.go:    call rnd
        and 127
        add a,60
        ld (wx_t),a
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.c
        ld a,(mis_no)
        or a
        ret z
.c:     ld a,(mis_rec+MR_CFG)
        and 0x38
        ret nz
        ld a,(sea_state)        ; a gale has a grey sky (land.asm draws it so)
        cp 3
        call z,.grey
        ; the sea first or the sky first; if that one stays, the other
        call rnd
        and 1
        jr z,.k
        call .sea
        ret nz
        jr .sky
.k:     call .sky
        ret nz

.sea:   ld a,(sea_state)        ; one step -> NZ = changed
        ld c,a
        add a,a
        ld e,a
        ld d,0
        ld hl,wc_sea
        add hl,de
        call rnd
        sub (hl)
        jr c,.up
        inc hl
        sub (hl)
        jr nc,.no
        ld a,c                  ; down
        dec a
        ld (sea_state),a
        ld de,wc_d0_hu
        jp z,.say
        ld de,wc_d1_hu
        dec a
        jp z,.say
        ld de,wc_d2_hu
        jp .say
.up:    ld a,c
        dec a
        jr nz,.u
        ld a,(fog)              ; fog lifts before the sea gets rough
        dec a
        jr z,.lift
.u:     ld a,c
        inc a
        ld (sea_state),a
        ld de,wc_u1_hu
        dec a
        jr z,.say
        ld de,wc_u2_hu
        dec a
        jr z,.say
        call .grey
        ld de,wc_u3_hu
        jr .say

.sky:   call rnd                ; one step -> NZ = changed
        ld c,a
        ld hl,fog
        ld a,(hl)
        dec a
        jr z,.fog
        dec a
        jr z,.ovc
        dec a
        ld a,c
        jr z,.rain
        ld de,wc_ov_hu          ; clear
        ld b,2
        cp 51
        jr c,.set
        cp 51+20
        jr nc,.no
        ld a,(sea_state)        ; -> fog: only over sea 0..1
        cp 2
        jr nc,.no
        ld de,wc_fg_hu
        dec b
        jr .set
.fog:   ld a,c
        cp 170
        jr nc,.no
.lift:  ld de,wc_fl_hu
        ld b,0
        jr .set
.rain:  ld de,wc_rs_hu
        ld b,2
        cp 102
        jr c,.set
.no:    xor a
        ret
.ovc:   ld a,c
        ld de,wc_rn_hu
        ld b,3
        cp 102
        jr c,.set
        cp 102+141
        jr nc,.no
        ld a,(sea_state)        ; grey until the gale is over
        cp 3
        jr z,.no
        ld de,wc_cl_hu
        ld b,0
.set:   ld a,b
        ld (fog),a
.say:   call ov_lang
        ld hl,tut_buf
        push hl
.cp:    ld a,(de)
        ld (hl),a
        inc de
        inc hl
        or a
        jr nz,.cp
        pop de
        inc a                   ; colour 1
        call post_msg
        or 1
        ret
.grey:  ld hl,fog
        ld a,(hl)
        or a
        ret nz
        ld (hl),2
        ret

; sea 0..3: chance / 256 of a step up, of a step down
wc_sea: db 87,0, 69,115, 64,102, 0,128
