; =====================================================================
;  a new convoy: route, formation, ships (code3 since BUILD 299, was in
;  ships.asm; called through yc_hl)
; =====================================================================
; Breakthrough (BUILD 353, Balázs 2026-12-31 "A 8. Kuldetes ... tul konnyu volt
; ... Nem talalkoztam senkivel"): three or four destroyers in a line patrol
; across every way to Malta, from Gozo to the south edge and back (A - B, about
; 11 km from the harbour).  mex.asm mx_tick calls this too, when the centre is
; past one of the ends, or nowhere yet (0): then they come at once.
RB_AX   equ 41                  ; 256 m units
RB_AY   equ 188
RB_BX   equ 78
RB_BY   equ 232
RB_SE   equ 101                 ; course A -> B
; from logst.asm ev_kind: a new or loaded game asks for its texts first
; (mex.asm mx_tick), else the picture of a schooner is wanted
ev_kx:  ld a,(rn_txt)
        or a
        jp nz,ev_kd
; what the radio and the task line call the ships of this mission: a convoy,
; warships only (missions 15, 17, 23, 33), the patrol off Malta -> A = its type
ev_tx:  ld a,1
        ld (rn_txt),a
        call ev_war
        ld hl,ev_tn             ; (also the patrol: only its first text matters)
        jr z,.t
        ld hl,ev_tw
.t:     ld b,4
.n:     push bc
        ld e,(hl)
        inc hl
        ld d,(hl)               ; text pair
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)               ; where it goes (page 0/1)
        inc hl
        push hl
        ld h,b
        ld l,c
        call .put
        pop hl
        pop bc
        djnz .n
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        ret nz
        ld de,ex_pat_hu
        ld hl,m_convoy
        call .put
        ld a,MT_RUN
        ret
.put:   call ov_lang
.rc:    ld a,(de)
        ld (hl),a
        inc de
        inc hl
        or a
        jr nz,.rc
        ret
ev_tn:  dw ex_con_hu,m_convoy, ex_srn_hu,p_srch, ex_ctn_hu,r_cont, ex_rnn_hu,m_rnone
ev_tw:  dw ex_war_hu,m_convoy, ex_srw_hu,p_srch, ex_ctw_hu,r_cont, ex_rnw_hu,m_rnone
; NZ: no merchants in this mission, only warships (keeps BC, DE, HL)
ev_war: ld a,(game_mode)
        cp GM_FREE              ; (sizes from the setup page: always a convoy)
        ret z
        ld a,(mis_rec+MR_NM)
        cp 1
        sbc a,a                 ; FF: none
        ret
ev_conv:
        call ev_tx
        cp MT_RUN
        jr nz,.conv
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.any:   ld a,(ix+SH_TYPE)
        or a
        jp nz,rb_turn
        add ix,de
        djnz .any
        ld a,(conv_wait+1)      ; from mx_tick: the next second, by ships.asm (rn_set)
        cp 900/256
        jr z,.conv
        or a                    ; (counted down already: leave it)
        ret z
        ld hl,1
        ld (conv_wait),hl
        ret
.conv:
        ld hl,conv_num
        inc (hl)
        ld a,(game_mode)        ; (career: MR_CFG = hours of passage, wp_pos)
        cp GM_CAREER
        jr z,.grow
        ld a,(mis_rec+MR_CFG)   ; free patrol setup: fixed convoy size
        and 7
        jr z,.grow
        dec a
        ld (hl),a
.grow:
        xor a
        ld (rep_on),a
        ld (atk_sig),a
        ld (conv_alert),a
        ld (conv_seen),a
        ; clear ships
        ld hl,ships
        ld bc,CONV_SLOTS*SH_SIZE
.clr:   ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.clr
        ; direction
        call rnd
        and 3
        ld b,a
        ld a,(mis_rec+MR_CDIR)
        cp 4
        jr c,.dm
        ld a,b
.dm:    ld (cs_dir),a
        call rnd
        and 31
        sub 16
        ld b,a                  ; heading variation
        call rnd
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl               ; 0..32640
        ld de,16000
        add hl,de               ; cross position 16000..48640
        ex de,hl
        ld ix,conv_obj
        xor a
        ld (ix+2),a
        ld (ix+5),a
        ld a,(cs_dir)
        or a
        jr nz,.d1
        ; W -> E
        ld hl,2400
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld a,64
        jr .dset
.d1:    dec a
        jr nz,.d2
        ; E -> W
        ld hl,62600
        ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld a,192
        jr .dset
