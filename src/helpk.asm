; K page (moved here from help.asm to free code2)
hk_entry:                       ; K page: keyc overlay, stub help_keys (logst.asm)
        call key_custom
        jr z,.std
        call keys_list_g        ; redefined: the real bindings
        ld de,k_14              ; and the fixed keys 4/5/6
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
k_tab:  dw k_0, k_1, k_2, k_3, k_4, k_5, k_6, k_7, k_8, k_9, k_10, k_11, k_12, k_13, k_14, 0

