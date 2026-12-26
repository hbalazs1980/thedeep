;  keys list (keys menu and in-game K page), part of the keyc overlay
; in-game K page with redefined keys: no highlight
keys_list_g:
        ld a,0xFF
        ld (km_sel),a
                                ; falls into keys_list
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
        ld c,b
        ld b,a
        ld (km_col),bc          ; km_col, km_row
        ; clear the cell
        ld de,km_blank+19       ; 20 columns: the last letter of SPACE too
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
        ld bc,(km_col)
        inc c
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
        ld bc,(km_col)
        ld a,c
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


km_sel:     db 0
km_col:     db 0            ; km_col, km_row: read as one word
km_row:     db 0
km_colr:    db 0
km_blank:   ds 39,' '
            db 0
        INCLUDE "gen/keysa.inc"
