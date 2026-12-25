; =====================================================================
;  Torpedo analysis (BUILD 297, Balázs 2026-12-25: "Mehet mind a 3"): the
;  page after the replay, in its overlay (repc).  The last TH_MAX torpedoes of
;  the mission, two lines each, from th_rec (subc.asm th_near3, subd.asm
;  th_fire3): target, how far it ran to her, the angle between the two courses
;  (90 = square from the side), what became of it; below the career's hit rate.
; =====================================================================
tq_page:
        ld a,(th_n)
        or a
        ret z
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,tq_t_hu
        call ov_lang
        ld b,0
        ld a,2
        call scr_ctext
        ld de,tq_f_hu           ; fired, hits of this mission
        ld b,2
        ld c,1
        call tq_lab
        ld a,(th_n)
        ld l,a
        ld a,(th_h)
        ld e,a
        call tq_cnt
        ld de,tq_c_hu           ; column heads
        ld b,4
        ld c,1
        call tq_lab
        ld a,(th_n)             ; the oldest one kept
        sub TH_MAX
        jr nc,.o
        xor a
.o:     ld (tq_i),a
        ld a,(th_n)             ; up to five: an empty row between them
        cp 6
        ld bc,2*256+5
        jr nc,.s
        ld bc,3*256+6
.s:     ld a,c
        ld (tq_y),a
        ld a,b
        ld (tq_st),a
.l:     call tq_shot
        ld hl,tq_y
        ld a,(tq_st)
        add a,(hl)
        ld (hl),a
        ld hl,tq_i
        inc (hl)
        ld a,(th_n)
        cp (hl)
        jr nz,.l
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.k
        ld de,tq_k_hu
        ld b,23
        ld c,1
        call tq_lab
        call ts_get
        ld hl,(ts_f)
        ld de,(ts_h)
        call tq_cn2
.k:     call tq_dir
        ld de,s_space
        ld b,24
        ld a,2
        call scr_ctext
        jp scr_wait

; the last shot with our own torpedo director (mex.asm, extp.asm td_rec3):
; the estimate and the truth
tq_dir: ld a,(td_r)
        or a
        ret z
        ld de,tq_e_hu
        ld b,21
        ld c,1
        call tq_lab
        ld a,(td_r+1)           ; 10 degrees; 19..35: 170..10 to the left
        cp 19
        ld c,0
        jr c,.r
        neg
        add a,36
        inc c
.r:     ld l,a
        ld h,0
        ld de,10
        push bc
        call mul_hl_de
        pop bc
        ld ix,td_r+2
        call .row
        ld de,tq_v_hu
        ld b,22
        ld c,1
        call tq_lab
        ld a,(td_r+4)           ; byte angle, + = to the right
        ld c,0
        or a
        jp p,.p
        neg
        inc c
.p:     ld l,a
        ld h,0
        ld de,45
        push bc
        call mul_hl_de
        ld de,16
        add hl,de
        ld de,32
        call div16
        pop bc
        ld ix,td_r+5
.row:   push ix                 ; HL = degrees, C = 1: left; IX: range, speed
        push bc
        ld a,2
        ld (txt_fg),a
        ld b,3
        call pnum
        pop bc
        ld de,tq_dr_hu
        dec c
        jr nz,.s
        ld de,tq_dl_hu
.s:     call tq_str
        pop ix
        push ix
        ld l,(ix+0)
        ld h,0
        ld de,100
        call mul_hl_de
        ld b,5
        call pnum
        ld de,tq_m
        call pstr
        pop ix
        ld l,(ix+1)
        ld h,0
        ld b,4
        call pnum
        ld de,tq_kn_hu
        jp tq_str

; label DE (pair) at B, C in colour 1
tq_lab: call ov_lang
        ld a,1
        jp scr_text
; " n   HITS: m (p%)": L = torpedoes, E = hits
tq_cnt: ld h,0
        ld d,h
tq_cn2: push de
        push hl
        call tq_num
        ld de,tq_h_hu
        call tq_str
        pop de
        pop hl
        push de
        push hl
        call tq_num
        ld de,tq_br
        call pstr
        pop hl
        pop de
        call ts_pc
        call tq_num
        ld de,tq_pc
        jp pstr
; HL in colour 3, without leading blanks; then colour 1
tq_num: ld a,3
        ld (txt_fg),a
        call tq_n
        ld a,1
        ld (txt_fg),a
        ret
