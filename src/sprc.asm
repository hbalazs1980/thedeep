; =====================================================================
;  Ship pictures kept ready (BUILD 302, Balázs 2026-12-25 "Nezd meg alaposan
;  tudunk e valahol meg gyorsitani"): machines with more than 128 KB only.
;  This code runs in page 2 in a segment of its own (sc_seg, claimed by
;  dcinit.asm; DAT entry sprc).  render_ship calls sc_go (convrep.asm) once
;  the ship's size, place and shift within the byte are known:
;    first time   - the key is noted, the ship is drawn the usual way;
;    second time  - it is drawn into this segment on colour 0 and on
;                   colour 3: equal pixels are the ship, the others the
;                   mask; both are stored byte by byte;
;    then         - masked copy, about five times as fast.
;  When the store is full everything is forgotten and it starts again.
;  Segment: +0 work bitmap (rows of 80 bytes, row 0 unused), code, key table,
;  store up to the end.
; =====================================================================
SC_H    equ 56                  ; most rows
SC_W    equ 56                  ; most bytes a row
SC_MAX  equ 1900                ; most bytes of a picture (w * rows; two are stored)
SC_KN   equ 64                  ; keys (8 bytes: 5 key, pointer or 0, spare)

; carry set = drawn; all registers may change
sc_main:
        ld a,(rs_fast)          ; not wholly inside the view
        or a
        ret z
        ld a,(rs_type)
        ld c,a
        xor T_HOSP              ; (her crosses are drawn row by row)
        ret z
        ld a,(mis_no)
        cp 24                   ; the cruiser's picture changes then
        ld a,c
        jr c,.ty
        add a,16
.ty:    cp T_SCHOON             ; three kinds of picture (evt.asm)
        jr nz,.t2
        ld a,(ty_tab+(T_SCHOON-1)*8+TY_SIZE)
        add a,32
.t2:    ld b,a                  ; dark against the land (land.asm rs_bg): another
        ld a,(tbl_colpat+2)     ; picture, bit 7
        and 0x80
        or b
        ld (sk_key),a
        ld a,(rs_off)
        ld (sk_key+3),a
        ld b,a
        ld a,(rs_h)
        ld (sk_key+1),a
        sub b
        ret z
        ld c,a                  ; C = rows
        cp SC_H+1
        ret nc                  ; (carry clear)
        ld (sc_dy),a
        ld a,(rs_wl)
        sub c
        ccf
        ret nc                  ; begins above the view
        ld (sc_y0),a
        ld a,(rs_left)
        and 3
        ld (sc_sh),a
        ld b,a
        ld a,(rs_l)
        ld (sk_key+2),a
        add a,b                 ; (no carry: fast_chk)
        rrca
        rrca
        and 63
        inc a
        ld (sc_w),a
        cp SC_W+1
        ret nc
        ld a,(rs_mir)
        add a,a
        add a,a
        or b
        ld (sk_key+4),a
        ; look the key up: start = hash, up to 4 places
        add a,a
        add a,a
        add a,a
        ld hl,sk_key+1
        add a,(hl)
        inc hl
        add a,(hl)
        and SC_KN-1
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,sc_keys
        add hl,de
        ld b,4
.lk:    ld a,(hl)
        or a
        jr z,.new
        push hl
        ld de,sk_key
        ld c,5
.cp:    ld a,(de)
        cp (hl)
        jr nz,.ne
        inc hl
        inc de
        dec c
        jr nz,.cp
        pop de
        ld e,(hl)
        inc hl
        ld a,(hl)
        or a
        jp z,.make
        ld d,a
        jp sc_blit
.ne:    pop hl
        ld de,8
        add hl,de
        djnz .lk
        call sc_flush           ; four others in its places: start again
        ret                     ; (carry clear)
.new:   ex de,hl
        ld hl,sk_key
        ld bc,5
        ldir
        xor a                   ; carry clear
        ld (de),a
        inc de
        ld (de),a
        ret

; second time: HL = the pointer's high byte
.make:  dec hl
        ld (sc_kp),hl
        ld a,(sc_w)
        ld e,a
        ld d,0
        ld a,(sc_dy)
        call mul16x8
        ld de,SC_MAX+1
        or a
        sbc hl,de
        ret nc                  ; too big
        add hl,de
        add hl,hl               ; the raw pairs, behind the room for the headers
        ex de,hl
        ld a,(sc_dy)
        ld l,a
        ld h,0
        ld b,h
        ld c,l
        add hl,hl
        add hl,hl
        add hl,bc               ; rows * 5
        ld bc,8
        add hl,bc
        ld bc,(sc_free)
        add hl,bc
        ld (sc_raw),hl
        add hl,de
        jr c,.full
        ld de,0xC000
        or a
        sbc hl,de
        jr c,.room
        jr z,.room
.full:  call sc_flush
        ret
.room:
        ; draw it into the work bitmap
        ld hl,(rs_left)
        push hl
        ld a,(rs_wl)
        push af
        ld hl,(hl_ymin)
        push hl
        ld a,(cur_p3)
        push af
        ld a,(sc_seg)
        ld (cur_p3),a
        out (0xB3),a
        ld a,(sc_sh)
        ld l,a
        ld h,0
        ld (rs_left),hl
        ld a,(sc_dy)
        inc a
        ld (rs_wl),a            ; so that it begins in row 1
        ld hl,0x00FF
        ld (hl_ymin),hl
        ld b,1                  ; on colour 0
        ld a,(sc_dy)
        ld c,a
        call vclear_rows
        call .draw
        ld hl,(sc_raw)
        inc hl
        call .walk              ; its pixels, 0 elsewhere
.s1:    ld a,(hl)
        ld (de),a
        inc hl
        inc de
        inc de
        djnz .s1
        call .next
        jr nz,.s1
        ld a,(sc_dy)            ; on colour 3
        ld c,a
        ld b,1
        ld a,0xFF
        call vfill_rows
        call .draw
        ld hl,(sc_raw)
        call .walk
.s2:    inc de
        ld a,(de)
        dec de
        xor (hl)                ; 1 = not the ship: these bits stay
        ld (de),a
        inc hl
        inc de
        inc de
        djnz .s2
        call .next
        jr nz,.s2
        ld bc,(hl_ymin)         ; first and last row it touched
        pop af
        ld (cur_p3),a
        out (0xB3),a
        pop hl
        ld (hl_ymin),hl
        pop af
        ld (rs_wl),a
        pop hl
        ld (rs_left),hl
        ld a,c
        inc a
        jr nz,.sm
        ld bc,0x0101            ; nothing at all: an empty picture (until BUILD 305
.sm:    dec c                   ; it was made again in every loop)
        dec b
        ld hl,(sc_free)
        ld (hl),c
        inc hl
        ld (hl),b
        dec hl
        ex de,hl
        ld hl,(sc_kp)
        ld (hl),e
        inc hl
        ld (hl),d
        push de
        inc de
        inc de
        call sc_pack
        ld (sc_free),de
        pop de
        jp sc_blit
.draw:  ld hl,(rs_l)            ; what rs_draw expects
        add hl,hl
        ld b,h
        ld c,l
        ld a,(sc_sh)
        ld h,a
        ld l,0
        jp sc_draw              ; (convrep.asm: it changes page 2)
.walk:  ex de,hl                ; HL = work bitmap, DE = store, B = bytes, C = rows
        ld hl,0x8000+80
        ld a,(sc_dy)
        ld c,a
        ld a,(sc_w)
        ld b,a
        ret
.next:  ld a,(sc_w)
        ld b,a
        ld a,80
        sub b
        add a,l
        ld l,a
        jr nc,.nc
        inc h
.nc:    dec c
        ret

; the raw rows (sc_raw) -> DE = the finished picture (BUILD 306): for each row the
; way from the last byte drawn, the entry into the copy loop, then mask and
; pixels only from the first to the last byte with anything in it
sc_pack:
        ld hl,(sc_raw)
        ld (.rd+1),hl
        ld bc,0
        ld (.adv+1),bc
        ld a,(sc_dy)
        ld (.rows),a
.rw:
.rd:    ld hl,0
        ld a,(sc_w)
        ld b,a                  ; B = bytes left
        ld c,0                  ; C = empty bytes on the left
.a:     ld a,(hl)
        inc hl
        inc a
        jr nz,.f
        ld a,(hl)
        or a
        jr nz,.f
        inc hl
        inc c
        djnz .a
        ld (.rd+1),hl           ; an empty row
        ld hl,(.adv+1)
        ld bc,ROWB
        add hl,bc
        ld (.adv+1),hl
        jr .nx
.f:     dec hl                  ; HL = first pair to keep, B pairs to the end
        push hl
        push bc
        ld c,b
        ld b,0
        add hl,bc
        add hl,bc
        ld (.rd+1),hl
        pop bc
.b:     dec hl                  ; the empty ones on the right
        ld a,(hl)
        or a
        jr nz,.g
        dec hl
        ld a,(hl)
        inc a
        jr nz,.g
        djnz .b                 ; (stops at the first pair)
.g:     push bc                 ; B = pairs, C = left
        ld b,0
.adv:   ld hl,0
        add hl,bc
        ex de,hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ex de,hl
        pop bc
        ld a,ROWB               ; from here to the start of the next row
        sub b
        sub c
        ld l,a
        ld h,0
        ld (.adv+1),hl
        ld c,b
        ld b,0
        push bc
        ld h,b                  ; entry = end - 6 * pairs
        ld l,c
        add hl,hl
        add hl,bc
        add hl,hl
        ld b,h
        ld c,l
        ld hl,sc_blit.end
        or a
        sbc hl,bc
        ex de,hl
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ex de,hl
        pop bc
        pop hl
        sla c
        ldir
.nx:    ld hl,.rows
        dec (hl)
        ld a,(hl)
        ld bc,sc_blit.fin
        jr z,.hd
        and 7                   ; let the interrupts in every 8 rows
        jp nz,.rw
        ld bc,sc_blit.brk
        call .hd
        jp .rw
.hd:    ex de,hl
        xor a
        ld (hl),a
        inc hl
        ld (hl),a
        inc hl
        ld (hl),c
        inc hl
        ld (hl),b
        inc hl
        ex de,hl
        ret
.rows:  db 0

; DE = picture: copy it to the view
sc_blit:
        ld hl,hl_ymin
        ld a,(sc_y0)
        ld c,a
        ld a,(de)
        inc de
        add a,c
        cp (hl)
        jr nc,.t1
        ld (hl),a
.t1:    inc hl
        ld a,(de)
        inc de
        add a,c
        cp (hl)
        jr c,.t2
        ld (hl),a
.t2:    push de
        ld l,c
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(rs_left)         ; 0..319
        srl h
        rr l
        srl l
        add hl,de               ; HL = first byte of the view
        pop de
        ld (.sp+1),sp
        di
        ex de,hl
        ld sp,hl                ; SP = the picture
        ex de,hl
        pop de
        add hl,de
        ret                     ; into the loop
        DUP SC_W
        pop bc                  ; C = mask, B = pixels
        ld a,(hl)
        and c
        or b
        ld (hl),a
        inc hl
        EDUP
.end:   pop de                  ; way to the next row's first byte
        add hl,de
        ret                     ; its entry (or .brk, .fin)
.brk:   ld (.sv+1),sp
        ld sp,(.sp+1)
        ei
        nop
        di
.sv:    ld sp,0
        pop de
        add hl,de
        ret
.fin:
.sp:    ld sp,0
        ei
        scf
        ret

; forget everything (carry clear)
sc_flush:
        ld hl,sc_keys
        ld de,sc_keys+1
        ld bc,(SC_KN+4)*8-1
        ld (hl),0
        ldir
        ld hl,sc_store
        ld (sc_free),hl
        or a
        ret

sk_key:     ds 5                ; type, height, length, sunk rows, mirror + shift
sc_dy:      db 0
sc_y0:      db 0
sc_sh:      db 0
sc_w:       db 0
sc_raw:     dw 0
sc_kp:      dw 0
sc_free:    dw sc_store
sc_keys:    ds (SC_KN+4)*8
sc_store:                       ; not in the DAT
