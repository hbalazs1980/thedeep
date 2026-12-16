; =====================================================================
;  redefine keys (main menu, code3).  key_bind / key_def / kbd_remap
;  live in page 0/1 (the remap runs in the interrupt).  The list is also
;  shown by the in-game K page when keys are redefined (help_keys in dmg.asm).
; =====================================================================
KL_ROWS equ 17                  ; actions in the left column
; keys_menu / keys_define: DAT overlay keyc (src/keysm.asm), stub in logst.asm

; A = key code -> DE = its name (empty: not bindable)
key_name:
        ld e,a
        ld d,0
        ld hl,key_noff
        add hl,de
        ld e,(hl)
        ld hl,key_nstr
        add hl,de
        ex de,hl
        ret

; A = tutorial text (step*2, +1 for the hint) -> tut_buf in the current
; language, '@'+letter (game key, action 'A'+n) replaced by the player's key
tut_fmt:
        add a,a
        ld e,a
        ld d,0
        ld hl,tut_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,tut_buf
.lp:    ld a,(de)
        inc de
        cp '@'
        jr z,.key
        ld (hl),a
        inc hl
        or a
        jr nz,.lp
        ret
.key:   ld a,(de)
        inc de
        sub 'A'
        push de
        push hl
        ld e,a
        ld d,0
        ld hl,key_bind
        add hl,de
        ld a,(hl)
        call key_name           ; DE = name (up to 6 characters)
        pop hl
        ld b,6
.c:     ld a,(de)
        or a
        jr z,.e
        ld (hl),a
        inc hl
        inc de
        djnz .c
.e:     pop de
        jr .lp

; the title and the two columns of actions with their keys (row 3..17)
keys_list:
        ld de,k_title
        ld b,1
        ld a,2
        call scr_ctext
        ld hl,ka_hu
        ld a,(lang)
        or a
        jr z,.l0
        ld hl,ka_en
.l0:    ld c,0                  ; action
.it:    push bc
        push hl
        ; row / column
        ld a,c
        ld b,0
        cp KL_ROWS
        jr c,.c0
        sub KL_ROWS
        ld b,20
.c0:    add a,3
        ld (km_row),a
        ld a,b
        ld (km_col),a
        ; clear the cell
        ld de,km_blank+20
        ld a,(km_row)
        ld b,a
        ld a,(km_col)
        ld c,a
        ld a,1
        call scr_text
        pop hl
        pop bc
        push bc
        push hl
        ld a,(km_sel)
        cp c
        ld a,1
        jr nz,.n1
        ld a,3
.n1:    ld (km_colr),a
        ex de,hl                ; DE = action name
        ld a,(km_row)
        ld b,a
        ld a,(km_col)
        inc a
        ld c,a
        ld a,(km_colr)
        call scr_text
        pop hl
        pop bc
        push bc
        ; key name
        ld e,c
        ld d,0
        push hl
        ld hl,key_bind
        add hl,de
        ld a,(hl)
        call key_name
        ld a,(km_row)
        ld b,a
        ld a,(km_col)
        add a,15
        ld c,a
        ld a,(km_colr)
        cp 3
        jr z,.k3
        ld a,2
.k3:    call scr_text
        pop hl
        ; next name
.sk:    ld a,(hl)
        inc hl
        or a
        jr nz,.sk
        pop bc
        inc c
        ld a,c
        cp N_ACT
        jr c,.it
        ret

; in-game K page with redefined keys: no highlight
keys_list_g:
        ld a,0xFF
        ld (km_sel),a
        jp keys_list

km_sel:     db 0
km_row:     db 0
km_col:     db 0
km_colr:    db 0
km_blank:   ds 39,' '
            db 0
        INCLUDE "gen/keys.inc"
        INCLUDE "gen/tut.inc"

; texts of the current language (game.asm tx_load), see tools/gen.py
tx_block:   ds TX_LEN
