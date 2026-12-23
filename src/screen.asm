; =====================================================================
;  full-screen pages (briefing, debriefing, service record, chart)
;  200 lines from the panel segment (FD, 80 byte rows), own LPT in FC,
;  25 bands of 8 lines, each band with its own palette
; =====================================================================
NICK_PLPT   equ 0x3A00
SCR_BANDS   equ 25

; open a page: A = number of 16-colour bands at the top (0 = text page)
; band palettes: scr_pal (4 colours per band, default page colours)
scr_open:
        ld (scr_n16),a
        xor a
        ld (kmap_on),a          ; pages read the real keys
        ld a,(scr_n16)
        call swap_wait
        ld a,1
        ld (pic_on),a
        xor a
        ld (engine_vol),a
        ld a,SEG_PN
        call clear_seg
        call scr_pal_default
        ; fall through
; (re)build the page LPT from scr_pal / scr_pal16
scr_lpt:
        MAPSEG SEG_VA
        ld de,WIN+(NICK_PLPT&0x3FFF)
        ld hl,scr_fill
        ld bc,16
        ldir
        ld ix,scr_pal
        ld hl,0x4000            ; Nick address of the page (FD)
        ld b,0
.bl:    push bc
        ld a,0xF8               ; 8 lines
        ld (de),a
        inc de
        call .is16
        ld a,0x32
        jr nz,.m4
        ld a,0x52
.m4:    ld (de),a
        inc de
        ld a,LPT_LM0
        ld (de),a
        inc de
        ld a,2*LPT_LM0+40-LPT_LM0
        ld (de),a
        inc de
        ld a,l
        ld (de),a
        inc de
        ld a,h
        ld (de),a
        inc de
        push hl
        xor a
        ld (de),a
        inc de
        ld (de),a
        inc de
        call .is16
        jr z,.p16
        ; 4 colours from scr_pal
        push ix
        pop hl
        ld bc,4
        ldir
        xor a
        ld b,4
.z4:    ld (de),a
        inc de
        djnz .z4
        jr .pn
.p16:   ; 8 colours from the picture's palette table
        ld hl,(scr_p16)
        ld bc,8
        ldir
        ld (scr_p16),hl
.pn:    pop hl
        ld bc,8*ROWB
        add hl,bc
        ld bc,4
        add ix,bc
        pop bc
        inc b
        ld a,b
        cp SCR_BANDS
        jr c,.bl
        ld hl,scr_fill
        ld bc,16
        ldir
        jr .tail
; Z if band B is a 16-colour band (B < scr_n16)
.is16:  ld a,(scr_n16)
        cp b
        jr c,.n
        jr z,.n
        xor a
        ret
.n:     or 1
        ret
.tail:  ld hl,lpt_rest+16*LPT_NREST ; sync / border tail
        ld bc,LPT_REST_LEN-16*LPT_NREST
        ldir
        call scr_ports
        jp lpt_restart
scr_ports:
        xor a
        out (0x81),a            ; black border
        ld a,(scr_bias)
        out (0x80),a
        ld a,low (NICK_PLPT>>4)
        out (0x82),a
        ld a,0xC0|(NICK_PLPT>>12)   ; next frame, no restart (see nick_lpt_ports)
        out (0x83),a
        ret

; 26 empty lines above / below the page (LD1 -> zero bytes at the end of FD)
scr_fill:   db 256-46,0x22,LPT_LM0,LPT_LM0+40, 0x80,0x7E, 0,0, 0,0,0,0,0,0,0,0

scr_pal_default:
        ld hl,scr_pal
        ld b,SCR_BANDS
.l:     ld (hl),SCR_C0
        inc hl
        ld (hl),SCR_C1
        inc hl
        ld (hl),SCR_C2
        inc hl
        ld (hl),SCR_C3
        inc hl
        djnz .l
        ret

; back to the game screen
scr_close:
        xor a
        ld (pic_on),a
        call video_init
        call panel_init
        ld a,1
        ld (need_pal),a
        ld a,2
        ld (force_full),a
        ld a,0xFF
        ld (pal_idx),a
        ld (view_mode),a
        ld (uw_level),a
        xor a
        ld (map_frame),a
        jp scr_cl2              ; convrep.asm: forget the shown message

; text helpers for pages: B = row (0..24), C = column, DE = string, A = colour
scr_text:
        call .at
.ps:    jp pstr
.at:    ld (txt_fg),a
        xor a
        ld (txt_bg),a
        push de
        call at_panel
        pop de
        ret
; centred, to half a character (Balázs 2026-12-23: the orders page was off)
scr_ctext:
        push af
        push de
        call strlen
        pop de
        cpl
        add a,41                ; 40 - length
        srl a
        ld c,a
        pop hl
        ld a,h
        push af                 ; carry = an odd length
        call scr_text.at
        pop af
        jr nc,scr_text.ps
        ld hl,txt_ptr           ; even address: no carry into the high byte
        inc (hl)
        jr scr_text.ps

; print a 0-terminated list of 0-terminated lines (ends with 0xFF) from row B
scr_lines:
.l:     ld a,(de)
        inc a
        ret z
        push bc
        ld a,1
        ld c,a
        call scr_text
        inc de                  ; skip terminator
        pop bc
        inc b
        jr .l

; wait for SPACE / fire / ENTER (Z) or ESC (NZ), music keeps playing
scr_wait:
        call wait_frame
        call kbd_edges
        call music_tick
        ld hl,(scr_hook)        ; H page: radio log paging (helpo.asm rl_key)
        ld a,h
        or a
        call nz,yc_hl
        KEYHIT K_ESC
        jr nz,.esc
        ld a,(scr_xk)           ; the key that opened the page (L, D, H, K)
        cp 10
        jr nc,.nx
        ld e,a
        ld d,0
        ld hl,kpress
        add hl,de
        ld a,(scr_xk+1)
        and (hl)
        jr nz,.esc
.nx:    KEYHIT K_SPACE
        jr nz,.ok
        KEYHIT K_ENTER
        jr z,scr_wait
.ok:    xor a
        ld (scr_hook+1),a
        ret
.esc:   xor a
        ld (scr_hook+1),a
        inc a
        ret

scr_xk:     db 0xFF,0       ; kpress offset + bit of the closing key, FF = none
pic_on:     db 0
scr_n16:    db 0
scr_bias:   db 0
scr_p16:    dw 0
scr_pal:    ds SCR_BANDS*4
