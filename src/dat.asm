; =====================================================================
;  THEDEEP.DAT: data file read through EXOS on demand
;  format: 'TDAT', count, count x (offset 24 bit, length 16 bit), data
; =====================================================================
DAT_CHAN    equ 0x56
DAT_BUFSZ   equ 640         ; read buffer (the DAT directory is not read whole: any number of entries)

; A = entry id, B = destination segment (0: plain Z80 address), HL = dest
; returns Z = ok, NZ = error
dat_load:
        ld (dl_id),a
        ld a,(dc_seg)           ; preloaded into RAM (more than 128 KB)?
        or a
        call nz,dc_go           ; carry: done from RAM
        ret c
        ld a,b
        ld (dl_seg),a
        ld (dl_dst),hl
        ld a,(isr_on)
        or a
        call nz,exos_enter
        ld a,DAT_CHAN
        ld de,dat_name
        EXOS 1                  ; open
        or a
        jp nz,.err
        ld de,dat_buf
        ld bc,5
        call .rd
        jp nz,.errc
        ld a,(dat_buf)
        cp 'T'
        jp nz,.errc
        ld a,(dl_id)
        ld b,a
        ld a,(dat_buf+4)        ; count
        dec a
        cp b
        jp c,.errc              ; id >= count
        ld l,b                  ; skip the directory up to this entry
                                ; (only its 5 bytes are read: the
        ld h,0                  ; directory may be bigger than dat_buf)
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de               ; id*5
        ld (dl_len),hl
        ld (dl_rem),hl
        xor a
        ld (dl_rem+2),a
        call .skip
        jr nz,.errc
        ld de,dat_buf
        ld bc,5
        call .rd
        jr nz,.errc
        ld bc,(dl_len)
        ld hl,dat_buf
        ; skip = offset - (5 + id*5 + 5)
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)               ; offset high byte
        inc hl
        push hl
        ex de,hl
        or a
        sbc hl,bc
        sbc a,0
        ld bc,10
        sbc hl,bc
        sbc a,0
        ld (dl_rem),hl
        ld (dl_rem+2),a
        pop hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (dl_len),de
        call .skip
        jr nz,.errc
        ld hl,(dl_len)
        ld (dl_rem),hl
        xor a
        ld (dl_rem+2),a
.ld:    call .chunk
        jr z,.done
        push bc
        ld de,dat_buf
        call .rd
        pop bc
        jr nz,.errc
        ld a,(dl_seg)
        or a
        jr z,.nos
        out (0xB3),a
.nos:   ld hl,dat_buf
        ld de,(dl_dst)
        ldir
        ld (dl_dst),de
        jr .ld
.done:  xor a
        jr .close
.errc:  ld a,1
.close: push af
        ld a,DAT_CHAN
        EXOS 3
        pop af
.err:   push af
        ld a,(isr_on)
        or a
        call nz,exos_leave
        pop af
        or a
        ret

; next chunk size of the 24 bit counter dl_rem into BC (Z if nothing left)
.chunk: ld hl,(dl_rem)
        ld bc,DAT_BUFSZ
        ld a,(dl_rem+2)
        or a
        jr nz,.big
        push hl
        sbc hl,bc
        pop hl
        jr nc,.big
        ld b,h
        ld c,l
        ld h,a
        ld l,a
        ld (dl_rem),hl
        ld a,b
        or c
        ret
.big:   sbc hl,bc               ; carry is clear here
        ld (dl_rem),hl
        ld a,(dl_rem+2)
        sbc a,0
        ld (dl_rem+2),a
        or 1                    ; NZ
        ret
; skip dl_rem bytes: Z ok, NZ error
.skip:  call .chunk
        ret z
        ld de,dat_buf
        call .rd
        ret nz
        jr .skip
; read BC bytes to DE, NZ on error
.rd:    ld a,DAT_CHAN
        EXOS 6
        or a
        ret

; the RAM copy of THEDEEP.DAT (src/dcinit.asm): its routine sits at WIN in
; segment dc_seg; interrupts stay off while page 3 is not cur_p3
dc_go:  di
        out (0xB3),a
        call WIN
        ld a,(cur_p3)           ; flags are kept
        out (0xB3),a
        ei
        ret
dc_seg:     db 0
dat_name:   db DATN_LEN
            db "THEDEEP.DAT"
DATN_LEN equ $-dat_name-1
dl_id:      db 0
dl_seg:     db 0
dl_dst:     dw 0
dl_len:     dw 0
dl_rem:     ds 3
isr_on:     db 0
