; career torpedo totals (subd.asm th_car): 11-bit counters in bit 4 of the
; tons' high byte of the log entries.  Included in the replay and flag modules.
; -> ts_f = torpedoes, ts_h = hits (0, 0 if there were none)
ts_get: ld ix,car_log+1+10*4
        call .n
        ld (ts_f),hl
        ld ix,car_log+1+21*4
        call .n
        ld (ts_h),hl
        ret
.n:     ld hl,0
        ld b,11
        ld de,-4
.l:     ld a,(ix+0)
        rrca
        rrca
        rrca
        rrca
        rrca                    ; bit 4 -> carry
        adc hl,hl
        add ix,de
        djnz .l
        ret
; HL = 100 * HL / DE (HL <= DE < 2048; DE = 0: 0), rounded down
ts_pc:  ld a,d
        or e
        jr nz,.d
        ld h,a
        ld l,a
        ret
.d:     push de                 ; HL * 100 may pass 16 bits: halve both first
.h:     ld a,h
        cp 2
        jr c,.m
        srl h
        rr l
        srl d
        rr e
        jr .h
.m:     push de
        ld de,100
        call mul_hl_de
        pop de
        call div16
        pop de
        ret
ts_f:   dw 0
ts_h:   dw 0
