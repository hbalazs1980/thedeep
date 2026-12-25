; =====================================================================
;  Special operations 1 and 3: photographs through the periscope (spcom.asm):
;  of a convoy on its route, or (SP_HARBOUR) of the ships in the harbour.  A ship counts
;  once; an attack before the work is done fails the mission.
; =====================================================================
  IFDEF SP_HARBOUR
SP_GOAL equ 4
SP_GATE equ 0
  ELSE
SP_GOAL equ 3
  ENDIF
SL_X    equ 52000
SL_Y    equ 30000
SL_H    equ 192
PH_X1   equ 1000                ; as far as a picture is good, and at X4
PH_X4   equ 3000
PH_MID  equ 728                 ; 4 degrees from the middle of the view
        INCLUDE "spcom.asm"

sec:
  IFDEF SP_HARBOUR
        call harb
  ELSE
        call lane
  ENDIF
        ld a,(mis_state)
        ld hl,mis_result
        or (hl)
        ret nz
        ld a,(conv_alert)
        or a
        ret z
        ld (hl),2
        ret

key:    call enter
        ret z
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld hl,is_night
        call xc_hl
        ld de,sx_pdark
        jp c,.no
        ; the nearest merchant in the middle of the view
        ld iy,0
        ld bc,0x0501            ; C = her bit
        ld hl,0xFFFF
        ld (.d),hl
        ld ix,ships
.s:     push bc
        ld a,(ix+SH_TYPE)
        dec a
        cp T_TANKER
        jr nc,.n
        ld a,(ix+SH_SEEN)
        dec a
        jr nz,.n
        ld l,(ix+SH_BRG)
        ld h,(ix+SH_BRG+1)
        ld de,(view_brg)
        ld bc,PH_MID
        or a
        sbc hl,de
        ld de,0
        bit 7,h
        call nz,neg_hl
        sbc hl,bc
        jr nc,.n
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,(.d)
        or a
        sbc hl,de
        jr nc,.n
        add hl,de
        ld (.d),hl
        push ix
        pop iy
        pop bc
        push bc
        ld a,c
        ld (.b),a
.n:     pop bc
        rlc c
        ld de,SH_SIZE
        add ix,de
        djnz .s
        ld hl,(.d)
        ld a,h
        inc a
        ld de,sx_pnone
        jr z,.no
        ld bc,PH_X1
        ld a,(zoom)
        or a
        jr z,.z
        ld bc,PH_X4
.z:     sbc hl,bc
        ld de,sx_pfar
        jr nc,.no
        ld a,(iy+SH_HEAD)
        sub (iy+SH_BRG+1)
        call sin_a
        or a
        jp p,.p
        neg
.p:     cp 64                   ; 30 degrees off her bow or stern
        ld de,sx_pang
        jr c,.no
        ld hl,sp_st+S_MSK
        ld a,(.b)
        ld c,a
        and (hl)
        ld de,sx_pold
        jr nz,.no
        ld a,c
        or (hl)
        ld (hl),a
        ld hl,sp_st+S_HIT
        inc (hl)
        ld a,FX_BEEP
        ld b,PAN_C
        call snd_play
        ld de,sx_pgood
        ld a,1
        jp sayn
.no:    ld a,3
        jp post_msg
.d:     dw 0
.b:     db 0

obj:    ld a,(sp_st+S_HIT)
        cp SP_GOAL
        ccf
        sbc a,a
        ret
now:    ld de,sx_pnow
        ret

  IFDEF SP_HARBOUR
draw    equ hdraw
map     equ hmap
        INCLUDE "spharb.asm"
        INCLUDE "gen/sp_photh.inc"
  ELSE
draw:   ret
map     equ lmap
        INCLUDE "splane.asm"
        INCLUDE "gen/sp_photo.inc"
  ENDIF
sx_task equ sx_ptask
