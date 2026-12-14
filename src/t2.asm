    DEVICE NOSLOT64K
    ORG 0x00F0
    db 0,5
    dw prog_end-0x0100
    ds 12,0
start:
    di
    in a,(0xB0) : ld (0x0080),a
    in a,(0xB1) : ld (0x0081),a
    in a,(0xB2) : ld (0x0082),a
    in a,(0xB3) : ld (0x0083),a
    ld (0x0084),sp
.l: jr .l
    ds 40000,0x55
prog_end:
    SAVEBIN "../build/t2.com",0x00F0,prog_end-0x00F0
