; =====================================================================
;  in-game mission logic (page 2, with the other in-game modules)
; =====================================================================
; ---------------------------------------------------------------------
; called from the game loop: objectives, time limit, tutorial
mission_tick:
        call echo_tick
        ld a,(rad_tx)           ; radar transmitting (also with its view
        or a                    ; closed): escorts may take a bearing
        ld hl,rad_esm
        call nz,yc_hl
        ld a,(game_mode)
        cp GM_TUT
        call z,tut_go
        ld a,(clk_min)
        ld hl,prev_min
        cp (hl)
        ret z
        ld (hl),a
        ld hl,(mis_elapsed)
        inc hl
        ld (mis_elapsed),hl
        ld hl,gr_hint           ; aground hint fades after 10 game minutes
        ld a,(hl)
        or a
        jr z,.ng
        dec (hl)
.ng:
        call phase_tick
        ld hl,bn_tick           ; bonus task announcement (mission.asm), after
        call yc_hl              ; the phase message so that it stays
        ld a,(game_mode)
        cp GM_FREE
        ret z
        ld a,(mis_state)
        or a
        jr nz,.ret
        ld hl,objective_done    ; mex.asm (training: Z)
        call mx_go
        jr z,.tl                ; not yet: only the time limit (2026-12-23: it was
                                ; never checked before the objective was done)
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.win
        ld a,1
        ld (mis_state),a
        ld de,m_objok
        ld a,3
        jp post_msg
.ret:   ld a,(docked)
        or a
        jr nz,.win
        ld a,(bn_st)            ; on the way home: the time limit was for the
        sub 0x41                ; objective (Balázs 2026-12-27: out of time after a
        cp 10                   ; success was "KÜLDETÉS SIKERTELEN"); now only a
        ret nc                  ; bonus task still open can be lost by it
.tl:    ld a,(game_mode)
        cp GM_TUT
        ret z
        ld a,(mis_rec+MR_LIMIT)
        ld l,a
        ld h,0
        ld de,60
        call mul_hl_de
        ld de,(mis_elapsed)
        or a
        sbc hl,de
        ret nc
        ld a,(mis_state)
        or a
        ld hl,ev_late           ; logst.asm: "the bonus is off"
        jp nz,yc_hl
        ld a,2
        ld (mis_result),a
        ld de,m_timeup
        ld a,2
        jp post_msg
.win:   ld a,1
        ld (mis_result),a
        ld de,m_misok
        ld a,3
        jp post_msg

; ---------------------------------------------------------------------
; training (KIKÉPZÉS): the step logic is in code3 (src/train.asm); the tour
; of a view seen for the first time starts here, as it needs code2 (map_open)
tut_go: ld a,(tut_step)
        ld hl,tut_end
        cp (hl)
        ret nc
        call tour_check
        jp yc_tut_tick

; ---------------------------------------------------------------------

; ---------------------------------------------------------------------
; echo sounder (Type 758N): while on, one sample every 8 game seconds into
; echo_buf (seabed, own depth) and every 4th sample the water under the keel.
        ASSERT high echo_dm == high (echo_dm+15) && ECHO_N == 128
echo_tick:
        ld a,(echo_on)
        or a
        ret z
        ld a,(clk_sec)          ; a new 8 seconds (the exact second is jumped
        and 0xF8                ; over when time is accelerated)
        ld hl,echo_t
        cp (hl)
        ret z
        ld (hl),a
        ; noisy trace: the stylus wanders a metre or two
        ld a,(frame_cnt)
        and 3
        ld hl,floor_d
        add a,(hl)
        ld c,a
        ld a,(echo_pos)
        ld l,a
        ld h,0
        add hl,hl
        ld de,echo_buf
        add hl,de
        ld (hl),c
        inc hl
        ld a,(sub_depth+1)
        ld (hl),a
        ld hl,(sub_spd)         ; the way run, for the L page's axis (echo.asm)
        bit 7,h
        call nz,neg_hl
        ld a,33
        call mulfrac            ; knots x 8 s in 1/8 m
        ld de,(echo_od)
        add hl,de
        ld (echo_od),hl
        ld a,(echo_pos)
        rrca
        rrca
        rrca
        rrca
        cp ECHO_N/16
        jr nc,.nb
        add a,a                 ; before every 16th sample
        ld hl,echo_dm
        add a,l
        ld l,a
        ld (hl),e
        inc hl
        ld (hl),d
