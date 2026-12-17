; =====================================================================
;  Type 291W radar (code3).  1943-44: the career from mission 25 on;
;  training, free patrol and random missions always have it.
;  Y switches it (rad_toggle, from sim.asm through yc_hl); while on,
;  ext_view bit 1 is set and render_ext (view2.asm) calls rad_prof
;  (land profile into rad_pf, plane into rad_air) and then rad_render.
;  The antenna is turned by hand: it points where the view looks
;  (Z / X, R ahead).  A-scope: range left to right 0..16 km, an echo is
;  a peak, its height grows with the target's size and nearness and
;  falls off towards the edge of the beam.  While it transmits, enemy
;  escorts within RAD_ESM may take a bearing on it (contact).
; =====================================================================
RAD_X0      equ 32          ; trace x of 0 m
RAD_X1      equ 288
RAD_Y       equ 100         ; baseline row
RAD_HMAX    equ 80
RAD_BEAM    equ 8           ; half beam width, 1/256 turns (~11 degrees)
RAD_ESM     equ 9000        ; escorts that can intercept it
RAD_AIR     equ 15000

; every tick (sim.asm): Y radar view, U transmitter, ; echo sounder
rad_keys:                       ; A = map_on
        call gun_tick           ; gun.asm: Lewis gun timer
        call rq_tick            ; radio.asm: answers to our signals
        push af
        call rad_lamps
        KEYHIT K_Y
        call nz,rad_toggle
        pop af                  ; on the chart U picks a friendly ship
        or a
        ret nz
        KEYHIT K_U
        jr z,.ne
        ld a,(rad_tx)           ; switching on needs a radar fitted
        or a
        jp nz,rad_txt
        call rad_fitted
        jp z,rad_txt
        ld de,y_rno
        ld a,2
        jp rad_msg
.ne:    KEYHIT K_SEMI
        ret z
        ld a,(echo_on)
        xor 1
        ld (echo_on),a
        ld de,y_eon
        ld a,2
        jp nz,rad_msg
        ld (echo_cnt),a
        ld de,y_eoff
        ld a,1
        jp rad_msg
; panel row 13 (SEG_VA, NICK_PROW = panel row 24 while FC is mapped):
; RADAR lamp red while transmitting, ECHO lamp red while the sounder pings
rad_lamps:
        ld a,(cur_p3)
        push af
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld a,(rad_tx)
        ld c,6
        call .one
        ld a,(echo_on)
        ld c,25
        call .one
        pop af
        ld (cur_p3),a
        out (0xB3),a
        ret
.one:   or a
        ld a,C_RED
        jr nz,.on
        ld a,C_BLACK
.on:    ld b,(NICK_PROW&0x3FFF)/640
        jp lamp
; Z: a radar is fitted (career: only from 1943, mission 25)
rad_fitted:
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.y
        ld a,(mis_no)
        cp 28                   ; 1943 (mission 29 on)
        sbc a,a                 ; FF (NZ) if mis_no < 24
        ret
.y:     xor a
        ret
; Y: radar view on / off
rad_toggle:
        ld a,(ext_view)
        xor 2
        ld b,a
        and 2
        jr z,.set               ; switching off
        push bc
        call rad_fitted
        pop bc
        jr z,.ok
        ld de,y_rno
        ld a,2
        jr rad_msg
.ok:    ld de,y_ropen
.set:   ld a,b
        ld (ext_view),a
        ld a,2                  ; both view buffers redrawn in full
        ld (force_full),a
        dec a
        ld (need_pal),a
        xor a
        ld (rad_hit),a
        ld a,b
        and 2
        ld a,1
        jr nz,rad_msg           ; opened: "SPACE = transmit on / off"
        ld a,(rad_tx)           ; closed: a reminder if it still transmits
        or a
        ret z
        ld de,y_ron
        ld a,2
        jr rad_msg
; SPACE in the radar view (sp_fire, game.asm): transmitter on / off
rad_txt:
        ld a,(rad_tx)
        xor 1
        ld (rad_tx),a
        ld de,y_ron
        ld a,2
        jr nz,rad_msg
        ld de,y_roff
        ld a,1
; message line: DE = code3 text (copied to tut_buf, page 0/1), A = colour
rad_msg:
        push af
        ld hl,tut_buf
        ex de,hl
