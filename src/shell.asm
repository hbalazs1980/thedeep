; ---------------------------------------------------------------------
; 12-pdr shell in flight (Balázs 2026-12-16: "a lövedék is látszódjon,
; legyen rendes röppálya").  fire_gun rolls the hit at once but the
; result lands when the shell arrives (flight time from the range); the
; bridge view (X1 / X4) shows the shell as a bright dot on an arc from
; the gun to the target, then a water column on a miss (beside the
; ship, or at the line of sight with no ship there).  Code2.
; ---------------------------------------------------------------------
SH_Y0   equ 104                 ; start row (gun muzzle at X1)

; per game loop (handle_input): flight and splash timers
sh_tick:
        ld a,(frame_cnt)
        ld hl,sh_lf
        ld c,(hl)
        ld (hl),a
        sub c
        ld c,a                  ; frames since the last loop
        ld hl,sh_spl
        ld a,(hl)
        sub c
        jr nc,.s1
        xor a
.s1:    ld (hl),a
        ld hl,sh_t
        ld a,(hl)
        or a
        ret z
        sub c
        jr z,sh_land
        jr c,sh_land
        ld (hl),a
        ret

; the shell arrives: hit (fire_gun.hit) or a splash
sh_land:
        xor a
        ld (sh_t),a
        ld iy,(sh_tgt)
        ld a,iyh
        or iyl
        jr z,.nm
        ld a,(iy+SH_TYPE)
        or a
        jr z,.nm
        ld a,(sh_hit)
        or a
        jr z,.ms
        ld b,0                  ; centre (sound.asm PAN_C)
        ld a,FX_BOOM            ; a hit: the shell bursts on her
        call snd_play
        jp fire_gun.hit
.ms:    ld l,(iy+SH_BRG)        ; a miss: the column at her (short: in front,
        ld h,(iy+SH_BRG+1)      ; over: behind her, gs_sb)
        ld (sh_tb),hl
.nm:    ld hl,mx_land           ; mex.asm: on a target of the coast
        call mx_go
        ret c
        call spl_go             ; the splash (fast.asm)
        ld hl,gs_miss           ; subc.asm: message, splash foot
        call zc_hl
        ld a,3
        ld hl,post_msg          ; with code3 mapped: SHORT / OVER are texts there
        jp yc_hl

; from gun_draw (every bridge frame, before its own checks)
sh_draw:
        push iy
        call .go
        pop iy
        ret
.go:    call .ok
        ret nz
        ld a,(sh_t)
        or a
        jr nz,.fl
        ld a,(gs_sb)            ; in front of the ships; behind them: sh_over
        rra
        ret c
.sp:    ld a,(sh_spl)           ; the column shoots up (2 a frame), then falls
        or a                    ; back (Balázs 2026-12-27: "elég béna")
        ret z
        ld e,a
        ld a,SPL_N
        sub e
        add a,a
        srl e
        cp e
        jr c,.hh
        ld a,e
.hh:    ld e,a
        add a,a
        add a,a
        add a,e
        add a,a                 ; (25 * 10 at most)
        ld h,a                  ; (L: less than one row)
        ld de,(sh_d)            ; about 30 m high, seen from the set range
        call div16
        ld a,(zoom)
        or a
        jr nz,.z4
        srl l
        srl l
.z4:    ld a,l
        cp 36
        jr c,.h36
        ld a,36
.h36:   inc a
        push af
        ld hl,(sh_tb)
        call .rel
        call .clip
        ld hl,(sh_x)
        ld a,(gs_sb)
        pop bc
        ld c,b
        ld b,a
        jp spout                ; (fast.asm)
.fl:    ld b,a                  ; p = (n - t) * 256 / n
        ld a,(sh_n)
        ld e,a
        ld d,0
        sub b
        ld h,a
        ld l,d
        call div16
        ld a,l
        ld (sh_p),a
        ld hl,(sh_tb)           ; the target ship's bearing now, or the line
        ld iy,(sh_tgt)
        ld a,iyh
        or iyl
        jr z,.tb
        ld l,(iy+SH_BRG)
        ld h,(iy+SH_BRG+1)
.tb:    call .rel
        push hl
        ld hl,0                 ; from the gun: the sight draws it in the middle
                                ; (Balazs 2026-12-17: the shell started left of the flash)
        pop de
        ex de,hl
        or a
        sbc hl,de               ; target - gun
        push de
        bit 7,h
        jr z,.pp
        call neg_hl
        ld a,(sh_p)
        call mulfrac
        call neg_hl
        jr .px
.pp:    ld a,(sh_p)
        call mulfrac
.px:    pop de
        add hl,de
        call .clip
        ret c
        ld hl,SH_Y0-HORIZON     ; y = Y0 - (Y0 - horizon) * p - arc
        ld a,(sh_p)
        call mulfrac
        ld a,SH_Y0
        sub l
        ld (sh_q),a
        ld a,(sh_p)             ; arc: (12 + range/128) * 4p(1-p)
        ld l,a
        ld h,0
        cpl
        call mulfrac
        add hl,hl
        add hl,hl
        push hl
        ld hl,(sh_d)            ; 12 + range/128 rows high
        add hl,hl
        ld a,h
        add a,12
        ld l,a
        ld h,0
        pop de
        ld a,e
        call mulfrac
        ld a,(sh_q)
        sub l
        jr c,.top
        cp 2
        jr nc,.y
.top:   ld a,2
.y:     ld b,a
        ld c,2
        ld de,(sh_x)
        ld hl,3
        add hl,de
        ld a,3
        jp fill_box
; HL = bearing -> HL = signed pixels from the view centre
.rel:   ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.r
        ld b,3
.r:     sra h
        rr l
        djnz .r
        ret
; HL = pixels from the centre -> sh_x = screen x; carry: off the picture
.ok:    ld a,(title_mode)       ; Z: the plain picture of the bridge or a gun
        or a
        ret nz
        ld a,(cur_shape)
        cp VS_RECT
        ret
.clip:  ld de,160
        add hl,de
        ld (sh_x),hl
        bit 7,h
        scf
        ret nz
        ld de,315               ; (carry set: 316)
        sbc hl,de
        ccf
        ret

; before the ships are drawn: a shell that fell behind them
sh_over:
        ld a,(gs_sb)
        rra
        ret nc
        call sh_draw.ok
        jp z,sh_draw.sp
        ret
sh_t:   db 0                    ; flight frames left (0: none)
sh_n:   db 1                    ; flight frames in all
sh_lf:  db 0
sh_hit: db 0
sh_p:   db 0
sh_q:   db 0
sh_tgt: dw 0
; sh_tb: vars.asm (page 0/1: view.asm flash_x reads it under code3)
sh_x:   dw 0