tq_n:   ld a,h
        or a
        ld b,4                  ; 256..: 3 or 4 digits
        jr nz,.w
        ld a,l
        ld b,1
        cp 10
        jr c,.p
        inc b
        cp 100
        jr c,.p
.w3:    ld b,3
.p:     jp pnum
.w:     ld de,1000
        push hl
        or a
        sbc hl,de
        pop hl
        jr nc,.p
        jr .w3
tq_str: call ov_lang
        jp pstr

; torpedo tq_i in rows tq_y, tq_y + 1
tq_shot:
        ld a,(tq_i)
        and TH_MAX-1
        ld e,a
        add a,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        ld ix,th_rec
        add ix,de
        push ix
        ld a,(tq_y)
        ld b,a
        ld c,0
        call at_panel
        ld a,2
        ld (txt_fg),a
        ld a,(tq_i)
        ld l,a
        ld h,0
        inc hl
        ld b,3
        call pnum
        ld a,'.'
        call pchar
        pop ix
        ld a,(ix+1)
        and 15
        jr z,.nt                ; no ship came near
        push ix
        ld hl,tq_tn-2
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        push de
        ld a,(tq_y)
        ld b,a
        ld c,5
        call at_panel
        pop de
        call tq_str
        ld a,(tq_y)
        ld b,a
        ld c,22
        call at_panel
        pop ix
        push ix
        ld l,(ix+2)
        ld h,0
        ld de,20
        call mul_hl_de
        ld b,5
        call pnum
        ld de,tq_m
        call pstr
        pop ix
        push ix
        call tq_ang
        ld l,a                  ; degrees = byte angle * 45 / 32
        ld h,0
        ld de,45
        call mul_hl_de
        ld de,32
        call div16
        ld b,5
        call pnum
        ld a,CH_DEG
        call pchar
        pop ix
.nt:    ld a,(tq_y)
        inc a
        ld b,a
        ld c,5
        call at_panel
        ld a,(ix+1)
        rrca
        rrca
        rrca
        rrca
        and 15
        cp TO_MISS
        jr z,.miss
        ld e,a
        ld d,0
        cp TO_HIT
        ld a,3
        jr z,.c
        ld a,e
        cp TO_SUNK
        ld a,3
        jr z,.c
        ld a,1
.c:     ld (txt_fg),a
        ld hl,tq_on
        add hl,de
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp tq_str
.miss:  ld a,1
        ld (txt_fg),a
        ld a,(ix+0)
        inc a
        ld de,tq_o4_hu
        jp z,tq_str
        push ix
        ld de,tq_o3_hu
        call tq_str
        pop ix
        call tq_side
        push de
        call tq_dist
        call tq_n
        pop de
        jp tq_str
; the angle between the two courses, 0..64
tq_ang: ld a,(ix+3)
        and 127
        cp 65
        ret c
        neg
        add a,128
        ret
; DE = text of the side it went by: beside her when the courses are within 30
; degrees, else ahead or astern
tq_side:
        call tq_ang
        cp 21
        ld de,tq_s2_hu
        ret c
        ld a,(ix+4)
        add a,64
        rla
        ld de,tq_s0_hu
        ret nc
        ld de,tq_s1_hu
        ret
; HL = metres between it and her hull, to 10 m, at least 10
tq_dist:
        ld l,(ix+0)
        ld h,0
        add hl,hl
        call tq_ang             ; beside her: no half length
        cp 21
        ld e,0
        jr c,.h
        ld a,(ix+1)
        and 15
        ld e,70
        cp T_DESTROYER
        jr c,.h
        cp T_HOSP
        jr z,.h
        ld e,45
        cp T_DESTROYER
        jr z,.h
        ld e,35
.h:     ld d,0
        or a
        sbc hl,de
        jr nc,.p
        ld hl,0
.p:     ld de,5
        add hl,de
        ld de,10
        call div16
        ld a,h
        or l
        jr nz,.q
        inc l
.q:     ld de,10
        jp mul_hl_de

tq_tn:  dw tq_n1_hu, tq_n2_hu, tq_n3_hu, tq_n4_hu, 0, 0, 0, tq_n8_hu, tq_n9_hu
tq_on:  dw tq_o0_hu, tq_o1_hu, tq_o2_hu, 0, 0, tq_o5_hu, tq_o6_hu, tq_o7_hu, tq_o8_hu
tq_m:   db " M",0
tq_br:  db " (",0
tq_pc:  db "%)",0
tq_i:   db 0
tq_y:   db 0
tq_st:  db 0
        INCLUDE "thstat.asm"
