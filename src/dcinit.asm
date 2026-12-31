; =====================================================================
;  Preloading THEDEEP.DAT into RAM (machines with more than 128 KB).
;  DAT overlay over tx_block (entry dcc), run once from the main menu
;  (stub dc_init in logst.asm).  It takes up to DC_MAX free segments:
;  the first holds the routine dcr at WIN, the others the file itself
;  (segment k = file bytes k*16384 ..).  One segment is always given
;  back so that EXOS keeps room for its channel buffers (save, log).
;  With too little memory nothing changes: dat_load reads the disk.
;  Entries beyond the RAM copy (partial copy) also come from the disk.
; =====================================================================
DC_MAX  equ 13                  ; 1 + 12 x 16 KB: all but the history scenes (cine.asm seeks to those)

; EXOS returns into the program's own page-2 segment, not into this
; overlay: EXOS is called through a trampoline copied to page 1 (the
; spare end of dat_buf; the file is read 512 bytes at a time)
        MACRO DXOS num
            push af
            ld a,num
            ld (dt_fn),a
            pop af
            call dt
        ENDM

; opening screen (tools/splashpic.py): shown while THEDEEP.DAT is copied,
; then SPACE / ENTER / fire goes on to the title and the main menu.
; Test scripts press SPACE ~680 frames after the load line, then poke dc_seg 0.
dk_init:
        ld a,1
        ld (dc_try),a
        xor a                   ; the picture stands while the file is copied
        call scr_open
        ld hl,scr_pal           ; black until the picture's palettes are set
        ld de,scr_pal+1
        ld bc,SCR_BANDS*4-1
        ld (hl),0
        ldir
        ld a,SPL_BIAS           ; colours 8-15 of the picture
        ld (scr_bias),a
        call scr_lpt            ; (restarts Nick: EXOS' LPT has no video interrupt)
        ld a,D_SPLASHPIC
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call scr_pal_default    ; text rows: page colours again
        call pic_setup
        call pic_clear_text
        ld bc,0*256+20
        ld a,2
        call .tx
        ld bc,1*256+21
        ld a,1
        call .tx
        ld bc,2*256+22
        ld a,1
        call .tx
        call dk_copy
        ld bc,3*256+24          ; then the prompt
        ld a,2
        call .tx
        call music_title        ; Balázs: the music starts with the prompt
.w:     call wait_frame
        call kbd_edges
        KEYHIT K_SPACE
        jr nz,.x
        KEYHIT K_ENTER
        jr z,.w
        jr .x
.x:     ld a,r                  ; random seed (was rnd_seed in start)
        ld (rnd_state),a
        ; not scr_close: its panel_init + status_bar showed the game's panel
        ; for ~0.5 s between the opening screen and the main menu (Balázs)
        xor a
        ld (pic_on),a
        ld (scr_bias),a
        call video_init
        ld a,2
        ld (force_full),a
        xor a
        ld (map_frame),a        ; carry clear: main_menu restarts the title
        ret
; text B (index) at row C, colour A, in the current language
.tx:    push af
        MAPSEG SEG_PN
        ld a,(lang)
        add a,b
        add a,b
        add a,a
        ld e,a
        ld d,0
        ld hl,spl_tab
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld de,tut_buf           ; text output pages other segments in: copy to page 1
        push de
.cp:    ld a,(hl)
        ld (de),a
        inc hl
        inc de
        or a
        jr nz,.cp
        pop de
        ld b,c
        pop af
        jp scr_ctext
        INCLUDE "gen/splash.inc"

dk_copy:
        ld hl,dk_tr
        ld de,dat_buf+512
        ld bc,dk_tr_end-dk_tr
        ldir
        ; take free segments: DC_MAX + 1 tries, the last one is given back
        ld hl,dk_segs
        ld b,DC_MAX+1
.al:    push bc
        push hl
        DXOS 24
        ld e,c                  ; C = the segment
        pop hl
        pop bc
        ld c,e
        cp 0x7F                 ; the segment shared with EXOS: stop with it
        jr z,.sh
        or a
        jr nz,.ale
        ld a,c                  ; video RAM (FC..FF): keep it allocated, unused
        cp SEG_VA
        jr nc,.vid
        xor a
.sh:    ld (hl),c
        inc hl
        or a
        jr nz,.ale
        djnz .al
        jr .ale
.vid:   xor a
        djnz .al
.ale:   ld de,dk_segs
        or a
        sbc hl,de
        ld a,l
        or a
        jp z,.nomem
        dec a
        ld (dk_n),a
        add hl,de
        dec hl
        ld c,(hl)
        DXOS 25                 ; give the last one back
        ld a,(dk_n)
        cp 2
        jp c,.free              ; not even one data segment: disk only
        ; read the file in 512-byte pieces
        ld a,DAT_CHAN
        ld de,dat_name
        DXOS 1
        or a
        jp nz,.free
        xor a
        ld (dk_idx),a
        ld h,a
        ld l,a
        ld (dk_off),hl
        ld (dk_top),hl
        ld (dk_top+2),a
.rd:    ld a,(dk_n)
        dec a
        ld b,a
        ld a,(dk_idx)
        cp b
        jr nc,.full             ; all data segments used
        ld a,DAT_CHAN
        ld de,dat_buf
        ld bc,512
        DXOS 6
        push af
        ld hl,512
        or a
        jr nz,.part
        ld b,a
        ld c,a
.part:  sbc hl,bc               ; bytes read (carry clear: or a / ld)
        ld b,h
        ld c,l
        ld a,b
        or c
        jr z,.cpd
        ; copy dat_buf -> data segment dk_idx at dk_off
        ld a,(dk_idx)
        ld e,a
        ld d,0
        ld hl,dk_segs+1
        add hl,de
        ld a,(hl)
        di
        out (0xB3),a
        ld hl,(dk_off)
        ld de,WIN
        add hl,de
        ex de,hl
        ld hl,dat_buf
        push bc
        ldir
        pop bc
        ld a,(cur_p3)
        out (0xB3),a
        ei
        ld hl,(dk_top)
        add hl,bc
        ld (dk_top),hl
        jr nc,.cpd
        ld hl,dk_top+2
        inc (hl)
.cpd:   ld hl,(dk_off)
        ld de,512
        add hl,de
        ld a,h
        cp 0x40
        jr c,.no
        ld hl,dk_idx
        inc (hl)
        ld hl,0
.no:    ld (dk_off),hl
        pop af
        or a
        jr z,.rd                ; end of file (or an error): stop
.full:  ld a,DAT_CHAN
        DXOS 3
        ld hl,(dk_top)
        ld a,(dk_top+2)         ; 12 full segments = 0x030000: the low word is 0
        or h
        or l
        jp z,.free
        ; the routine and its tables into the first segment
        di
        ld a,(dk_segs)
        out (0xB3),a
        ld hl,dk_rt
        ld de,WIN
        ld bc,dk_rt_end-dk_rt
        ldir
        ld hl,dk_segs+1
        ld de,dr_tab
        ld bc,DC_MAX-1
        ldir
        ld hl,dk_top
        ld de,dr_top
        ld bc,3
        ldir
        ld a,(cur_p3)
        out (0xB3),a
        ei
        ld a,(dk_segs)
        ld (dc_seg),a           ; from now on dat_load reads RAM
        ; one more segment for the ships' pictures (sprc.asm), if EXOS still
        ; has another one after it
        DXOS 24
        cp 1
        ret nc                  ; none left (or the shared one)
        ld a,c
        cp SEG_VA
        ret nc
        push bc
        DXOS 24
        or a                    ; (0x7F: the shared segment)
        push af
        call z,.gb              ; it was only a look: give it back
        pop af
        pop bc
        jr nz,.gb
        push bc
        ld b,c
        ld hl,WIN+(sprc-0x8000)
        ld a,D_SPRC
        call dat_load
        pop bc
        ld a,c
        jr c,.on
        jr nz,.gb
.on:    ld (sc_seg),a
        ret
.gb:    DXOS 25
        ret
.free:  ; not enough: give every segment back
        ld a,(dk_n)
        or a
        jr z,.nomem
        ld b,a
        ld hl,dk_segs
.fl:    push bc
        push hl
        ld c,(hl)
        DXOS 25
        pop hl
        pop bc
        inc hl
        djnz .fl
.nomem: ret

dk_tr:
        DISP dat_buf+512
dt:     push af
        push bc
        push de
        call exos_enter
        pop de
        pop bc
        pop af
        rst 0x30
dt_fn:  db 0
        push af
        push bc
        push de
        call exos_leave
        pop de
        pop bc
        pop af
        ret
        ENT
dk_tr_end:
        ASSERT dk_tr_end-dk_tr <= DAT_BUFSZ-512

dk_segs:    ds DC_MAX+1
dk_n:       db 0
dk_idx:     db 0
dk_off:     dw 0
dk_top:     ds 3

; ---------------------------------------------------------------------
; runtime routine, copied to WIN of the first segment; dc_go (dat.asm)
; calls it with interrupts off and page 3 = that segment.
; in: (dl_id), B = destination segment (0: plain address), HL = destination
; out: carry + Z = loaded from RAM; no carry = not in RAM (B, HL kept)
dk_rt:
        DISP WIN
dcr:    push hl
        push bc
        ld a,(dr_tab)           ; data segment 0 starts with the DAT directory
        out (0xB2),a
        ld a,(dl_id)
        ld hl,0x8004
        cp (hl)
        jp nc,.no
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        ld de,0x8005
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)               ; C:DE = offset
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a                  ; HL = length
        ld (dr_len),hl
        ld (dr_off),de
        ld a,c
        ld (dr_off+2),a
        add hl,de
        adc a,0                 ; A:HL = end of the entry
        ex de,hl
        ld hl,(dr_top)
        or a
        sbc hl,de
        ld e,a
        ld a,(dr_top+2)
        sbc a,e
        jp c,.no                ; beyond the RAM copy
        pop bc
        pop hl
        ld a,b
        ld (dl_seg),a
        ld (dl_dst),hl
