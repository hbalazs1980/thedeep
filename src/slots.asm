; =====================================================================
;  save slots: DAT overlay over tx_block (slotc), stub slot_pick in logst.asm: THEDEEP1.SAV .. THEDEEP5.SAV.  slot_pick shows the
;  slots with mode, mission, day and time (read from the head of each
;  file) and returns the chosen digit; game.asm (F1/F2 via yc_slot_pick)
;  and menu.asm (LOAD) put it into the file name (SAVE_SLOT) and save/load.
; =====================================================================
NSLOT    equ 5
SLOT_HDR equ clk_day+1-save_magic

; A = 0 save, 1 load (F2), 3 load (menu: careers saved there too) -> A = '1'..'5', or 0 (ESC).  The page stays open:
; the caller closes it (scr_close).
sl_entry:                       ; overlay entry: texts in the language
        push af
        ld a,(lang)
        or a
        jr z,.hu
        ld hl,sl_en
        ld de,sl_txt
        ld bc,SL_TLEN
        ldir
.hu:    pop af
        ld (sl_mode),a
        ld a,(SAVE_SLOT)        ; start on the slot used last (the manual says
        sub '1'                 ; so; the overlay reloads sl_sel = 0 each time)
        cp NSLOT
        jr c,.s0
        xor a
.s0:    ld (sl_sel),a
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,y_tsave
        ld a,(sl_mode)
        cp 5                    ; the automatic save failed
        jp z,.fail
        cp 4                    ; automatic save after a mission, all full
        jr nz,.t0
        ld de,y_tauto
.t0:    and 1
        jr z,.t
        ld de,y_tload
.t:     ld b,1
        ld a,2
        call scr_ctext
        ld de,y_foot
        ld b,23
        ld a,1
        call scr_ctext
        ld a,(sl_mode)
        and 1
        jr nz,.rd0
        ld de,y_over
        ld b,21
        ld a,3
        call scr_ctext
        ; the head of every slot file -> sl_info (mode 0xFF = empty)
.rd0:   ld b,0
.rd:    push bc
        ld a,b
        add a,'1'
        ld (SAVE_SLOT),a
        ld hl,sl_hdr
        ld de,save_name
        ld bc,SLOT_HDR
        call file_read
        pop bc
        push bc
        push af
        ld a,b
        call sl_ptr
        ld (hl),0xFF
        pop af
        jr nz,.nx
        push hl
        ld hl,sl_hdr
        ld de,save_magic
        ld b,4
.cm:    ld a,(de)
        cp (hl)
        jr nz,.bad
        inc hl
        inc de
        djnz .cm
        pop hl
        ld a,(sl_hdr+game_mode-save_magic)
        ld (hl),a
        inc hl
        ld a,(sl_hdr+mis_no-save_magic)
        ld (hl),a
        inc hl
        ld a,(sl_hdr+clk_day-save_magic)
        ld (hl),a
        inc hl
        ld a,(sl_hdr+clk_hour-save_magic)
        ld (hl),a
        inc hl
        ld a,(sl_hdr+clk_min-save_magic)
        ld (hl),a
        inc hl
        ex de,hl                ; + the captain's name (career saves)
        ld hl,sl_hdr+car_cap-save_magic
        ld bc,10
        ldir
        xor a
        ld (de),a
        jr .nx
.bad:   pop hl
.nx:    pop bc
        inc b
        ld a,b
        cp NSLOT
        jr c,.rd
        ld a,(sl_sel)           ; the reads moved the digit: back to the last
        add a,'1'               ; slot used (ESC keeps it for next time)
        ld (SAVE_SLOT),a
.draw:  ld b,0
.dl:    push bc
        ld a,b
        add a,a
        add a,b
        add a,4
        ld (sl_row),a
        ld a,(sl_sel)
        cp b
        ld a,1
        ld c,' '
        jr nz,.c
        ld a,(y_mark)
        ld c,a
        ld a,2
.c:     ld (sl_col),a
        ld a,c
        ld (sl_lbl),a
        ld a,b
        add a,'1'
        ld (sl_lbl+1),a
        ld de,sl_lbl
        ld a,(sl_row)
        ld b,a
        ld c,4
        ld a,(sl_col)
        call scr_text
        pop bc
        push bc
        ld a,b
        call sl_ptr
        ld (sl_ip),hl
        ld a,(hl)
        cp 0xFF
        jr nz,.full
        ld de,y_empty
        ld a,(sl_row)
        ld b,a
        ld c,8
        ld a,(sl_col)
        call scr_text
        jp .dn
