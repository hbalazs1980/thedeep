; =====================================================================
;  career award + service record (uniform page): overlay over tx_block
;  (DAT entry carc), called through the stubs in src/logst.asm.
; =====================================================================
; award after a successful career mission: rank, medals
ca_award:                       ; award, then the service record page
        xor a
        ld (new_sm),a
        call ca_aw
        call bnew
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
        ld hl,car_cap           ; and its patrol log: bonus tasks (bheld)
        ld de,log_name
        ld bc,LOG_LEN
        call file_read
        xor a
        ld (new_rank),a
        ld (new_medals),a
        ld (new_bm),a
        ld (new_sm),a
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
        ld bc,4*SPR_LEN
        ldir
        call draw_bmed          ; bonus medals straight from the loaded file
        call draw_smed          ; and those of the special operations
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
        call bheld              ; bonus tasks done so far (2026-12-21),
        ld a,d                  ; shown once there is one
        or a
        jr z,.u2
        push de
        ld de,o_ubon_hu
        call lgc
        ld b,20
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        pop de
        ld a,d
        ld l,a
        ld h,0
        ld b,1
        cp 10
        jr c,.u1
        inc b
.u1:    call pnum
        ld de,o_u10_hu
        call lgc
        call pstr
.u2:    ld de,o_ucr_hu          ; the crew by the missions won (subc.asm cr_set)
        call lgc
        ld b,20
        ld c,18
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_no)
        ld de,o_cr0_hu
        cp 5
        jr c,.cr
        ld de,o_cr1_hu
        cp 12
        jr c,.cr
        ld de,o_cr2_hu
        cp 22
        jr c,.cr
        ld de,o_cr3_hu
.cr:    call lgc
        call pstr
        ld de,s_umis_hu
        call ov_lang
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
        ld de,s_promo_hu
        call ov_lang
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
        call ov_lang
        ld a,b
        cp 25
        jr nc,.skip
        push de
        ld de,s_award_hu
        call ov_lang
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
.done:  ld a,(new_bm)           ; bonus-only medals (2026-12-21)
        ld c,0
.bl:    or a
        jr z,.bw
        rra
        jr nc,.bn
        push af
        push bc
        ld a,b
        cp 25
        jr nc,.bk
        ld de,s_award_hu
        call ov_lang
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        ld a,' '
        call pchar
        pop bc
        push bc
        ld a,c
        add a,a
        ld l,a
        ld h,0
        ld de,bm_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        call lgc
        call pstr
.bk:    pop bc
        pop af
        inc b
.bn:    inc c
        jr .bl
.bw:    ld a,(new_sm)           ; the special operation just done
        or a
        jr z,.sw
        dec a
        call .aw
        jr nz,.sb
        ld a,(new_sm)           ; its second one: a bar
        dec a
        ld l,a
        ld h,0
        ld de,so_cnt
        add hl,de
        ld a,(hl)
        dec a
        jr z,.s1
        push bc
        ld de,o_sbar_hu
        call lgc
        call pstr
        pop bc
.s1:    inc b
        ld a,(so_all)           ; all six
        cp SP_N
        jr nz,.sw
        ld a,3
        call .aw
.sb:    inc b
.sw:    ld a,(so_all)           ; how many are done
        or a
        jr z,.se
        ld a,b
        cp 25
        jr nc,.se
        ld de,o_sops_hu
        call lgc
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(so_all)
        add a,'0'
        call pchar
        ld de,o_sof
        call pstr
.se:    jp scr_wait
; "AWARD: " + name A on row B; NZ: no room.  Keeps B
.aw:    ld c,a
        ld a,24
        cp b
        ld a,b
        jr c,.no
        push bc
        ld de,s_award_hu
        call ov_lang
        ld c,1
        ld a,2
        call scr_text
        ld a,1
        ld (txt_fg),a
        ld a,' '
        call pchar
        pop bc
        push bc
        ld a,c
        add a,a
        ld l,a
        ld h,0
        ld de,so_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        call lgc
        call pstr
        pop bc
        xor a
        ret
.no:    or 1
        ret
so_strs: dw o_s0_hu, o_s1_hu, o_s2_hu, o_s3_hu
medal_strs: dw d_0_hu, d_1_hu, d_2_hu, d_3_hu, d_4_hu, d_5_hu, d_6_hu, d_7_hu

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
dm_x:   db 0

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

