; =====================================================================
;  Lessons 11..18 (BUILD 336, Balázs 2026-12-29: "Igen, mehet utana
;  mindegyik uj lecke", "a tobbi kikapcsolhato nehezites megtanitasahoz is
;  kellenenek leckek"): what every overlay tl_*.asm at gm_area begins with.
;  tut_ov (saved) says which one gam_load takes; the texts of the steps in both
;  languages are behind the code (tools/lessons.py), so the mission extension
;  (mex.asm) stays loaded: director, sea bed, coast targets, realism rules.
;  The file gives: L_OV, l_no (-> A = lesson), l_init, l_sec (every game
;  second), l_cond (table), l_in (db step : dw routine, ... 0xFF), l_steps.
;  It runs in page 2 (code3): code2 only through xc_hl.
; =====================================================================
        jp l_sec                ; gm_sec
        xor a                   ; gm_pr: no hunting in pairs
        ret
        ds 1
        xor a                   ; gm_sc: no schooners
        ret
        ds 1
        jp linit                ; li_entry
; tut_tick: from the game loop while tut_step < tut_end
        ld hl,l_sw              ; the switches of the lesson, also after a load
        ld de,aid_aim
        ld bc,SW_N
        ldir
        call l_no
        ld (tut_les),a
        ld hl,tx_hu
        ld a,(lang)
        or a
        jr z,.hu
        ld hl,tx_en
.hu:    ld (tut_tx),hl
        ld a,(tut_step)
        add a,a
        ld e,a
        ld d,0
        ld hl,l_cond
        add hl,de
        call jptab              ; NZ: done
        jr z,.not
        ld hl,tut_step
        inc (hl)
        xor a
        ld (tut_t),a
        ld (tut_flag),a
        ld (tp_fired),a
        ld (L_C),a
        ld hl,l_in
.in:    ld a,(hl)
        inc hl
        cp 0xFF
        jr z,.ie
        ld e,a
        ld a,(tut_step)
        cp e
        jr nz,.ix
        call jptab
        jr .ie
.ix:    inc hl
        inc hl
        jr .in
.ie:    ld a,(tut_step)
        ld hl,tut_end
        cp (hl)
        ld b,0
        jr c,.s2
        ld a,1
        ld (mis_result),a
        ld de,s_tutok
        jr .p3
.not:   ld a,(frame_cnt)        ; every 16 frames; the text every 8th time,
        and 0xF0                ; task and hint by turns (as in tut.asm)
        ld hl,tph
        cp (hl)
        ret z
        ld (hl),a
        ld hl,tut_t
        dec (hl)
        ld a,(hl)
        and 7
        ret nz
        ld b,0
        bit 3,(hl)
        jr z,.s1
        inc b
.s1:    ld a,(tut_step)
.s2:    add a,a
        add a,b
        call tut_fmt
        ld de,tut_buf
.p3:    ld a,3
        jp post_msg
tph:    db 0
; HL -> word: jump there
jptab:  ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp (hl)

linit:  ld a,L_OV
        ld (tut_ov),a
        ld a,8
        ld (tut_t),a
        ld a,0xFF
        ld (tr_seen),a
        ld (mis_rec+MR_GOAL),a  ; (never "objective done")
        ld hl,l_steps
        ld a,(hl)
        ld (tut_step),a
        inc hl
        ld a,(hl)
        ld (tut_end),a
        ld hl,1                 ; the convoy of mis_rec at once; mv puts it in
        ld (conv_wait),hl       ; its place
        jp l_init

; what the lessons keep (saved: the unused ship slot 14)
L_C     equ ships+14*SH_SIZE+1  ; counter of a step, 0 at its start
L_MV    equ ships+14*SH_SIZE+2  ; 1: the ships are in their place
L_H     equ ships+14*SH_SIZE+3
L_N     equ ships+14*SH_SIZE+4

yes:    or 1
        ret
no:     xor a
        ret
c_flag: ld a,(tut_flag)         ; chart closed, D page seen
        or a
        ret
c_info: ld a,(tut_t)            ; read twice: 13 seconds
        cp 0xD8
        jr z,yes
        jr no
; NZ: A >= C
c_ge:   cp c
        ccf
        sbc a,a
        ret
; boat: electric motor, slow ahead, A = depth, neutral; periscope up when A < 15
at_dep: ld (sub_depth+1),a
        cp 15
        sbc a,a
        and 1
        ld (peri_up),a
        xor a
        ld (engine),a
        ld (sub_vz),a
        ld (sub_vz+1),a
        ld a,2
        ld (telegraph),a
        ld a,128
        ld (ballast),a
        ret
; NZ: the first ship is in sight and we look at her
c_look: ld a,(ships+SH_SEEN)
        dec a
        jr nz,no
        ld a,(ships+SH_TYPE)
        or a
        ret z
c_lk1:  ld a,(ships+SH_BRG+1)
        ld hl,view_brg+1
        sub (hl)
        add a,6                 ; +- 8 degrees
        cp 12
        sbc a,a
        ret
; once a second until it is done: the convoy, as soon as there is one, to
; sub + (BC, DE), heading A -> Z: just moved
mv:     ld h,a
        ld a,(L_MV)
        or a
        ret nz
        ld a,(ships+SH_TYPE)
        or a
        jr z,yes
        ld a,h
        ld (conv_head),a
        ld (cs_base),a
        push de
        ld hl,(sub_x)
        add hl,bc
        ld de,(conv_obj+3)
        ld (conv_obj+3),hl
        or a
        sbc hl,de
        ld (.dx+1),hl
        pop de
        ld hl,(sub_y)
        add hl,de
        ld de,(conv_obj+6)
        ld (conv_obj+6),hl
        or a
        sbc hl,de
        ld (.dy+1),hl
        ld ix,ships
        ld b,CONV_SLOTS
.l:     ld l,(ix+3)
        ld h,(ix+4)
.dx:    ld de,0
        add hl,de
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld l,(ix+6)
        ld h,(ix+7)
.dy:    ld de,0
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        ld a,(conv_head)
        ld (ix+SH_HEAD),a
        ld (ix+SH_SEEN),0       ; seen where she was, not here
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ld a,1
        ld (L_MV),a
        xor a
        ret
