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
        ld b,a                  ; text A: the texts follow one another in
        inc b                   ; tx_block, each ends with a 0
        ld hl,(tut_tx)          ; tx_block; lessons 11..18: lescom.asm
        jr .n
.s:     ld a,(hl)
        inc hl
        or a
        jr nz,.s
.n:     djnz .s
        ex de,hl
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
; keys_list (and the K page) live in the keyc overlay: src/keysl.asm

        INCLUDE "gen/keys.inc"
        INCLUDE "gen/tut.inc"

; texts of the current language (game.asm tx_load), see tools/gen.py
tx_block:   ds TX_LEN