; ribbons + medals in order of precedence (2026-12-21, Balázs: rows top to
; bottom = regular ribbons, regular medals, bonus ribbons, bonus medals; no
; button under them; everything on the jacket front -> 8 px = 4 bytes each,
; raw pixel bytes from tools/pics.py: R_*, PX_L/PX_R pixel masks, GOLD2)
draw_medals:
        call bheld
        ld a,e
        ld (bn_hd),a
        ld a,RIB_X
        ld (dm_x),a
        ld hl,med_order
.lp:    ld a,(hl)
        cp 0xFF
        jp z,draw_brow
        push hl
        ld b,a
        ld a,(car_medals)
        and b
        jr z,.nx
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)               ; sprite
        inc hl
        ld c,(hl)               ; bar bit
        push bc
        push af
        ex de,hl
        ld b,RIB_Y
        ld c,8
        call rib4
        pop af
        ld l,a
        ld h,0
        ld de,SPR_LEN
        call mul_hl_de
        ld de,spr_buf
        add hl,de
        ld b,RIB_Y+8
        call spr11
        pop bc
        ld a,c                  ; DSO with all 10 bonus tasks: second bar,
        cp 0x20                 ; two gold marks (pixels 2 and 5)
        jr nz,.sg
        ld a,(bn_hd)
        and 0x20
        jr z,.sg
        ld a,1
        ld c,PX_R
        call setmk
        ld a,2
        ld c,PX_L
        call setmk
        jr .n2
.sg:    ld a,(car_medals)       ; bar / rosette: gold pixels 3 and 4
        and c
        jr z,.n2
        ld a,1
        ld c,PX_L
        call setmk
        ld a,2
        ld c,PX_R
        call setmk
.n2:    ld a,(dm_x)
        add a,4
        ld (dm_x),a
.nx:    pop hl
        ld de,5
        add hl,de
        jp .lp

; B = y -> DE = picture row y + dm_x (HL, A changed)
rowx:   ld l,b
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
        ret nc
        inc d
        ret
; HL = 4 ribbon bytes, B = y, C = rows
rib4:   push bc
        push hl
        call rowx
        pop hl
        push hl
        ld bc,4
        ldir
        pop hl
        pop bc
        inc b
        dec c
        jr nz,rib4
        ret
; HL = medal sprite (4 x 11 bytes), B = y
spr11:  ld c,11
.r:     push bc
        push hl
        call rowx
        pop hl
        ld bc,4
        ldir
        pop bc
        inc b
        dec c
        jr nz,.r
        ret
; gold mark on the ribbon, 2 rows from RIB_Y+3: byte dm_x+A, C = mask of
; the pixel that keeps its colour
setmk:  ld (mk_o),a
        ld a,c
        ld (mk_m),a
        ld a,(mk_row)
        ld b,a
        call .one
        inc b
.one:   push bc
        call rowx
        ld a,(mk_o)
        add a,e
        ld e,a
        jr nc,.n
        inc d
.n:     ld a,(mk_m)
        ld c,a
        ld a,(de)
        and c
        ld l,a
        ld a,c
        cpl
        and GOLD2
        or l
        ld (de),a
        pop bc
        ret
mk_o:   db 0
mk_m:   db 0
mk_row: db RIB_Y+3

; medal bit, ribbon, sprite, bar bit
med_order:
        db 0x40 : dw rib_vc : db 0, 0
        db 0x10 : dw rib_dso : db 1, 0x20
        db 0x04 : dw rib_dsc : db 2, 0x08
        db 0x01 : dw rib_star : db 3, 0x80
        db 0x02 : dw rib_afr : db 3, 0
        db 0xFF
; bonus-only ribbons: lines 72-78 (picture band RIB_BAND+3 = P_RIB2)
BR_Y    equ RIB_Y+24
draw_brow:
        ld a,RIB_X
        ld (dm_x),a
        ld hl,bm_order
.l:     ld a,(hl)
        or a
        ret z
        push hl
        ld b,a
        ld a,(bn_hd)
        and b
        jr z,.x
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld b,BR_Y
        ld c,7
        call rib4
        ld a,(dm_x)
        add a,4
        ld (dm_x),a
.x:     pop hl
        inc hl
        inc hl
        inc hl
        jr .l
; bonus-only medals under their ribbons, lines 80-90; sprites 4..8 of
; uniform.bin, copied from the file (SEG_PN mapped, ca_uniform) before
; pic_clear_text wipes them (spr_buf keeps only the first 4)
BM_Y    equ RIB_Y+32
draw_bmed:
        call bheld
        ld a,e
        ld (bn_hd),a
        ld a,RIB_X
        ld (dm_x),a
        ld hl,bm_order
        ld de,WIN+PIC_BYTES+PIC_BANDS*8+4*SPR_LEN
