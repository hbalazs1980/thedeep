; =====================================================================
;  career award + service record (uniform page): overlay over tx_block
;  (DAT entry carc), called through the stubs in src/logst.asm.
; =====================================================================
; award after a successful career mission: rank, medals
ca_award:                       ; award, then the service record page
        call ca_aw
        jp ca_uniform
ca_aw:
        ld hl,(car_tons)
        ld de,(score_t)
        add hl,de
        ld (car_tons),hl
        ld a,(score_n)
        ld e,a
        ld d,0
        ld hl,(car_ships)
        add hl,de
        ld (car_ships),hl
        xor a
        ld (new_rank),a
        ld (new_medals),a
        ld a,(mis_no)
        inc a
        ld (mis_no),a
        ld c,a                  ; missions done
        ; promotions
        ld hl,promo_at
        ld b,5
.pl:    ld a,(hl)
        cp c
        jr nz,.pn
        ld a,(car_rank)
        inc a
        ld (car_rank),a
        ld (new_rank),a
.pn:    inc hl
        djnz .pl
        ; medals
        ld hl,medal_at
        ld b,7
        ld d,1
.ml:    ld a,(hl)
        cp c
        jr nz,.mn
        ld a,d
        call .give
.mn:    inc hl
        sla d
        djnz .ml
        ; mention in despatches: tonnage mission with double the goal
        ld a,(car_medals)
        bit 7,a
        ret nz
        ld a,(mis_rec+MR_TYPE)
        or a
        ld a,c
        jr nz,.late
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,20
        push bc
        call mul_hl_de
        pop bc
        ex de,hl
        ld hl,(score_t)
        or a
        sbc hl,de
        jr nc,.mid
        ld a,c
.late:  cp 23                   ; Pedestal (was 20)
        ret c
.mid:   ld a,0x80
.give:  ld e,a
        ld a,(car_medals)
        or e
        ld (car_medals),a
        ld a,(new_medals)
        or e
        ld (new_medals),a
        ret

promo_at:   db 2, 7, 16, 26, NMIS   ; old 2,7,14,22,30 shifted by the 5 new missions
medal_at:   db 3, 9, 5, 13, 20, 29, NMIS     ; bits 0..6
; ---------------------------------------------------------------------
; main menu MY UNIFORM (Balázs 2026-12-19): the service record of the
; saved career, with the finale tune; without a career a short notice
ca_view:
        ld hl,mis_no            ; like career_load, but a finished career
        ld de,car_name          ; keeps its 35 missions
        ld bc,CAR_LEN
        call file_read
        jr nz,.none
        xor a
        ld (new_rank),a
        ld (new_medals),a
        call music_finale
        call ca_uniform
        jp music_title
.none:  xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,o_utit_hu
        ld hl,o_unone_hu
        ld bc,o_unone2_hu
        ld a,(lang)
        or a
        jr z,.h
        ld de,o_utit_en
        ld hl,o_unone_en
        ld bc,o_unone2_en
.h:     push bc
        push hl
        ld b,1
        ld a,2
        call scr_ctext
        pop de
        ld b,10
        ld a,1
        call scr_ctext
        pop de
        ld b,12
        ld a,3
        call scr_ctext
        ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        jp scr_wait

; ---------------------------------------------------------------------
; service record: uniform with rank rings and medals
ca_uniform:
        xor a
        call scr_open
        ld a,D_UNIFORM
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        ; keep the medal sprites
        MAPSEG SEG_PN
        ld hl,WIN+PIC_BYTES+PIC_BANDS*8
        ld de,spr_buf
        ld bc,4*70
        ldir
        call pic_setup
        call pic_clear_text
        call draw_rank
        call draw_medals
        ; text
        ld a,(car_rank)
        add a,a
        ld l,a
        ld h,0
        ld de,rank_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,19
        ld a,2
        call scr_ctext
        ld de,s_umis
        ld b,21
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_no)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,s_utons
        ld b,21
        ld c,18
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(car_tons)
        call ptons
        ; what is new
        ld b,22
        ld a,(new_rank)
        or a
        jr z,.nr
        push bc
        ld de,s_promo
        ld c,2
        ld a,2
        call scr_text
        ld a,1                  ; and the new rank after it (Balázs: the
        ld (txt_fg),a           ; bare label was not clear)
        ld a,' '
        call pchar
        ld a,(car_rank)
        add a,a
        ld l,a
        ld h,0
        ld de,rank_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        call pstr
        pop bc
        inc b
.nr:    ld a,(new_medals)
        ld c,0
.nm:    or a
        jr z,.done
        rra
        jr nc,.nx
        push af
        push bc
        ld a,c
        add a,a
        ld l,a
        ld h,0
        ld de,medal_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,b
        cp 25
        jr nc,.skip
        push de
        ld de,s_award
        ld c,1
        ld a,2
        call scr_text
        pop de
        ld a,1
        ld (txt_fg),a
        ld a,' '
        push de
        call pchar
        pop de
        call pstr
.skip:  pop bc
        pop af
        inc b
.nx:    inc c
        jr .nm
.done:  jp scr_wait
medal_strs: dw d_0, d_1, d_2, d_3, d_4, d_5, d_6, d_7

