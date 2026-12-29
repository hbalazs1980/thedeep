; =====================================================================
;  the newspaper after a mission and the supply balance of the career
;  (BUILD 299, Balázs 2026-12-25 "Mindet csináld meg"): DAT overlay nwsc
;  over tx_block, stubs news_page and nw_bal in trailm.asm, pictures
;  newsp0..4 from tools/newspic.py
; =====================================================================
NW_PX   equ 1                   ; picture: column, first line, bytes a line
NW_PY   equ 64
NW_PB   equ 40
NW_PH   equ 72
NW_BX   equ 230                 ; bar of the balance
NW_BW   equ 80

nw_entry:
        ld a,(game_mode)
        cp GM_CAREER
        jr z,.ok
        cp GM_RAND
        ret nz
.ok:    ld c,BR_RAND            ; the date: second line of the orders' text
        ld a,(game_mode)
        cp GM_CAREER
        ld a,(mis_no)
        jr z,.i
        ld a,(mis_rec+MR_TYPE)
        cp MT_MINE
        jr c,.d
        ld a,(mis_rec+MR_GOAL)
        add a,BR_SPEC
.i:     ld c,a
.d:     ld a,D_BR_00            ; both languages, the English text at BR_SZ
        add a,c                 ; (tools/missions.py _br; over txt_buf and pal16)
        ld hl,txt_buf
        call dat_p2
        ld a,(lang)
        or a
        jr z,.l
        ld hl,txt_buf+BR_SZ
        ld de,txt_buf
        ld bc,BR_SZ
        ldir
.l:
        ld a,D_MISSIONS         ; for the balance
        ld hl,mis_tab
        call dat_p2
        ld a,(mis_result)
        cp 3
        call z,music_sad
        xor a
        call scr_open
        ld hl,scr_pal           ; blank paper while the picture is loaded
        ld b,4*SCR_BANDS
.p:     ld (hl),NW_PAPER
        inc hl
        djnz .p
        call scr_lpt
        call nw_pick
        ld a,(ix+0)
        add a,D_NEWSP0
        ld b,SEG_PN             ; into the last rows of the page, then up
        ld hl,WIN+(200-NW_PH/2)*80
        call dat_load
        MAPSEG SEG_PN
        ld hl,WIN+(200-NW_PH/2)*80
        ld de,WIN+NW_PY*80+2*NW_PX
        ld a,NW_PH
.c:     ld bc,NW_PB
        ldir
        ex de,hl
        ld bc,80-NW_PB
        add hl,bc
        ex de,hl
        dec a
        jr nz,.c
        ld hl,WIN+(200-NW_PH/2)*80
        ld de,WIN+(200-NW_PH/2)*80+1
        ld bc,NW_PH*NW_PB-1
        ld (hl),a
        ldir
        ; ---- the page
        ld de,nw_name_hu
        call ov_lang
        ld b,0
        call nw_big
        ld b,18
        call nw_rule
        ld b,35
        call nw_rule
        ld de,txt_buf
.t:     ld a,(de)
        inc de
        or a
        jr nz,.t
        ld b,3
        ld a,2
        call scr_ctext
        ld l,(ix+1)
        ld h,(ix+2)
        ld e,l
        ld d,h
        call ov_lang
        ld b,5
        call nw_big
        ld e,(ix+3)
        ld d,(ix+4)
        ld b,18
        call nw_cap
        ld e,(ix+5)
        ld d,(ix+6)
        ld b,19
        call nw_cap
        ld b,162
        call nw_rule
        call nw_side
        ld a,(mis_result)       ; the balance: a won career mission
        cp 3
        jr z,.fill
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.fill
        ld a,(mis_no)
        inc a
        call nw_through
        jr nc,.bal
.fill:  ld de,nw_f1_hu
        ld b,21
        call nw_cap
        ld de,nw_f2_hu
        ld b,22
        call nw_cap
        jr .show
.bal:   call nw_bar
.show:  ld de,s_space
        ld b,24
        ld a,2
        call scr_ctext
        ld hl,scr_pal
        ld b,SCR_BANDS
.q:     ld (hl),NW_PAPER
        inc hl
        ld (hl),0
        inc hl
        ld (hl),NW_GREY
        inc hl
        ld a,b                  ; bands of the picture: a light grey, else red
        sub SCR_BANDS-(NW_PY+NW_PH)/8+1
        cp NW_PH/8
        ld a,NW_LITE
        jr c,.g
        ld a,NW_RED
.g:     ld (hl),a
        inc hl
        djnz .q
        call scr_lpt
        jp scr_wait

; DE = text pair, B = row: a line of the news
nw_cap: call ov_lang
        ld a,1
        jp scr_ctext