.l:     ld a,(hl)
        or a
        ret z
        push hl
        push de
        ld b,a
        ld a,(bn_hd)
        and b
        jr z,.x
        ex de,hl
        ld b,BM_Y
        call spr11
        ld a,(dm_x)
        add a,4
        ld (dm_x),a
.x:     pop de
        ld hl,SPR_LEN
        add hl,de
        ex de,hl
        pop hl
        inc hl
        inc hl
        inc hl
        jr .l
bm_order:
        db 0x10 : dw rb_obe     ; OBE (military): rose pink, pearl grey edges and centre
        db 0x01 : dw rb_grk     ; Greek War Cross 1940: red, blue centre stripe
        db 0x02 : dw rb_pol     ; Polish Cross of Valour: crimson, two white stripes
        db 0x04 : dw rb_crx     ; Croix de Guerre 1939: red, green stripes
        db 0x08 : dw rb_lom     ; Legion of Merit: crimson, white edges
        db 0

; -> E = bonus medals held (bit 0 Greek War Cross: first task, 1 Polish
; Cross of Valour: mission 12, 2 Croix de Guerre: 27, 3 Legion of Merit: 33,
; 4 OBE: 5 tasks, 5 second bar to the DSO: all 10), D = tasks done
; (bit 7 of the tries byte of each patrol log entry, log.asm)
bheld:  ld hl,car_log+3
        ld bc,NMIS*256
.l:     bit 7,(hl)
        jr z,.n
        inc c
.n:     inc hl
        inc hl
        inc hl
        inc hl
        djnz .l
        ld d,c
        ld e,b
        ld a,c
        or a
        jr z,.c
        set 0,e
        cp 5
        jr c,.c
        set 4,e
        cp 10
        jr c,.c
        set 5,e
.c:     ld a,(car_log+11*4+3)
        rla
        jr nc,.p
        set 1,e
.p:     ld a,(car_log+26*4+3)
        rla
        jr nc,.q
        set 2,e
.q:     ld a,(car_log+32*4+3)
        rla
        ret nc
        set 3,e
        ret
; after ca_aw (mis_no already counts this mission): new_bm = what the
; bonus task of this mission brought
bnew:   xor a
        ld (new_bm),a
        ld a,(bn_st)
        rla
        ret nc
        ld a,(mis_no)
        dec a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,car_log+3
        add hl,de
        push hl
        res 7,(hl)
        call bheld
        pop hl
        set 7,(hl)
        push de
        call bheld
        pop bc
        ld a,c
        xor e
        ld (new_bm),a
        ret
; DE = HU text -> the text of (lang) (the EN one follows it)
lgc:    ld a,(lang)
        or a
        ret z
.s:     ld a,(de)
        inc de
        or a
        jr nz,.s
        ret
bm_strs:    dw o_m0_hu, o_m1_hu, o_m2_hu, o_m3_hu, o_m4_hu, o_m5_hu
new_bm:     db 0
bn_hd:      db 0
; ribbons, 8 pixels (tools/pics.py RIBS)
rib_vc:     db R_VC_0,R_VC_1,R_VC_2,R_VC_3
rib_dso:    db R_DSO_0,R_DSO_1,R_DSO_2,R_DSO_3
rib_dsc:    db R_DSC_0,R_DSC_1,R_DSC_2,R_DSC_3
rib_star:   db R_STAR_0,R_STAR_1,R_STAR_2,R_STAR_3
rib_afr:    db R_AFR_0,R_AFR_1,R_AFR_2,R_AFR_3
rb_obe:     db R_OBE_0,R_OBE_1,R_OBE_2,R_OBE_3
rb_grk:     db R_GRK_0,R_GRK_1,R_GRK_2,R_GRK_3
rb_pol:     db R_POL_0,R_POL_1,R_POL_2,R_POL_3
rb_crx:     db R_CRX_0,R_CRX_1,R_CRX_2,R_CRX_3
rb_lom:     db R_LOM_0,R_LOM_1,R_LOM_2,R_LOM_3

