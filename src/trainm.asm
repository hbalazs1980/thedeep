; =====================================================================
;  KIKÉPZÉS menu, lesson goal and lesson-end page: DAT overlay txm_hu /
;  txm_en over tx_block (code + that language's texts at TXM_BASE), loaded
;  by the stubs in train.asm.  Never call tx_load from here (it overwrites
;  this code).
; =====================================================================
; two pages of five lessons + NEXT / PREVIOUS PAGE + BACK (Balazs: the ten
; lessons were too crowded, and every menu ends with BACK).
; A = lesson to highlight -> A = lesson 0..9, or 0xFF back
tm_menu:
.again: cp 10
        jr c,.a0
        xor a
.a0:    ld hl,tm_p1
        cp 5
        jr c,.a1
        sub 5
        ld hl,tm_p2
.a1:    ld (tm_pg),hl
        ld de,s_mtut
        call menu_run
        cp 6
        jr c,.sel
        ld a,0xFF               ; BACK or ESC
        ret
.sel:   ld hl,(tm_pg)
        ld de,tm_p2
        or a
        sbc hl,de
        jr nz,.p1
        add a,5                 ; page 2: lessons 6..10 (A 5..9)
        cp 10
        jr nc,.again            ; page 2 PREVIOUS PAGE (10): page 1
        ret
.p1:    cp 5
        jr z,.again             ; page 1 NEXT PAGE: page 2
        ret
tm_pg:      dw tm_p1
tm_p1:      db 7 : dw y_les0, y_les1, y_les2, y_les3, y_les4, y_mnext, s_mback
tm_p2:      db 7 : dw y_les5, y_les6, y_les7, y_les8, y_les9, y_mprev, s_mback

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
        ld a,(tut_les)
        ld hl,tm_p1+1
        cp 5
        jr c,.t1
        sub 5
        ld hl,tm_p2+1
.t1:    add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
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
