; ---- a convoy on a fixed route: SL_X, SL_Y, course sl_h (spmine.asm changes
; them for its second operation)
; game second: the convoy sails, now or again
lane:   ld hl,(conv_wait)
        ld de,3
        or a
        sbc hl,de
        ret nc
        ld hl,900               ; the next one, 15 minutes after the last ship
        ld (conv_wait),hl
        call convoy_spawn
        xor a
        ld (sp_st+S_MSK),a
        ld de,(conv_obj+3)
.sx:    ld hl,SL_X
        or a
        sbc hl,de
        ld (.dx+1),hl
        ld de,(conv_obj+6)
.sy:    ld hl,SL_Y
        or a
        sbc hl,de
        ld (.dy+1),hl
        ld a,(sl_h)
        ld (conv_head),a
        ld (cs_base),a
        ld hl,0xFFFF            ; no zigzag
        ld (conv_zig),hl
        ld ix,conv_obj
        call .mv
        ld ix,ships
        ld b,CONV_SLOTS
.l:     call .mv
        ld a,(sl_h)
        ld (ix+SH_HEAD),a
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ld hl,msg_convoy
        jp xc_hl
.mv:    ld l,(ix+3)
        ld h,(ix+4)
.dx:    ld de,0
        add hl,de
        ld (ix+3),l
        ld (ix+4),h
        ld l,(ix+6)
        ld h,(ix+7)
.dy:    ld de,0
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        ret
; TAB chart: the route in dots
lmap:
.sx:    ld hl,SL_X
        ld (lm_x),hl
.sy:    ld hl,SL_Y
        ld (lm_y),hl
        ld b,21
.l:     push bc
        ld bc,(lm_x)
        ld de,(lm_y)
        ld a,2
        call dot
        ld a,(sl_h)
        call sin_a
        ld hl,3000
        call smul
        ld de,(lm_x)
        add hl,de
        ld (lm_x),hl
        ld a,(sl_h)
        call cos_a
        ld hl,3000
        call smul
        ex de,hl
        ld hl,(lm_y)
        or a
        sbc hl,de
        ld (lm_y),hl
        pop bc
        ld a,h                  ; the edge
        cp 250
        ret nc
        ld a,(lm_x+1)
        cp 250
        ret nc
        djnz .l
        ret
lm_x:     dw 0
lm_y:     dw 0
sl_h:   db SL_H