.full:  cp GM_CAREER
        jr nz,.fm
        ld de,y_car             ; "KARRIER: name" (Balázs: two captains)
        ld a,(sl_row)
        ld b,a
        ld c,8
        ld a,(sl_col)
        call scr_text
        ld hl,(sl_ip)
        ld de,5
        add hl,de
        ex de,hl
        call pstr
        jr .f2
.fm:    add a,a
        and 7
        ld e,a
        ld d,0
        ld hl,sl_modes
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(sl_row)
        ld b,a
        ld c,8
        ld a,(sl_col)
        call scr_text
.f2:
        ld a,(sl_row)
        inc a
        ld b,a
        ld c,8
        call at_panel
        ld hl,(sl_ip)
        ld a,(hl)
        cp GM_CAREER
        jr nz,.nm
        ld de,y_mis
        call pstr
        ld hl,(sl_ip)
        inc hl
        ld a,(hl)
        cp NMIS                 ; (a finished career: 35, not 36)
        adc a,0
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,y_sp2
        call pstr
.nm:    ld hl,(sl_ip)
        inc hl
        inc hl
        ld a,(hl)
        inc a
        jr nz,.nm1
        ld de,y_inmenu          ; a career saved from the menu (day 0xFF)
        call pstr
        jr .dn
.nm1:   ld de,y_day
        call pstr
        ld hl,(sl_ip)
        inc hl
        inc hl
        ld a,(hl)
        inc a
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,y_sp2
        call pstr
        ld hl,(sl_ip)
        inc hl
        inc hl
        inc hl
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum0
        ld de,y_colon
        call pstr
        ld hl,(sl_ip)
        ld de,4
        add hl,de
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum0
.dn:    pop bc
        inc b
        ld a,b
        cp NSLOT
        jp c,.dl
        ; keys
.lp:    call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_ESC
        jr nz,.esc
        ld a,(sl_sel)
        ld c,a
        KEYHIT K_UP
        jr z,.nu
        ld a,c
        or a
        jr nz,.up
        ld a,NSLOT              ; top: wrap to the last slot
.up:    dec a
        jr .mv
.nu:    KEYHIT K_DOWN
        jr z,.nd
        ld a,c
        inc a
        cp NSLOT
        jr c,.mv
        xor a                   ; bottom: wrap to the first slot
.mv:    ld (sl_sel),a
        call xc_beep
        jp .draw
.nd:    KEYHIT K_ENTER
        jr nz,.ok
        KEYHIT K_SPACE
        jr z,.lp
.ok:    ld a,(sl_mode)
        or a
        jr z,.go
        ld a,(sl_sel)           ; nothing to load from an empty slot
        call sl_ptr
        ld a,(hl)
        cp 0xFF
        jr z,.lp
        ld a,(sl_mode)          ; F2 in a mission: not a career saved in
        cp 3                    ; the menu (no mission in it)
        jr z,.go
        inc hl
        inc hl
        ld a,(hl)
        inc a
        jr z,.lp
.go:    call xc_beep
        ld a,(sl_sel)
        add a,'1'
        ret
.esc:   xor a
        ret

; mode 5: could not write -> A = 0 ESC (go on without saving), 1 try again
.fail:  ld de,m_saveerr
        ld b,8
        ld a,2
        call scr_ctext
        ld de,y_fail1
        ld b,11
        ld a,1
        call scr_ctext
        ld de,y_fail2
        ld b,12
        ld a,1
        call scr_ctext
        ld de,y_ffoot
        ld b,23
        ld a,3
        call scr_ctext
.fw:    call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_ESC
        jr nz,.esc
        KEYHIT K_ENTER
        jr nz,.fy
        KEYHIT K_SPACE
        jr z,.fw
.fy:    call xc_beep
        ld a,1
        ret

; A = slot -> HL = its sl_info entry (16 bytes)
sl_ptr: ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,sl_info
        add hl,de
        ret

sl_modes:   dw s_mtut, s_mfree, s_mrand, s_mcar
sl_mode:    db 0
sl_sel:     db 0
sl_row:     db 0
sl_col:     db 0
sl_ip:      dw 0
sl_lbl:     db ' ','1',0
sl_info:    ds 16*NSLOT         ; mode, mission, day, hour, minute, name (10), 0
sl_hdr      equ dat_buf         ; page 0/1: EXOS maps its own segment into page 2
            ASSERT SLOT_HDR <= DAT_BUFSZ

        INCLUDE "gen/slotstr.inc"
