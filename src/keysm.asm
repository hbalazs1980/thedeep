; =====================================================================
;  redefine keys menu: DAT overlay over tx_block (keyc), called through
;  the stub keys_menu in src/logst.asm (uses no code3 texts)
; =====================================================================
km_entry:

        xor a
        ld (km_sel),a
.page:  xor a
        call scr_open
        MAPSEG SEG_PN
        call keys_list
        ld de,s_kt4_hu
        call ov_lang
        ld b,20
        ld a,1
        call scr_ctext
        ld de,s_kt1_hu
        call ov_lang
        ld b,22
        ld a,2
        call scr_ctext
        ld de,s_kt2_hu
        call ov_lang
        ld b,23
        ld a,2
        call scr_ctext
.lp:    call wait_frame
        call kbd_edges
        ld a,(km_sel)
        ld c,a
        KEYHIT K_UP
        jr z,.nu
        ld a,c
        or a
        jr nz,.up
        ld a,N_ACT              ; top: wrap to the last one
.up:    dec a
        jr .mv
.nu:    KEYHIT K_DOWN
        jr z,.nd
        ld a,c
        inc a
        cp N_ACT
        jr c,.mv
        xor a                   ; bottom: wrap to the first one
        jr .mv
.nd:    KEYHIT K_LEFT
        jr z,.nl
        ld a,c
        sub KL_ROWS
        jr c,.lp
        jr .mv
.nl:    KEYHIT K_RIGHT
        jr z,.nr
        ld a,c
        add a,KL_ROWS
        cp N_ACT
        jr nc,.lp
        jr .mv
.nr:    KEYHIT K_F1
        jr z,.nf
        call key_reset
        call xc_beep
        call keys_list
        jr .lp
.nf:    KEYHIT K_ESC
        jr nz,.out
        KEYHIT K_ENTER
        jr nz,.def
        KEYHIT K_SPACE
        jr z,.lp
.def:   call xc_beep
        call keys_define
        call keys_list
        jr .lp
.mv:    ld (km_sel),a
        call keys_list
        jp .lp
.out:   call xc_beep
        jp key_save

; ask for the new key of km_sel; ESC keeps the old one
keys_define:
        ld de,km_blank
        ld b,20
        ld a,1
        call scr_ctext
        ld de,s_kt3_hu
        call ov_lang
        ld b,20
        ld a,3
        call scr_ctext
.rel:   call wait_frame         ; let go of ENTER first
        call any_key
        jr nz,.rel
.wt:    call wait_frame
        call kbd_edges
        KEYHIT K_ESC
        jr nz,.done
        ld hl,kbd
        ld c,0                  ; code
.row:   ld a,(hl)
        ld b,8
.bit:   rrca
        jr nc,.got              ; 0 = down
.nb:    inc c
        djnz .bit
        inc hl
        ld a,c
        cp 80
        jr c,.row
        jr .wt
.got:   push af
        push bc
        push hl
        ld a,c
        call key_name
        ld a,(de)
        pop hl
        pop bc
        or a
        jr nz,.ok
        pop af                  ; no name: cannot be bound
        jr .nb
.ok:    pop af
        ; c = the new key.  If another action has it, that one gets ours.
        ld a,(km_sel)
        ld e,a
        ld d,0
        ld hl,key_bind
        add hl,de
        ld b,(hl)               ; old key of the selected action
        ld (hl),c
        ld hl,key_bind
        ld e,0
.sw:    ld a,e
        ld a,(km_sel)
        cp e
        jr z,.sn
        ld a,(hl)
        cp c
        jr nz,.sn
        ld (hl),b
.sn:    inc hl
        inc e
        ld a,e
        cp N_ACT
        jr c,.sw
        call xc_beep
.rl2:   call wait_frame
        call any_key
        jr nz,.rl2
        call kbd_edges
.done:  ld de,km_blank
        ld b,20
        ld a,1
        call scr_ctext
        ld de,s_kt4_hu
        call ov_lang
        ld b,20
        ld a,1
        jp scr_ctext

        INCLUDE "helpk.asm"
        INCLUDE "keysl.asm"
