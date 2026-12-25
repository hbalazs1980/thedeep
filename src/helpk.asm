; K page (moved here from help.asm to free code2)
hk_entry:                       ; K page: keyc overlay, stub help_keys (logst.asm)
        call key_custom
        jr z,.std
        call keys_list_g        ; redefined: the real bindings
        ld de,k_14_hu           ; and the fixed keys 4/5/6
        call ov_lang
        ld bc,21*256
        ld a,1
        call scr_text
        ld b,22
        jr .d
.std:   ld de,k_title
        ld b,1
        ld a,2
        call scr_ctext
        ld hl,k_tab
        ld b,3
.l:     ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,d
        or e
        jr z,.d
        push hl
        push bc
        call ov_lang
        ld c,0
        ld a,1
        call scr_text
        pop bc
        pop hl
        inc b
        jr .l
.d:     ld de,s_kt5_hu          ; torpedo director (mex.asm), fixed keys as well
        call ov_lang
        ld c,0
        ld a,1
        call scr_text
        ld de,h_back
        ld b,23
        ld a,1
        jp scr_ctext
k_tab:  dw k_0_hu, k_1_hu, k_2_hu, k_3_hu, k_4_hu, k_5_hu, k_6_hu, k_7_hu, k_8_hu, k_9_hu, k_10_hu, k_11_hu, k_12_hu, k_13_hu, k_14_hu, 0

