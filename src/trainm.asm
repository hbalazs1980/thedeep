; =====================================================================
;  KIKÉPZÉS menu, lesson goal and lesson-end page: DAT overlay txm_hu /
;  txm_en over tx_block (code + that language's texts at TXM_BASE), loaded
;  by the stubs in train.asm.  Never call tx_load from here (it overwrites
;  this code).
; =====================================================================
; four pages: 1..5, 6..10, 11..15, 16..18, each with NEXT / PREVIOUS PAGE and BACK
; (Balazs: the ten lessons were too crowded, and every menu ends with BACK).
; A = lesson to highlight -> A = lesson 0..TL_N-1, or 0xFF back
TL_N    equ 18
tm_menu:
.again: cp TL_N
        jr c,.a0
        xor a
.a0:    ld b,0
.pg:    cp 5
        jr c,.a1
        sub 5
        inc b
        jr .pg
; page B, line A
.a1:    ld c,a
        ld a,b
        ld (tm_pg),a
        call tm_def
        ld a,c
        ld de,s_mtut
        call menu_run
        ld b,a
        ld a,(tm_pg)            ; the line of NEXT PAGE, PREVIOUS PAGE, BACK
        ld hl,tm_n5
        cp 3
        jr nz,.l5
        ld hl,tm_n3
.l5:    ld c,a
        ld a,b
        cp (hl)                 ; a lesson
        jr c,.les
        sub (hl)
        ld b,a                  ; 0 = first of the page lines
        ld a,c
        or a
        jr z,.p1                ; page 1: NEXT, BACK
        cp 3
        jr z,.p4                ; page 4: PREVIOUS, BACK
        ld a,b
        or a
        jr z,.nx
        dec a
        jr z,.pv
.back:  ld a,0xFF
        ret
.p1:    ld a,b
        or a
        jr nz,.back
.nx:    ld b,c
        inc b
        xor a
        jr .a1
.p4:    ld a,b
        or a
        jr nz,.back
.pv:    ld b,c
        dec b
        xor a
        jr .a1
.les:   ld b,a                  ; its number, and the overlay of its steps
        ld a,c                  ; (lescom.asm; 0: tut.asm)
        add a,a
        add a,a
        add a,c
        add a,b
        push af
        ld hl,tm_ov
        cp 10
        ld b,0
        jr c,.ov
        sub 10
        ld e,a
        ld d,0
        add hl,de
        ld b,(hl)
.ov:    ld a,b
        ld (tut_ov),a
        pop af
        ret
tm_ov:  db D_TLESC-D_TUTC, D_TLDIR-D_TUTC, D_TLREC-D_TUTC, D_TLCST-D_TUTC, D_TLMAP-D_TUTC
        db D_TLBOW-D_TUTC, D_TLOIL-D_TUTC, D_TLTFT-D_TUTC
tm_n5:  db 5
tm_n3:  db 3
; A = page -> HL = its menu
tm_def: add a,a
        ld e,a
        ld d,0
        ld hl,tm_ps
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ret
; the title of the lesson tut_les -> DE
tm_tit: ld a,(tut_les)
        ld b,0
.p:     cp 5
        jr c,.f
        sub 5
        inc b
        jr .p
.f:     push af
        ld a,b
        call tm_def
        inc hl
        pop af
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
tm_pg:      db 0
tm_ps:      dw tm_p1, tm_p2, tm_p3, tm_p4
tm_p1:      db 7 : dw y_les0, y_les1, y_les2, y_les3, y_les4, y_mnext, s_mback
tm_p2:      db 8 : dw y_les5, y_les6, y_les7, y_les8, y_les9, y_mnext, y_mprev, s_mback
tm_p3:      db 8 : dw y_les10, y_les11, y_les12, y_les13, y_les14, y_mnext, y_mprev, s_mback
tm_p4:      db 5 : dw y_les15, y_les16, y_les17, y_mprev, s_mback

tm_goal:
        ld a,(tut_les)
        add a,a
        ld e,a
        ld d,0
        ld hl,lg_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,9
        ld c,2
        ld a,1
        jp scr_text
lg_tab:     dw y_lg0, y_lg1, y_lg2, y_lg3, y_lg4, y_lg5, y_lg6, y_lg7, y_lg8, y_lg9
            dw y_lg10, y_lg11, y_lg12, y_lg13, y_lg14, y_lg15, y_lg16, y_lg17
            ASSERT ($-lg_tab)/2 == TL_N

tm_done:
        xor a
        call scr_open
        ld a,D_TRAINPIC
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call pic_setup
        call pic_clear_text
        ld de,s_tutok
        ld b,19
        ld a,2
        call scr_ctext
        call tm_tit
        ld b,20
        ld a,1
        call scr_ctext
        ld de,y_tdone
        ld b,21
        ld a,2
        call scr_ctext
        ld de,y_tback
        ld b,23
        ld a,1
        call scr_ctext
        call scr_wait
        jp scr_close