.d2:    dec a
        jr nz,.d3
        ; N -> S
        ld hl,2400
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+3),e
        ld (ix+4),d
        ld a,128
        jr .dset
.d3:    ; S -> N
        ld hl,62600
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+3),e
        ld (ix+4),d
        xor a
.dset:  add a,b
        ld (conv_head),a
        ld (cs_base),a
        call rnd
        and 3
        add a,7
        ld h,a
        ld l,0
        ld a,(mis_rec+MR_CSPD)
        or a
        jr z,.rs
        ld h,a
.rs:    ld (conv_spd),hl
        ld hl,500
        ld (conv_zig),hl
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        jr nz,.nrb
        call rnd                ; the patrol: at either end
        call rb_end
.nrb:
        ; number of merchants: 2 + conv_num (max 5)
        ld a,(conv_num)
        inc a
        cp 6
        jr c,.nm
        ld a,5
.nm:    ld (cs_nm),a
        ; escorts: 1 + conv_num/2 (max 3)
        ld a,(conv_num)
        srl a
        inc a
        cp 4
        jr c,.ne
        ld a,3
.ne:    ld (cs_ne),a
        ld a,(game_mode)
        cp GM_FREE
        jr z,.cnt
        ld a,(mis_rec+MR_NM)
        ld (cs_nm),a
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        ld a,(mis_rec+MR_NE)
        jr nz,.ner
        ld b,a                  ; one more at normal and hard, not for a boat
        ld a,(mis_rec+MR_FLAGS) ; that is damaged already; at most four
        rla
        ld a,(difficulty)
        jr nc,.nd
        xor a
.nd:    or a
        ld a,b
        jr z,.n4
        inc a
.n4:    cp 5
        jr c,.ner
        ld a,4
.ner:   ld (cs_ne),a
        xor a
        ld b,a
        ld a,(mis_rec+MR_TYPE)
        cp MT_TANK
        jr nz,.ft
        ld a,(mis_rec+MR_GOAL)
        ld b,a
.ft:    ld a,b
        ld (cs_ft),a
.cnt:   ; create ships
        ld ix,ships
        ld iy,form_merchant
        ld a,(cs_nm)
        or a
        jr z,.mkd
        ld b,a
.mk:    push bc
        ld a,(cs_ft)
        or a
        jr z,.nft
        dec a
        ld (cs_ft),a
        ld a,T_TANKER
        jr .tk
.nft:   call rnd
        cp 80
        ld a,T_TANKER
        jr c,.tk
        ld a,T_FREIGHTER
.tk:    call place_ship
        pop bc
        ld de,SH_SIZE
        add ix,de
        ld de,4
        add iy,de
        djnz .mk
.mkd:   ld iy,form_escort
        ld a,(mis_rec+MR_TYPE)
        cp MT_RUN
        jr nz,.fe
        ld iy,form_patrol
        ld a,(conv_head)        ; from the end B the sea is on the other side
        rla
        jr nc,.fe
        ld iy,form_patrol_b
.fe:
        ld a,(cs_ne)
        or a
        ret z
        ld b,a
.me:    push bc
        ; the Italian escort forces relied heavily on torpedo boats
        call rnd
        cp 110
        ld a,T_TORPBOAT
        jr c,.mt
        ld a,T_DESTROYER
.mt:    call place_ship
        pop bc
        ld de,SH_SIZE
        add ix,de
        ld de,4
        add iy,de
        djnz .me
        ret

; the patrol is past an end of its line: back
rb_turn:
        ld a,(conv_obj+7)
        sub (RB_AY+RB_BY)/2     ; the southern half: B
        ccf
        sbc a,a
; A bit 7 = 1: the end B, else A
rb_end: ld hl,RB_AX*256+RB_AY
        ld c,RB_SE
        rla
        jr nc,.a
        ld hl,RB_BX*256+RB_BY
        ld c,RB_SE+128
.a:     ld a,h
        ld (conv_obj+4),a
        ld a,l
        ld (conv_obj+7),a
        ld a,c
        ld (conv_head),a
        ld (cs_base),a
        ld hl,420
        ld (conv_zig),hl
        xor a
        ld (conv_obj+3),a
        ld (conv_obj+6),a
        ret

form_patrol:                    ; 3.5 km apart along the line, the fourth to seaward
        dw 3500,0, -3500,0, 0,0, 0,-3500
form_patrol_b:
        dw 3500,0, -3500,0, 0,0, 0,3500
form_merchant:
        dw 0,0, 0,-700, 0,700, -800,-350, -800,350
form_escort:
        dw 1600,0, -300,-1500, -300,1500, -1800,0

