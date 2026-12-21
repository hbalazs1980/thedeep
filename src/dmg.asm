; =====================================================================
;  D = damage report page: DAT overlay over tx_block (dmgc), via the stub
;  dmg_show in logst.asm.  The caller closes the full chart first.
; =====================================================================
; ---------------------------------------------------------------------
; D = damage report: side view with each section coloured by its state,
; list with condition %, effects and the dockyard repair time.  Frozen game.
dm_show:
        ld a,1                  ; repair lesson: the report was looked at
        ld (tut_flag),a
        xor a
        call scr_open
        ld hl,scr_pal+2*4       ; bands 2..8: navy, green, yellow, red
        ld b,7
.p:     ld (hl),SCR_C0
        inc hl
        ld (hl),DMG_C1
        inc hl
        ld (hl),DMG_C2
        inc hl
        ld (hl),DMG_C3
        inc hl
        djnz .p
        call scr_lpt
        MAPSEG SEG_PN
        push ix
        ld de,d_title
        ld b,0
        ld a,2
        call scr_ctext
        ld de,d_gun             ; deck gun rounds left (Balázs 2026-12-16)
        ld b,2
        ld c,1
        ld a,1
        call scr_text
        ld a,(gun_ammo)
        ld l,a
        ld h,0
        call dpnum
        ld de,d_mg              ; and the Lewis rounds (2026-12-17)
        call pstr
        ld hl,(mg_rnd)
        call dpnum
        ; the boat, section by section
        ld hl,dmg_shape
.sec:   ld a,(hl)
        inc hl
        cp 0xFF
        jr z,.dig
        call sec_col
        ld (dm_col),a
.sp:    ld a,(hl)
        inc hl
        cp 0xFF
        jr z,.sec
        ld b,a
        ld e,(hl)
        inc hl
        ld d,0
        sla e
        rl d
        ld c,(hl)
        inc hl
        push hl
        ld l,c
        ld h,0
        add hl,hl
        ld a,(dm_col)
        call hline
        pop hl
        jr .sp
        ; numbers on the sections (hull: coloured digit under the keel)
.dig:   ld hl,dmg_digits
        ld b,6
.dg:    push bc
        ld a,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        push hl
        push af
        call sec_col
        ld e,a
        pop af
        push af
        cp 5
        ld a,e
        jr z,.hu
        ld (txt_bg),a
        xor a
        ld (txt_fg),a
        jr .dc
.hu:    ld (txt_fg),a
        xor a
        ld (txt_bg),a
.dc:    call at_panel
        pop af
        add a,'1'
        call pchar
        pop hl
        pop bc
        djnz .dg
        ; list
        ld b,0
.ls:    push bc
        ld a,b
        add a,a
        add a,10
        ld (dm_row),a
        ; name
        ld a,b
        add a,'1'
        ld (dm_nm),a
        ld de,dm_nm
        ld a,(dm_row)
        ld b,a
        ld c,1
        ld a,1
        call scr_text
        pop bc
        push bc
        ld a,b
        add a,a
        ld l,a
        ld h,0
        ld de,d_snames
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(dm_row)
        ld b,a
        ld c,3
        ld a,1
        call scr_text
        ; condition %
        pop bc
        push bc
        ld hl,sec_cond
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        ld (dm_val),a
        ld c,36
        cp 10
        jr c,.cl
        dec c
        cp 100
        jr c,.cl
        dec c
.cl:    ld a,(dm_row)
        ld b,a
        call at_panel
        pop bc
        push bc
        ld a,b
        call sec_col
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld a,(dm_val)
        ld l,a
        ld h,0
        call dpnum
        ld a,'%'
        call pchar
        ; effect line
        pop bc
        push bc
        ld a,(dm_val)
        cp 50                   ; in order: no effect line (Balazs 2026-12-21: the
        jr nc,.nx               ; RENDBEN lines crowded the list)
        ld a,b
        add a,a
        ld l,a
        ld h,0
        ld de,d_effs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld c,3
        ld a,b
        cp 1
        jr nz,.ef
        ld a,(dm_val)
        cp 25
        jr nc,.ef
        ld de,d_e1b
.ef:    ld a,(dm_row)
        inc a
        ld b,a
        ld a,c
        ld c,5
        call scr_text
.nx:    pop bc
        inc b
        ld a,b
        cp 6
        jp c,.ls
        ; repairs
        ld a,(damage)
        or a
        ld de,d_allok
        jr z,.rp
        ld a,(docked)
        or a
        jr nz,.dk
        ld a,(rp_on)            ; at sea: key 6 repair party (subd.asm)
        or a
        ld de,d_norep
        jr z,.rp
        ld de,d_repon
        jr .rp
.dk:    ld de,d_rep
        ld b,22
        ld c,1
        ld a,2
        call scr_text
        ; worst section deficit x REP_SEC/60 minutes
        ld hl,sec_cond
        ld b,6
        ld c,100
.mn:    ld a,(hl)
        cp c
        jr nc,.mx
        ld c,a
.mx:    inc hl
        djnz .mn
        ld a,100
        sub c
        ld l,a
        ld h,0
        ld de,REP_SEC/60
        call mul_hl_de
        push hl
        ld de,60
        call div16
        push hl
        call dpnum
        ld de,h_hour
        call pstr
        pop hl
        ld de,60
        call mul_hl_de
        ex de,hl
        pop hl
        or a
        sbc hl,de
        call dpnum
        ld de,h_min
        call pstr
        jr .bk
.rp:    ld b,22
        ld c,1
        ld a,2
        call scr_text
.bk:    ld de,h_back
        ld b,24
        ld a,1
        call scr_ctext
        pop ix
        call scr_wait
        jp scr_close

; A = section -> A = colour 1 green (>= 70%), 2 yellow (>= 40%), 3 red
sec_col:
        push hl
        push de
        ld e,a
        ld d,0
        ld hl,sec_cond
        add hl,de
        ld a,(hl)
        pop de
        pop hl
        cp 40
        jr c,.r
        cp 70
        jr c,.y
        ld a,1
        ret
.y:     ld a,2
        ret
.r:     ld a,3
        ret

d_snames:   dw d_s0, d_s1, d_s2, d_s3, d_s4, d_s5
d_effs:     dw d_e0, d_e1, d_e2, d_e3, d_e4, d_e5
dm_col:     db 0
dm_row:     db 0
dm_val:     db 0
dm_nm:      db '1',0
        INCLUDE "gen/dmgsub.inc"

; HL -> decimal without leading spaces (code3 copy of help.asm pnum_a)
dpnum:  call utoa
        ld de,num_buf
        ld b,4
.s:     ld a,(de)
        cp ' '
        jr nz,.p
        inc de
        djnz .s
.p:     jp pstr