.nb:    ld a,(echo_pos)
        inc a
        and ECHO_N-1
        ld (echo_pos),a
        ld a,(echo_n)
        cp ECHO_N
        jr nc,.full
        inc a
        ld (echo_n),a
.full:  ld hl,echo_cnt
        ld a,(hl)
        inc (hl)
        and 3
        ret nz
        ld de,m_keel
        ld a,1
        call post_msg
        ld a,(sub_depth+1)
        ld c,a
        ld a,(floor_d)
        sub c
        jr nc,.p
        xor a
.p:     ld l,a
        ld h,0
        call dpnum
        ld de,s_spm
        jp pstr

; ---------------------------------------------------------------------
; the title picture (moved from game.asm 2026-12-25: room in page 0/1)
title_screen:
        call new_game_state
        ; demo scene: sunset, ships around
        ld a,18
        ld (clk_hour),a
        ld a,40
        ld (clk_min),a
        call clock_tod
        ld hl,32000
        ld (sub_x),hl
        ld (sub_y),hl
        ld hl,convoy_spawn
        call yc_hl
        ; the demo ships all round, 1.4 km away and broadside on: near enough to see
        ; what they are (Balázs 2026-12-31).  Only what the picture needs is set, and
        ; they stand still: under way they came up and rammed us, and the menu went on
        ; under water
        ld ix,ships
        ld b,MAX_SHIPS
        ld a,82                 ; bearing, 256 = full circle: the first is in the picture at once
.dp:    ld (ix+SH_BRG+1),a
        ld (ix+SH_DIST),128     ; 5.5 * 256 m
        ld (ix+SH_DIST+1),5
        add a,64
        ld (ix+SH_HEAD),a
        add a,99-64             ; well spread, whether they are 3 or 8
        ld de,SH_SIZE
        add ix,de
        djnz .dp
        ld a,1
        ld (title_mode),a
        xor a
        ld (msg_timer),a
        ld (msg_timer+1),a
        ld a,(mus_tune)         ; the title tune may already play (opening screen)
        cp low tune_title
        call nz,music_title
        jp yj_main_menu

draw_title_overlay:
        cp 2
        push af
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        pop af
        jr z,.over
        ld de,s_name
        push de
        call strlen
        add a,a
        neg
        add a,40
        ld c,a
        ld b,20
        pop de
        call pbig
        ld b,40
        ld de,s_title_sub
        call pcentre_view
        ld b,118
        ld de,s_title_ent
        jp pcentre_view
.over:  ld b,30
        ld de,s_over1
        jp pcentre_view


; ---------------------------------------------------------------------
;  On the bottom: stopped, heavy, everything off -> bt_on 1: the escorts'
;  hydrophones and ASDIC reach a quarter (land.asm wx_sonar).  2: something
;  runs again, she is stuck in the mud until the ballast is blown.
; code2, called by mx_tick: carry = message DE (mex.asm text), colour A
bt_tick:
        ld hl,sub_depth+1
        ld a,(floor_d)
        dec a
        cp (hl)
        jr c,.fl                ; depth >= floor
.off:   ld hl,bt_on
        ld a,(hl)
        or a
        ret z
        ld (hl),0
        ld de,mx_bup
        jr .m1
.fl:    ld a,(ballast)
        cp 148                  ; neutral or light: she does not settle
        jr c,.off
        ld a,(hl)
        cp 15
        ccf
        ret nc
        ld a,(sub_spd+1)
        inc a
        cp 2
        ld hl,bt_on
        jr c,.slow
        ld a,(hl)               ; under way over the bottom
        or a
        ret z
.slow:  ld a,(telegraph)
        dec a
        ld c,a
        ld a,(engine)
        or c
        ld c,a
        ld a,(echo_on)
        or c
        jr z,.q
        ld a,(hl)               ; not silent
        or a
        ret z
        cp 2
        jr z,.hold
        ld (hl),2
        ld de,mx_bnoi
        ld a,(telegraph)
        dec a
        jr z,.m2
        ld de,mx_bstk
.m2:    ld a,3
        jr .m
.hold:  ld hl,0
        ld (sub_spd),hl
        ret                     ; NC
.q:     ld a,(hl)
        cp 1
        jr z,.hold
        ld (hl),1
        ld a,FX_CREAK
        ld b,PAN_C
        call snd_play
        ld de,mx_bon
.m1:    ld a,1
.m:     call .hold
        scf
        ret
