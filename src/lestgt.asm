; lessons 12, 16, 18: the target
; a freighter crossing 2.2 km ahead of us from left to right, as in lesson 4; the
; next one comes when she has got 3.5 km away
mv_tgt: ld a,(L_MV)
        or a
        jr z,.m
        ld a,(ships+SH_TYPE)    ; sunk before she was needed: the next one
        or a                    ; now, not in 15 minutes
        jr nz,.a
        ld (L_MV),a
        ld hl,1
        ld (conv_wait),hl
        ret
.a:     ld a,(ships+SH_DIST+1)
        cp 3584/256
        ret c
        ld a,(ships+SH_SINK)
        or a
        ret nz
        ld (L_MV),a
.m:     ld a,(sub_head+1)
        sub 13                  ; 18 degrees left of our bow
        push af
        call sin_a
        ld hl,2236
        call mulsin
        ld b,h
        ld c,l
        pop af
        push bc
        call cos_a
        ld hl,2236              ; (mulsin takes HL as unsigned)
        call mulsin
        ex de,hl
        ld hl,0
        or a
        sbc hl,de
        ex de,hl
        pop bc
        ld a,(sub_head+1)
        add a,64
        call mv
        ret nz
        ld a,T_FREIGHTER
        ld (ships+SH_TYPE),a
        ld a,1                  ; (any hit sinks her)
        ld (ships+SH_HP),a
        ld a,2236/256           ; (until the ships' own tick measures it: the
        ld (ships+SH_DIST+1),a  ; old one would send for the next ship)
        xor a
        ret
sunk:   ld a,(score_n)
        or a
        ret
