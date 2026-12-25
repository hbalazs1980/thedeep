; =====================================================================
;  Special operation 4: two human torpedoes (chariots) with two divers each
;  (spcom.asm).  Night, on the surface, stopped, 1..4 km from the gate of the
;  net: five minutes to launch them, forty to the charges; then the boat waits
;  where they left it.
; =====================================================================
SP_GOAL equ 2
SP_GATE equ 0
CH_PREP equ 5
CH_FUSE equ 40
CH_LOST equ 50                  ; minutes after the charges
CH_WAIT equ 180                 ; seconds to take them on board
        INCLUDE "spcom.asm"

sec:    call harb
        call minute
        ld a,(sp_st+S_PH)
        jr z,.s
        or a
        ret z
        cp 4
        ret nc
        ld hl,sp_st+S_T
        dec (hl)
        jr nz,.s
        dec a
        jr z,.go
        dec a
        jr z,.boom
        ld a,5                  ; not found
        ld de,sx_clost
        jr .set
.go:    ld (hl),CH_FUSE
        ld hl,(sub_x)
        ld (sp_st+S_LX),hl
        ld hl,(sub_y)
        ld (sp_st+S_LY),hl
        ld a,2
        ld de,sx_cgo
.set:   ld (sp_st+S_PH),a
        ld a,1
        jp say
.boom:  ld (hl),CH_LOST
        ld a,3
        ld (sp_st+S_PH),a
        ld ix,ships+SH_SIZE     ; under the two in the middle, or the next
        ld b,3
.b:     push bc
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.bn
        ld a,(sp_st+S_HIT)
        cp SP_GOAL
        call c,sink
.bn:    pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .b
        ld de,sx_cboom
        ld a,1
        jp say
; every second
.s:     dec a
        jr z,.pr
        cp 2
        ret nz
        call still              ; waiting for them
        jr nz,.w0
        ld ix,sub_obj
        ld hl,(sp_st+S_LX)
        ld de,(sp_st+S_LY)
        ld bc,500
        call snear
        jr nc,.w0
        ld hl,sp_st+S_W
        inc (hl)
        ld a,(hl)
        cp CH_WAIT
        ret c
        ld a,4
        ld de,sx_cback
        jr .set
.w0:    xor a
        ld (sp_st+S_W),a
        ret
.pr:    call still              ; launching: moved or dived
        ret z
        xor a
        ld (sp_st+S_PH),a
        ld de,sx_cnow0
        ld a,2
        jp say
sink:   call blow
        jr nz,sink
        ret
; Z: on the surface and stopped
still:  ld a,(sub_depth+1)
        cp 6
        jr nc,.n
        ld hl,(sub_spd)
        bit 7,h
        call nz,neg_hl
        ld a,h
        or a
        ret
.n:     or 1
        ret

key:    call enter
        ret z
        ld a,(sp_st+S_PH)
        or a
        ret nz
        ld hl,is_night
        call xc_hl
        jr nc,.no
        call still
        jr nz,.no
        ld hl,(sub_x)
        ld de,(GATE_W+GATE_E)/2
        call dsub
        push hl
        ld hl,(sub_y)
        ld de,NET_Y
        call dsub
        pop de
        call approx_dist
        ld bc,1000
        or a
        sbc hl,bc
        jr c,.no
        ld bc,3000
        sbc hl,bc
        jr nc,.no
        ld a,1
        ld (sp_st+S_PH),a
        ld a,CH_PREP
        ld (sp_st+S_T),a
        ld a,(clk_min)
        ld (sp_st+S_M),a
        ld de,sx_cprep
        ld a,1
        jp post_msg
.no:    ld de,sx_cnow0
        ld a,3
        jp post_msg

obj:    ld a,(sp_st+S_PH)
        cp 4
        ccf
        sbc a,a
        ret
draw    equ hdraw
map:    ld a,(sp_st+S_PH)
        cp 2
        jr c,.h
        ld bc,(sp_st+S_LX)
        ld de,(sp_st+S_LY)
        ld a,2
        call dot
.h:     jp hmap
now:    ld a,(sp_st+S_PH)
        ld de,sx_cnow0
        cp 2
        ret c
        ld de,sx_cnow2
        ret z
        ld de,sx_cnow3
        ret

        INCLUDE "spharb.asm"
        INCLUDE "gen/sp_char.inc"
sx_task equ sx_ctask