; DE = text, B = row: centred, twice as high
nw_big: push bc
        ld a,1
        call scr_ctext
        pop bc
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,7
        ld de,80
        call mul16x8
        ld de,WIN
        add hl,de               ; the last line of the text
        push hl
        ld de,8*80
        add hl,de
        ex de,hl                ; DE = the last line of the big one
        pop hl
        ld a,8
.l:     ld bc,80
        ldir
        call .up
        ld bc,80
        ldir
        call .up
        ld bc,-80
        add hl,bc
        dec a
        jr nz,.l
        ret
.up:    push hl                 ; both back to the start, DE a line higher
        ex de,hl
        ld bc,-160
        add hl,bc
        ex de,hl
        pop hl
        ld bc,-80
        add hl,bc
        ret
; B = line
nw_rule:
        ld c,1
        ld de,8
        ld hl,312
        ld a,c
        jp fill_box

; IX -> the news: picture, headline, two lines
nw_pick:
        ld ix,nw_t
        ld de,NW_TL
        ld a,(mis_result)
        cp 3
        ret z
        ld a,(mis_rec+MR_TYPE)  ; special operations
        sub MT_MINE
        jr c,.ns
        ld hl,nw_sk
        ld c,a
        ld b,0
        add hl,bc
        ld b,(hl)
        ld ix,nw_ts
.s:     dec b
        ret z
        add ix,de
        jr .s
.ns:    add ix,de               ; targets on the coast
        ld a,(tg_cnt)
        or a
        ret nz
        add ix,de               ; three merchants
        ld a,(kills+T_FREIGHTER)
        ld hl,kills+T_TANKER
        add a,(hl)
        ld c,a
        cp 3
        ret nc
        add ix,de
        ld a,(kills+T_ESUB)
        or a
        ret nz
        add ix,de
        ld a,(kills+T_DESTROYER)
        ld hl,kills+T_TORPBOAT
        or (hl)
        ret nz
        ld a,(mis_rec+MR_TYPE)
        ld b,4
        ld hl,nw_ty
.t:     add ix,de
        cp (hl)
        ret z
        inc hl
        djnz .t
        add ix,de               ; a merchant or two (or a schooner)
        ld a,(score_n)
        or a
        ret nz
        add ix,de               ; nothing
        ret
nw_ty:  db MT_LAND,MT_RESC,MT_RECON,MT_RUN
NW_TL   equ 7
nw_t:   db 4 : dw nw_h0_hu,nw_a0_hu,nw_b0_hu
        db 2 : dw nw_h1_hu,nw_a1_hu,nw_b1_hu
        db 0 : dw nw_h2_hu,nw_a2_hu,nw_b2_hu
        db 1 : dw nw_h3_hu,nw_a3_hu,nw_b3_hu
        db 0 : dw nw_h4_hu,nw_a4_hu,nw_b4_hu
        db 2 : dw nw_h5_hu,nw_a5_hu,nw_b5_hu
        db 3 : dw nw_h6_hu,nw_a6_hu,nw_b6_hu
        db 1 : dw nw_h7_hu,nw_a7_hu,nw_b7_hu
        db 3 : dw nw_h8_hu,nw_a8_hu,nw_b8_hu
        db 0 : dw nw_h9_hu,nw_a9_hu,nw_b9_hu
        db 1 : dw nw_h10_hu,nw_a10_hu,nw_b10_hu
nw_sk:  db 1,2,3,3,2            ; mines, photographs, divers, raid, photographs
nw_ts:  db 0 : dw nw_h11_hu,nw_a11_hu,nw_b11_hu
        db 1 : dw nw_h12_hu,nw_a12_hu,nw_b12_hu
        db 2 : dw nw_h13_hu,nw_a13_hu,nw_b13_hu

; the numbers, right of the picture
nw_side:
        ld a,(score_n)
        or a
        ld de,nw_s0_hu
        ld b,8
        jr nz,.n
        call .ln
        ld de,nw_s0b_hu
        ld b,10
        call .ln
        jr .air
.n:     ld de,nw_s1_hu
        call .ln
        ld b,10
        call .at
        ld hl,(score_n)
        ld h,0
        ld b,5
        call pnum
        ld de,nw_s2_hu
        call .ap
        ld b,11
        call .at
        ld hl,(score_t)
        call nw_tons
        ld de,nw_s3_hu
        call .ap
.air:   ld a,(air_k)
        ld de,nw_s4_hu
        ld b,13
        call .cn
        ld a,(tg_cnt)
        ld de,nw_s5_hu
        ld b,14
        call .cn
        ld a,(mis_result)
        cp 3
        ret z
        ld de,nw_s6_hu          ; the censor
        ld b,16
        call ov_lang
        ld a,2
        jr .tx
.ln:    call ov_lang
        ld a,1
.tx:    ld c,23
        jp scr_text
.at:    ld c,23
        jp at_panel
