; =====================================================================
;  redefine keys (main menu, code3).  key_bind / key_def / kbd_remap
;  live in page 0/1 (the remap runs in the interrupt).  The list is also
;  shown by the in-game K page when keys are redefined (help_keys in dmg.asm).
; =====================================================================
KL_ROWS equ 16                  ; actions in the left column
keys_menu:
        xor a
        ld (km_sel),a
.page:  xor a
        call scr_open
        MAPSEG SEG_PN
        call keys_list
        ld de,s_kt4
        ld b,19
        ld a,1
        call scr_ctext
        ld de,s_kt1
        ld b,21
        ld a,2
        call scr_ctext
        ld de,s_kt2
        ld b,22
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
        ld b,19
        ld a,1
        call scr_ctext
        ld de,s_kt3
        ld b,19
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
        ld b,19
        ld a,1
        call scr_ctext
        ld de,s_kt4
        ld b,19
        ld a,1
        jp scr_ctext

; A = key code -> DE = its name (empty: not bindable)
key_name:
        ld l,a
        ld h,0
        add hl,hl
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; *6
        ld de,key_names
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