.c:     ld a,(hl)
        ld (de),a
        inc hl
        inc de
        or a
        jr nz,.c
        pop af
        ld de,tut_buf
        jp post_msg

rad_pal:
        ld hl,pal_buf
        ld b,NB_VIEW
.l:     ld (hl),RAD_C0
        inc hl
        ld (hl),RAD_C1
        inc hl
        ld (hl),RAD_C2
        inc hl
        ld (hl),RAD_C3
        inc hl
        djnz .l
        ld hl,0
        ld (hp_cur),hl
        ld (hp_cur+2),hl
        xor a
        ld (need_pal),a
        inc a
        ld (pal_req),a
        ret

rad_render:
        ld a,(need_pal)
        or a
        call nz,rad_pal
        ld a,VIEW_H
        call vclear
        ld a,255
        ld (hl_ymin),a
        xor a
        ld (hl_ymax),a
        ld (rad_hit),a
        ld (rad_bh),a
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld bc,4*256+1
        call at_rowcol
        ld de,y_radar
        call pstr
        ld bc,4*256+18
        call at_rowcol
        ld a,(view_brg+1)
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,CH_DEG
        call pchar
        ; range scale
        ld bc,(RAD_Y+8)*256+4
        call at_rowcol
        ld de,y_rkm
        call pstr
        ld hl,RAD_X0
        ld b,9
.tk:    push bc
        push hl
        ex de,hl
        ld b,RAD_Y+2
        ld c,3
        ld l,1
        ld a,1
        call vfill
        pop hl
        ld de,31                ; 2000 m / 64
        add hl,de
        pop bc
        djnz .tk
        ; can it work?
        ld de,y_rdeep
        ld a,(sub_depth+1)
        cp 15
        jr nc,.dead
        ld de,y_rdmg
        ld a,(sec_cond+1)       ; tower (antenna mast) below 50%
        cp 50
        jr c,.dead
        ld de,y_ropen           ; not transmitting: flat trace
        ld a,(rad_tx)
        or a
        jr nz,.live
.dead:  push de
        ld bc,(RAD_Y-40)*256+9
        call at_rowcol
        pop de
        call pstr
        ld b,RAD_Y
        ld de,RAD_X0
        ld hl,RAD_X1
        ld a,2
        call hline
        jp swap_view
.live:
        ld de,0                 ; the transmitter pulse ("main bang")
        ld c,RAD_HMAX-10
        ld a,3
        call rad_peak
        ; noise ("grass") along the trace
        ld de,RAD_X0
.gr:    push de
        call rnd
        and 3
        inc a
        ld c,a
        ld a,RAD_Y+1
        sub c
        ld b,a
        ld l,2
        ld a,2
        call vfill
        pop de
        inc de
        inc de
        ld hl,RAD_X1
        or a
        sbc hl,de
        jr nz,.gr
        ; land along the bearing
        ld hl,rad_pf
        ld de,RAD_STEP
        ld b,RAD_NP
.ld:    ld a,(hl)
        or a
        jr z,.ln
        push bc
        push de
        push hl
        add a,a
        add a,a
        add a,a
        add a,a                 ; class * 16
        ld c,a
        call rnd
        and 15
        add a,c
        ld c,a
        ld (rad_hit),a
        ld a,(rad_bh)           ; nearest coast = the range readout, unless
        or a                    ; a ship or plane echo (height >= 3) wins
        jr nz,.lr
        inc a
        ld (rad_bh),a
        ld (rad_best),de
.lr:    ld a,2
        call rad_peak
        pop hl
        pop de
        pop bc
.ln:    inc hl
        push hl
        ld hl,RAD_STEP
        add hl,de
        ex de,hl
        pop hl
        djnz .ld
        ; ships
        ld ix,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        cp T_ESUB               ; a submerged submarine gives no echo
        jr nz,.re
        ld a,(ix+SH_LOST)
        or a
        jr nz,.sn
.re:    ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.sn
        ld a,(ix+SH_BRG+1)
        call rad_beam
        jr z,.sn
        ld a,(ix+SH_TYPE)
        ld e,a
        ld d,0
        ld hl,rad_rmax-1
        add hl,de
        ld h,(hl)
        ld l,0
        ld e,(ix+SH_DIST)
        ld d,(ix+SH_DIST+1)
        xor a
        ld (rad_got),a
        call rad_tgt
        ld a,(rad_got)
        or a
        jr z,.sn
        pop bc                  ; radar fix for the chart: minute + 1
        push bc
        ld a,MAX_SHIPS
        sub b
        ld e,a
        ld d,0
        ld hl,rad_plot
        add hl,de
        ld a,(clk_min)
        inc a
        ld (hl),a
