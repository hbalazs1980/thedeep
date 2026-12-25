; =====================================================================
;  a new convoy: route, formation, ships (code3 since BUILD 299, was in
;  ships.asm; called through yc_hl)
; =====================================================================
convoy_spawn:
        ld hl,conv_num
        inc (hl)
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
        ld a,(mis_rec+MR_NE)
        ld (cs_ne),a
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

form_merchant:
        dw 0,0, 0,-700, 0,700, -800,-350, -800,350
form_escort:
        dw 1600,0, -300,-1500, -300,1500, -1800,0

