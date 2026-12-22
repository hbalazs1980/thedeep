;  career finale page: DAT overlay over tx_block (finc), called through
;  the stub fin_page in src/logst.asm; returns after the key press
fi_entry:
        ; finale: Grand Harbour celebration with its own march, then back to the menu
        call music_finale
        xor a
        call scr_open
        ld a,D_FINALE
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call pic_setup
        call pic_clear_text
        ld de,s_fin1_hu
        call ov_lang
        ld b,19
        ld a,2
        call scr_ctext
        ld de,s_fin2_hu
        call ov_lang
        ld b,20
        ld a,1
        call scr_ctext
        ld de,s_utons
        ld b,21
        ld c,10
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(car_tons)
        call ptons
        ld de,s_fin3_hu
        call ov_lang
        ld b,22
        ld a,2
        call scr_ctext
        ld de,s_fin4_hu
        call ov_lang
        ld b,23
        ld a,1
        call scr_ctext
        jp scr_wait