.sn:    pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .sl
        ; the patrol plane
        ld a,(rad_air)          ; air_st 1..3 flying
        dec a
        cp 3
        jr nc,.na
        ld a,(rad_air+2)
        call rad_beam
        jr z,.na
        ld hl,RAD_AIR
        ld de,(rad_air+4)
        call rad_tgt
.na:    ; range of the strongest echo
        ld bc,(RAD_Y+18)*256+4
        call at_rowcol
        ld a,(rad_bh)
        or a
        ld de,y_rnone
        jr z,.rp
        ld de,y_rtgt
        call pstr
        ld hl,(rad_best)
        ld b,5
        call pnum
        ld de,y_rm
.rp:    call pstr
        call xc_rad_dial        ; aerial dial (code2, via page 0/1)
        jp swap_view

; A = absolute bearing (byte) of a target -> Z: outside the beam,
; else rad_f = 1..RAD_BEAM (strength towards the middle)
rad_beam:
        ld hl,view_brg+1
        sub (hl)
        jp p,.p
        neg
.p:     cp RAD_BEAM
        jr nc,.out
        ld b,a
        ld a,RAD_BEAM
        sub b
        ld (rad_f),a
        or a
        ret
.out:   xor a
        ret

; HL = range limit for this target, DE = distance: peak height
; (limit - d) / 128 * rad_f / 8 (+ jitter), remembered if the strongest
rad_tgt:
        or a
        sbc hl,de
        ret c
        ld a,1
        ld (rad_got),a
        push de
        add hl,hl
        ld e,h                  ; (limit - d) / 128
        ld d,0
        ld a,(rad_f)
        call mul16x8
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        call rnd
        and 3
        add a,l
        add a,3
        ld c,a
        pop de
        ld (rad_hit),a
        ld a,(rad_bh)
        cp c
        jr nc,.nb
        ld a,c
        ld (rad_bh),a
        ld (rad_best),de
.nb:    ld a,3
; DE = distance (m), C = height, A = colour: a peak on the trace
rad_peak:
        ld (rad_c),a
        ld a,c
        cp RAD_HMAX
        jr c,.h
        ld a,RAD_HMAX
.h:     ld c,a
        ld a,d
        cp 16000/256
        ret nc
        ld b,6
.sh:    srl d
        rr e
        djnz .sh
        ld hl,RAD_X0-4
        add hl,de
        ex de,hl                ; x - 4
        push bc
        push de
        srl c                   ; shoulders: half height, 10 px
        inc c
        ld a,RAD_Y+1
        sub c
        ld b,a
        ld l,10
        ld a,(rad_c)
        call vfill
        pop de
        pop bc
        inc de
        inc de
        inc de
        ld a,RAD_Y+1
        sub c
        ld b,a
        ld l,4
        ld a,(rad_c)
        jp vfill

; escorts may intercept the transmissions: once a game second each
; escort within RAD_ESM gets a fix on the boat with a 2/16 chance
rad_esm:
        ld a,(sub_depth+1)      ; aerial under water: nothing to hear
        cp 15
        ret nc
        ld a,(clk_sec)
        ld hl,rad_sec
        cp (hl)
        ret z
        ld (hl),a
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld a,TF_ESCORT
        call ty_flag
        jr z,.n
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,RAD_ESM
        or a
        sbc hl,de
        jr nc,.n
        call rnd
        and 15
        cp 2
        call c,contact
.n:     pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ret

; range limit by ship type (x 256 m): freighter, tanker, destroyer,
; torpedo boat, ally sub, cruiser, ally destroyer, hospital ship
rad_rmax:   db 13000/256, 14000/256, 10000/256, 9000/256, 4000/256, 14000/256, 10000/256, 13000/256
rad_f:      db 0
rad_c:      db 0
rad_bh:     db 0            ; height of the strongest ship/plane echo
rad_best:   dw 0            ; its range
rad_hit:    db 0            ; something echoed this frame (training)
rad_sec:    db 0
rad_got:    db 0