; ---------------------------------------------------------------------
; Special operations (BUILD 303, Balázs 2026-12-25 "A zubbonyon is kapjunk
; érte különleges medált"): a medal for the first operation of a kind, a
; white bar on its ribbon for the second, a gold badge for all six.  Done =
; bit 12 of the tons of patrol log entries 29..34 (0..21 hold the torpedo
; totals, 22..28 the coast targets).
; after a won operation: the career as it is on the disk now (an old game
; save must not turn it back) -> NZ: it is not this career
ca_spec:
        ld hl,(car_id)
        push hl
        ld a,(mis_rec+MR_GOAL)  ; (mis_rec is in the career file too)
        ld (so_op),a
        ld hl,mis_no
        ld de,car_name
        ld bc,CAR_LEN
        call file_read
        jr nz,.no
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        call file_read
        jr nz,.no
        pop de
        ld hl,(car_id)
        or a
        sbc hl,de
        ret nz
        xor a
        ld (new_rank),a
        ld (new_medals),a
        ld (new_bm),a
        ld (new_sm),a
        ld a,GM_CAREER          ; auto_save (setm.asm) writes the career
        ld (game_mode),a
        ld a,(so_op)
        ld e,a
        ld d,0
        ld hl,so_knd
        add hl,de
        ld c,(hl)               ; 1 photographs, 2 mines, 3 harbours
        ld hl,car_log+29*4+1
        add hl,de
        add hl,de
        add hl,de
        add hl,de
        bit 4,(hl)
        set 4,(hl)
        jr nz,.old              ; done before: nothing new
        ld a,c
        ld (new_sm),a
.old:   call ca_uniform
        xor a
        ret
.no:    pop hl
        or 1
        ret
so_knd: db 1,2,1,3,2,3
; count them: so_cnt by kind, so_all
so_get: ld hl,0
        ld (so_cnt),hl
        ld (so_cnt+2),hl        ; (so_all)
        ld ix,car_log+29*4+1
        ld hl,so_knd
        ld b,SP_N
.l:     bit 4,(ix+0)
        jr z,.n
        ld a,(hl)
        push hl
        add a,low so_cnt-1
        ld l,a
        ld a,high (so_cnt-1)
        adc a,0
        ld h,a
        inc (hl)
        ld hl,so_all
        inc (hl)
        pop hl
.n:     ld de,4
        add ix,de
        inc hl
        djnz .l
        ret
SO_X    equ 19                  ; the other breast: ribbons, medals, the badge
SO_Y    equ 72                  ; (colour bands of the bonus rows)
SO_BY   equ 56
draw_smed:
        call so_get
        ld a,SO_X
        ld (dm_x),a
        ld hl,WIN+PIC_BYTES+PIC_BANDS*8+9*SPR_LEN
        ld ix,so_rib
        ld de,so_cnt
        ld b,3
.l:     push bc
        push de
        ld a,(de)
        or a
        jr z,.x
        push af
        push hl
        ld l,(ix+0)
        ld h,(ix+1)
        ld b,SO_Y
        ld c,7
        call rib4
        pop hl
        push hl
        ld b,SO_Y+8
        call spr11
        pop hl
        pop af
        dec a
        jr z,.x
        push hl                 ; the bar
        ld a,SO_Y+3
        ld (mk_row),a
        ld a,1
        ld c,PX_L
        call setmk
        ld a,2
        ld c,PX_R
        call setmk
        ld a,RIB_Y+3
        ld (mk_row),a
        pop hl
.x:     ld a,(dm_x)             ; each has its own place
        add a,4
        ld (dm_x),a
        ld de,SPR_LEN
        add hl,de
        inc ix
        inc ix
        pop de
        inc de
        pop bc
        djnz .l
        ld a,(so_all)
        cp SP_N
        ret nz
        ld a,SO_X
        ld (dm_x),a
        ld b,3                  ; the badge: three sprites
.b:     push bc
        push hl
        ld b,SO_BY
        call spr11
        pop hl
        ld de,SPR_LEN
        add hl,de
        ld a,(dm_x)
        add a,4
        ld (dm_x),a
        pop bc
        djnz .b
        ret
so_rib:     dw rs_nlb, rs_geo, rs_ldh
rs_nlb:     db R_NLB_0,R_NLB_1,R_NLB_2,R_NLB_3
rs_geo:     db R_GEO_0,R_GEO_1,R_GEO_2,R_GEO_3
rs_ldh:     db R_LDH_0,R_LDH_1,R_LDH_2,R_LDH_3
so_cnt:     db 0,0,0
so_all:     db 0
new_sm:     db 0
so_op:      db 0
o_sof:      db " / 6",0