.ap:    call ov_lang
        jp pstr
.cn:    or a
        ret z
        push af
        call .ln
        pop af
        ld l,a
        ld h,0
        ld b,3
        jp pnum
nw_tons:
        ld b,3                  ; 99 900 at most in five places
        ld de,1000
        push hl
        or a
        sbc hl,de
        pop hl
        jr c,.p
        inc b
.p:     call pnum
        ld de,nw_00
        jp pstr
nw_00:  db "00",0

; A = per cent: the bar and what it means
nw_bar: ld (nw_pc),a
        ld de,nw_l_hu
        call ov_lang
        ld b,21
        ld c,1
        ld a,1
        call scr_text
        ld a,(nw_pc)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld a,'%'
        call pchar
        ld bc,167*256+9
        ld de,NW_BX-1
        ld hl,NW_BX+NW_BW+1
        ld a,1
        call fill_box
        ld bc,168*256+7
        ld de,NW_BX
        ld hl,NW_BX+NW_BW
        xor a
        call fill_box
        ld a,(nw_pc)            ; * 80 / 100
        ld de,NW_BW
        call mul16x8
        ld de,100
        call div16
        ld de,NW_BX
        add hl,de
        ld bc,168*256+7
        ld a,3
        call fill_box
        ld a,(mis_no)           ; the last mission: no more
        cp NMIS-1
        ret z
        inc a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,mis_tab+MR_NE
        add hl,de
        ld a,(hl)               ; it meets no escorts: nothing changes
        or a
        ret z
        ld a,(nw_pc)
        ld de,nw_e2_hu
        cp NW_WEAK+1
        jr c,.s
        ld de,nw_e1_hu
        cp NW_STRONG
        jr c,.s
        ld de,nw_e0_hu
.s:     ld b,22
        jp nw_cap
nw_pc:  db 0

; ---------------------------------------------------------------------
;  how much of their supplies got through in the last four of A won
;  missions: A = 20..100, carry: fewer than three.  mis_tab = the missions.
;  100 - 40 * T / P, T = our tonnage, P = what was to be expected
NW_STRONG equ 75
NW_WEAK equ 50
nw_through:
        cp 3
        ret c
        ld b,3
        jr z,.k
        inc b
.k:     sub b
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        push hl
        ld de,car_log
        add hl,de
        push hl
        pop ix
        pop hl
        add hl,hl
        add hl,hl
        ld de,mis_tab
        add hl,de
        push hl
        pop iy
        ld hl,0
        ld (.t+1),hl
        ld (.p+1),hl
.l:     push bc
        ld a,(ix+1)
        and 0x0F
        ld d,a
        ld e,(ix+0)
        ld hl,(.t+1)
        add hl,de
        ld (.t+1),hl
        ld e,(iy+MR_TYPE)
        ld d,0
        ld hl,nw_par
        add hl,de
        ld a,(hl)
        ld e,(iy+MR_GOAL)
        call mul16x8
        ld de,30
        add hl,de
        ld de,(.p+1)
        add hl,de
        ld (.p+1),hl
        ld de,4
        add ix,de
        ld de,16
        add iy,de
        pop bc
        djnz .l
.p:     ld de,0
.t:     ld hl,0
.h:     ld a,h                  ; both halved until 40 * T fits
        cp 1536/256
        jr c,.m
        srl h
        rr l
        srl d
        rr e
        jr .h
.m:     push de
        ex de,hl
        ld a,40
        call mul16x8
        pop de
        call div16
        ld a,h
        or a
        jr nz,.min
        ld a,100
        sub l
        jr c,.min
        cp 20
        ret nc
.min:   ld a,20
        or a
        ret
nw_par: db 10,80,12,0,0,5,0,0,0 ; by mission type, times the goal

; mission_start (mflow.asm): mis_rec of a career mission by the balance
nw_balance:
        ld a,(mis_rec+MR_NE)
        or a
        ret z
        ld a,(mis_no)
        call nw_through
        ret c
        ld hl,mis_rec+MR_NE
        ld de,mis_rec+MR_SKILL
        cp NW_STRONG
        jr c,.w
        ld a,(hl)
        cp 4
        jr nc,.s
        inc (hl)
.s:     ld a,(de)
        cp 4
        ret nc
        inc a
        ld (de),a
        ret
.w:     cp NW_WEAK+1
        ret nc
        ld c,1                  ; not below the warships to be sunk
        ld a,(mis_rec+MR_TYPE)
        cp MT_DEST
        jr nz,.f
        ld a,(mis_rec+MR_GOAL)
        ld c,a
.f:     ld a,(hl)
        dec a
        cp c
        jr c,.k
        ld (hl),a
.k:     ld a,(de)
        or a
        ret z
        dec a
        ld (de),a
        ret
