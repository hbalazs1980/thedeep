; =====================================================================
;  friendly units: U-class submarines of the 10th Flotilla and Force K
;  (cruiser + destroyer from Malta), radio traffic between them.
;  Page 2 extension.  Ally slots: ALLY_SLOT..MAX_SHIPS-1 of ships.
; =====================================================================
; ally states (ST_SINK = 2 is the common "sinking" state)
AS_WAIT     equ 0           ; sub: patrol line; Force K: in harbour
AS_GO       equ 1           ; sub: shadowing; Force K: at sea toward the convoy
AS_ATTACK   equ 3           ; sub: attacking; Force K: gun action
AS_HOME     equ 4           ; returning to Malta

; radio message codes
RM_CONTACT  equ 1
RM_ATTACK   equ 2
RM_HIT      equ 3
RM_MISS     equ 4
RM_LOST     equ 5
RM_SORTIE   equ 6
RM_ENGAGE   equ 7
RM_DAMAGED  equ 8
RM_STATUS   equ 9

; mission flags: bit 0 return, bits 1-2 friendly submarines, bit 3 Force K
MF_SUBS     equ 0x06
MF_FORCEK   equ 0x08

; ---------------------------------------------------------------------
; the friendly units' logic lives in the subc overlay (src/subc.asm, page 3
; = SEG_VB 0x2800): these stubs run it through zc_hl
allies_init:
        ld hl,al_init3
        jr zc_hl
ally_tick:                      ; IX = friendly ship
        ld hl,al_tick3
; call HL in the subc overlay (page 3 = SEG_VB); registers except AF, HL
; pass through both ways
zc_hl:  ld a,(cur_p3)
        push af
        ld a,SEG_VB
        ld (cur_p3),a
        out (0xB3),a
        call .j
        pop af
        ld (cur_p3),a
        out (0xB3),a
        ret
.j:     jp (hl)
; post_msg from the overlay: it maps the message line (SEG_VA) into page 3,
; so page 3 goes back to the overlay before returning into it
zmsg:   call post_msg
zmap:   ld a,SEG_VB
        ld (cur_p3),a
        out (0xB3),a
        ret

; ---------------------------------------------------------------------
; radio: A = message, IX = sender.  Received only near the surface
; (periscope depth or above); otherwise kept until we come up.
; A = slot -> IX (clobbers B, DE)
slot_ix:
        ld ix,ships
        ld de,SH_SIZE
        or a
        ret z
        ld b,a
.l:     add ix,de
        djnz .l
        ret

radio_msg:
        ld (radio_q),a
        ld (radio_ix),ix
        ; fall through
radio_tick:
        ld a,(radio_q)
        or a
        ret z
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(title_mode)
        or a
        ret nz
        push ix
        ld hl,radio_show        ; code3 (src/radio.asm)
        call yc_hl
        pop ix
        xor a
        ld (radio_q),a
        ret


; ---------------------------------------------------------------------
; radio keys: 1 contact report, 2 attack signal, 3 status request
radio_key:
        ld b,a
        ld a,(sec_cond+1)       ; tower below 50%: radio out
        cp 50
        jr nc,.rok
        ld de,m_radiod
        ld a,2
        jp post_msg
.rok:
        ld a,(sub_depth+1)
        cp 15
        jr c,.ok
        ld de,m_rdeep
        ld a,3
        jp post_msg
.ok:    ld a,b
        dec a
        jr z,.report
        dec a
        jr z,.attack
        ; status: next friendly unit afloat
        ld c,MAX_SHIPS-ALLY_SLOT
.s:     ld a,(stat_i)
        inc a
        cp MAX_SHIPS-ALLY_SLOT
        jr c,.s1
        xor a
.s1:    ld (stat_i),a
        add a,ALLY_SLOT
        call slot_ix
        ld a,(ix+SH_TYPE)
        or a
        jr z,.sn
        ld a,TF_ALLY
        call ty_flag
        jr z,.sn
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.sn
        ld a,RM_STATUS
        jr radio_msg
.sn:    dec c
        jr nz,.s
        ld de,m_rnoal
        ld a,3
        jp post_msg
.report:
        ; a convoy ship seen or heard?
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.r:     ld a,(ix+SH_TYPE)
        or a
        jr z,.rn
        ld a,(ix+SH_SEEN)
        or a
        jr nz,.got
.rn:    add ix,de
        djnz .r
        ld de,m_rnone
        ld a,3
        jp post_msg
.got:   ld hl,(conv_obj+3)
        ld (rep_x),hl
        ld hl,(conv_obj+6)
        ld (rep_y),hl
        ld a,1
        ld (rep_on),a
        ld de,m_rsent
        ld a,1
        jp post_msg
.attack:
        ld a,1
        ld (atk_sig),a
        ld de,m_ratk
        ld a,1
        jp post_msg

al_hits:    db 0
al_f:       db 0
al_d:       dw 0
al_p:       dw 0
fk_eng:     db 0
fk_out:     db 0
fk_x:       dw 0
fk_y:       dw 0