; 16-colour box: B = y, C = h, D = x byte, E = width bytes, A = colour index
fill16:
        push hl
        ld hl,car_c16           ; own copy: gen/pics.inc tbl_c16 is in code2, this overlay runs with seg_y
        add a,l
        ld l,a
        jr nc,.n
        inc h
.n:     ld a,(hl)
        pop hl
        ld (f16_c),a
.row:   push bc
        push de
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld bc,view_rowaddr
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld c,d
        ld b,0
        add hl,bc
        ld b,e
        ld a,(f16_c)
.b:     ld (hl),a
        inc hl
        djnz .b
        pop de
        pop bc
        inc b
        dec c
        jr nz,.row
        ret
f16_c:  db 0

; sleeve rings by rank (gold = index 2), both cuffs
draw_rank:
        ld a,(car_rank)
        or a
        jr nz,.rings
        ; midshipman: white collar patches
        ld b,12
        ld c,5
        ld d,29
        ld e,3
        ld a,5
        call fill16
        ld b,12
        ld c,5
        ld d,48
        ld e,3
        ld a,5
        jp fill16
.rings: ld hl,ring_tab-4
        ld de,4
.f:     add hl,de
        dec a
        jr nz,.f
        ld b,4
.r:     ld a,(hl)
        or a
        jr z,.n
        push bc
        push hl
        ld b,a                  ; y
        ld c,2
        cp 138                  ; lieutenant-commander: thin middle ring
        jr nz,.th
        ld c,1
.th:    ld d,1
        ld e,13
        ld a,2
        push bc
        call fill16
        pop bc
        ld d,67
        ld e,12
        ld a,2
        call fill16
        pop hl
        pop bc
.n:     inc hl
        djnz .r
        ; executive curl above the top ring
        ld a,(car_rank)
        ld hl,ring_tab-4
        ld de,4
.f2:    add hl,de
        dec a
        jr nz,.f2
        ld a,(hl)
        sub 4
        ld b,a
        ld c,4
        ld d,6
        ld e,2
        ld a,2
        push bc
        call fill16
        pop bc
        ld d,72
        ld e,2
        ld a,2
        jp fill16

; 16-colour pixel byte per colour (same as tbl_c16)
car_c16:    db 0x00,0xC0,0x0C,0xCC,0x30,0xF0,0x3C,0xFC,0x03,0xC3,0x0F,0xCF,0x33,0xF3,0x3F,0xFF

; ring y positions per rank 1..5 (0 = none)
ring_tab:
        db 140,0,0,0            ; sub-lieutenant
        db 136,140,0,0          ; lieutenant
        db 134,138,141,0        ; lt-cdr (thin middle ring)
        db 132,136,140,0        ; commander
        db 128,132,136,140      ; captain

; ribbons + medals in order of precedence
draw_medals:
        ld a,RIB_X
        ld (dm_x),a
        ld hl,med_order
.lp:    ld a,(hl)
        cp 0xFF
        ret z
        push hl
        ld b,a
        ld a,(car_medals)
        and b
        jr z,.nx
        inc hl
        ; ribbon pattern
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld a,(dm_x)
        ld d,a
        ld c,5
.st:    push bc
        push de
        push hl
        ld a,(hl)
        ld b,RIB_Y
        ld c,8
        ld e,1
        call fill16
        pop hl
        pop de
        pop bc
        inc hl
        inc d
        dec c
        jr nz,.st
        pop hl
        inc hl
        inc hl
        ld a,(hl)               ; sprite
        call .spr
        pop hl
        push hl
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)               ; bar / rosette bit
        ld b,a
        ld a,(car_medals)
        and b
        jr z,.nb
        ld a,(dm_x)
        add a,2
        ld d,a
        ld b,RIB_Y+3
        ld c,2
        ld e,1
        ld a,2
        call fill16
.nb:    ld a,(dm_x)
        add a,5
        ld (dm_x),a
.nx:    pop hl
        ld de,5
        add hl,de
        jr .lp
; medal sprite A below the ribbon at dm_x
.spr:   ld l,a
        ld h,0
        ld de,70
        call mul_hl_de
        ld de,spr_buf
        add hl,de
        ld b,RIB_Y+8
        ld c,14
.sr:    push bc
        push hl
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(dm_x)
        add a,e
        ld e,a
        jr nc,.sn
        inc d
.sn:    pop hl
        ld bc,5
        ldir
        pop bc
        inc b
        dec c
        jr nz,.sr
        ret

; medal bit, ribbon pattern, sprite, bar bit
med_order:
        db 0x40 : dw rib_vc : db 0, 0
        db 0x10 : dw rib_dso : db 1, 0x20
        db 0x04 : dw rib_dsc : db 2, 0x08
        db 0x01 : dw rib_star : db 3, 0x80
        db 0x02 : dw rib_afr : db 3, 0
        db 0xFF
; ribbon band palette: 0 navy 1 navyd 2 gold 3 red 4 dkblue 5 white 6 ltblue 7 sand
rib_vc:     db 3,3,3,3,3
rib_dso:    db 4,3,3,3,4
rib_dsc:    db 4,4,5,4,4
rib_star:   db 4,4,3,6,6
rib_afr:    db 7,4,3,6,7
