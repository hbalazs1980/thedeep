; =====================================================================
;  Special operation 6: into the harbour through the gate of the net and out
;  again (spcom.asm).
; =====================================================================
SP_GOAL equ 2
SP_GATE equ 1
        INCLUDE "spcom.asm"

sec:    call harb
        ld a,(kills+T_FREIGHTER)
        ld hl,kills+T_TANKER
        add a,(hl)
        ld (sp_st+S_HIT),a
key:
        ret
obj:    ld a,(sp_st+S_HIT)
        cp SP_GOAL
        ccf
        sbc a,a
        ret
draw    equ hdraw
map     equ hmap
now:    ld a,(sp_st+S_IN)
        or a
        ld de,sx_rnow1
        ret z
        ld de,sx_rnow2
        ret

        INCLUDE "spharb.asm"
        INCLUDE "gen/sp_raid.inc"
sx_task equ sx_rtask