.lp:    ld hl,(dr_len)
        ld a,h
        or l
        jr z,.end
        ld bc,512               ; n = min(length, 512, room in the segment)
        push hl
        or a
        sbc hl,bc
        pop hl
        jr nc,.m1
        ld b,h
        ld c,l
.m1:    ld hl,(dr_off)
        ld a,h
        and 0x3F
        ld h,a                  ; position in the segment
        push hl
        ex de,hl
        ld hl,0x4000
        or a
        sbc hl,de
        sbc hl,bc
        jr nc,.m2
        add hl,bc
        ld b,h
        ld c,l
.m2:    ld a,(dr_off+1)         ; segment = offset >> 14
        rlca
        rlca
        and 3
        ld e,a
        ld a,(dr_off+2)
        add a,a
        add a,a
        or e
        ld e,a
        ld d,0
        ld hl,dr_tab
        add hl,de
        ld a,(hl)
        out (0xB2),a
        pop hl
        set 7,h
        ld de,dat_buf
        push bc
        ldir
        pop bc
        ld a,(dl_seg)
        ld de,(dl_dst)
        or a
        jr z,.pl
        out (0xB2),a
        res 6,d                 ; page-3 address -> page 2
.pl:    ld hl,dat_buf
        push bc
        ldir
        pop bc
        ld hl,(dl_dst)
        add hl,bc
        ld (dl_dst),hl
        ld hl,(dr_off)
        add hl,bc
        ld (dr_off),hl
        jr nc,.c1
        ld hl,dr_off+2
        inc (hl)
.c1:    ld hl,(dr_len)
        or a
        sbc hl,bc
        ld (dr_len),hl
        jr .lp
.end:   ld a,(cur_p2)
        out (0xB2),a
        xor a
        scf
        ret
.no:    ld a,(cur_p2)
        out (0xB2),a
        pop bc
        pop hl
        or a
        ret
dr_tab:     ds DC_MAX-1
dr_top:     ds 3
dr_off:     ds 3
dr_len:     dw 0
        ENT
dk_rt_end:
