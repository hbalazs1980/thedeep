; =====================================================================
;  Special operations 2 and 5: eight mines on the route of a convoy
;  (spcom.asm).  A mine is live ten minutes after it was laid; then every
;  ship, and our own boat, within MI_R of it sets it off.
; =====================================================================
MI_N    equ 8
MI_R    equ 120
MI_OWN  equ 60
MI_ARM  equ 10
SP_GOAL equ 2
SL_X    equ 40000               ; operation 2; the other one: sec
SL_Y    equ 2400
SL_H    equ 128
        INCLUDE "spcom.asm"

sec:    ld a,(mis_rec+MR_GOAL)  ; which route
        cp 4
        jr nz,.r
        ld hl,10400
        ld (lane.sx+1),hl
        ld (lmap.sx+1),hl
        ld hl,9700
        ld (lane.sy+1),hl
        ld (lmap.sy+1),hl
        ld a,121
        ld (sl_h),a
.r:     call lane
        ld hl,sp_st+S_CD
        ld a,(hl)
        or a
        jr z,.c
        dec (hl)
.c:     call minute
        ld b,MI_N
        ld ix,sp_st+S_MI
        jr z,.m
.a:     ld a,(ix+4)             ; minutes until it is live
        dec a
        cp 0xFE
        jr nc,.an               ; (live: 0; gone: 0xFF)
        ld (ix+4),a
.an:    call nxt
        djnz .a
.m:     ld hl,sp_st+S_K         ; one mine a second
        ld a,(hl)
        inc a
        and MI_N-1
        ld (hl),a
        ld b,a
        inc b
        ld ix,sp_st+S_MI-6
.f:     call nxt
        djnz .f
        ld hl,sp_st+S_N
        cp (hl)
        ret nc
        ld a,(ix+4)
        or a
        ret nz
        push ix
        pop iy
        ld ix,sub_obj
        ld bc,MI_OWN
        call atm
        jr c,.own
        ld ix,ships
        ld b,CONV_SLOTS
.s:     push bc
        ld a,(ix+SH_TYPE)
        dec a
        cp T_TORPBOAT
        jr nc,.n
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld bc,MI_R
        call atm
        jr c,.hit
.n:     pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .s
        ret
.hit:   pop bc
        ld (iy+4),0xFF
        call blow
        ld de,sx_mhit
        ld a,2
        jp sayn
.own:   ld (iy+4),0xFF
        ld hl,mine_hit          ; land.asm
        jp xc_hl
nxt:    ld de,6
        add ix,de
        ret
; carry: IX at mine IY
atm:    ld l,(iy+0)
        ld h,(iy+1)
        ld e,(iy+2)
        ld d,(iy+3)
        jp snear

key:    call enter
        ret z
        ld a,(sp_st+S_N)
        cp MI_N
        ld de,sx_mno
        jr nc,.no
        ld a,(sp_st+S_CD)
        or a
        ld de,sx_mwait
        jr nz,.no
        ld a,(sub_depth+1)
        cp 31
        ld de,sx_mdeep
        jr c,.lay
.no:    ld a,3
        jp post_msg
.lay:   ld hl,sp_st+S_N
        ld b,(hl)
        inc (hl)
        inc b
        ld ix,sp_st+S_MI-6
.f:     call nxt
        djnz .f
        ld hl,(sub_x)
        ld (ix+0),l
        ld (ix+1),h
        ld hl,(sub_y)
        ld (ix+2),l
        ld (ix+3),h
        ld (ix+4),MI_ARM
        ld a,60
        ld (sp_st+S_CD),a
        ld a,FX_SPLASH
        ld b,PAN_C
        call snd_play
        ld de,sx_mlaid
        ld a,1
        call post_msg
        ld a,(sp_st+S_N)
        ld b,a
        ld a,'0'+MI_N
        sub b
        jp pchar

obj:    ld a,(sp_st+S_HIT)
        cp SP_GOAL
        ccf
        sbc a,a
        ret
draw:   ret
map:    call lmap
        ld a,(sp_st+S_N)
        or a
        ret z
        ld b,a
        ld ix,sp_st+S_MI
.l:     push bc
        ld a,(ix+4)
        inc a
        jr z,.n
        ld c,(ix+0)
        ld b,(ix+1)
        ld e,(ix+2)
        ld d,(ix+3)
        ld a,3
        push ix
        call dot
        pop ix
.n:     call nxt
        pop bc
        djnz .l
        ret
now:    ld a,(sp_st+S_N)
        cp MI_N
        ld de,sx_mnow1
        ret c
        ld de,sx_mnow2
        ret

        INCLUDE "splane.asm"
        INCLUDE "gen/sp_mine.inc"
sx_task equ sx_mtask
