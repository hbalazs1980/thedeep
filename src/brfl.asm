;  briefing orders lines: DAT overlay over tx_block (brfc), called through
;  the stubs objective_line / ally_lines in src/logst.asm
; objective text on row 17
ob_entry:
        ld a,1
        ld (txt_fg),a
        ld b,9
        ld c,2
        call at_panel
        ld a,(mis_rec+MR_TYPE)
        ld de,o_fleet
        cp MT_FLEET
        jr z,.tn
        or a
        jr nz,.n0
        ld de,o_tons
.tn:    call pstr
        ld a,' '
        call pchar
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,1000
        call mul_hl_de
        ld b,5
        call pnum
        ld a,1
        ld (txt_fg),a
        ld de,o_brt
        jp pstr
.n0:    ld de,o_tank
        cp MT_TANK
        jr z,.cnt
        ld de,o_dest
        cp MT_DEST
        jr z,.cnt
        cp MT_SUB
        jr nz,.ns
        ld de,bo_sub
        call bo_str
        jr .cnt
.ns:    ld de,o_recon
        cp MT_RECON
        jp z,pstr
        ld de,o_land
        cp MT_LAND
        jp z,pstr
        ld de,o_resc
        cp MT_RESC
        jp z,pstr
        ld de,o_run
        jp pstr
.cnt:   call pstr
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld b,1
        jp pnum

; DE = Hungarian text, the English one follows it -> DE for the language
bo_str: ld a,(lang)
        or a
        ret z
.s:     ld a,(de)
        inc de
        or a
        jr nz,.s
        ret
        INCLUDE "gen/brfltxt.inc"

; friendly forces and radio keys on the orders page
al_entry:
        ld a,(mis_rec+MR_FLAGS) ; an Italian submarine in the area (subd.asm)
        and F_ESUB|F_ESUB2
        jr z,.ne
        ld de,bo_esb
        call bo_str
        ld b,11
        ld c,2
        ld a,2
        call scr_text
.ne:    ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS|MF_FORCEK
        ret z
        ld de,o_ally
        ld b,16
        ld c,1
        ld a,2
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS
        jr z,.nk
        rrca
        add a,'0'
        call pchar
        ld de,o_asubs
        call pstr
        ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld a,'+'
        call pchar
.nk:    ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld de,o_fk
        call pstr
.r:     ld de,o_radio
        ld b,18
        ld c,2
        ld a,1
        call scr_text
        ld de,o_radio2
        ld b,19
        ld c,2
        ld a,1
        jp scr_text

; brief_officer: DAT overlay boc (src/brief.asm), stub in logst.asm

