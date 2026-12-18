;  briefing officer page: DAT overlay over tx_block (boc), called through
;  the stub brief_officer in src/logst.asm (uses no code3 texts)
; ---------------------------------------------------------------------
; briefing page 1: the flotilla officer reads out the orders (typewriter text,
; talking mouth), stirring march playing.  txt_buf holds the mission text.
bo_entry:
        xor a
        call scr_open
        ld a,D_OFFICER
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        MAPSEG SEG_PN
        ld hl,WIN+OFF_BYTES
        ld de,pal16
        ld bc,OFF_BANDS*8
        ldir
        ld de,spr_buf           ; hl continues: mouth sprites closed/open
        ld bc,2*MOUTH_W*MOUTH_H
        ldir
        ld hl,WIN+OFF_BYTES
        ld de,WIN+OFF_BYTES+1
        ld bc,0x3FFF-OFF_BYTES
        ld (hl),0
        ldir
        ld hl,pal16
        ld (scr_p16),hl
        ld a,OFF_BANDS
        ld (scr_n16),a
        call scr_lpt
        MAPSEG SEG_PN
        ld de,txt_buf
        ld b,OFF_BANDS
        ld a,3
        call scr_ctext          ; title (right under the picture)
        inc de
        ld b,OFF_BANDS+1
        ld a,2
        call scr_ctext          ; date / place
        inc de
        xor a
        ld (bo_skip),a
        ld a,1
        ld (txt_fg),a
        ld b,OFF_BANDS+3        ; 8 lines at most (missions.py): rows 15..22
.line:  ld a,(de)
        cp 0xFF
        jr z,.done
        push bc
        push de
        ld c,1
        call at_panel
        pop de
.ch:    ld a,(de)
        inc de
        or a
        jr z,.eol
        push de
        push af
        call pchar
        pop af
        call bo_talk
        pop de
        jr .ch
.eol:   pop bc
        inc b
        jr .line
.done:  xor a
        call bo_mouth
        ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        jp scr_wait
; one typed character: A = the character; animate the mouth, SPACE skips
bo_talk:
        ld c,a
        ld a,(bo_skip)
        or a
        ret nz
        ld a,c
        sub ' '                 ; a space: A = 0 (mouth closed)
        jr z,.m
        ld a,(frame_cnt)
        rra
        rra
        and 1
.m:     call bo_mouth
        call wait_frame
        call wait_frame
        call kbd_edges
        KEYHIT K_SPACE
        jr nz,.sk
        KEYHIT K_ENTER
        ret z
.sk:    ld a,1
        ld (bo_skip),a
        ret
; A = 0 closed, 1 open
bo_mouth:
        MAPSEG SEG_PN
        ld hl,spr_buf
        or a
        jr z,.c
        ld hl,spr_buf+MOUTH_W*MOUTH_H
.c:     ld de,WIN+MOUTH_ADR
        ld b,MOUTH_H
.r:     push bc
        ld bc,MOUTH_W
        ldir
        ex de,hl
        ld bc,80-MOUTH_W
        add hl,bc
        ex de,hl
        pop bc
        djnz .r
        ret
bo_skip:    db 0

