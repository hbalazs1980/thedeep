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
        call zc_hl
        ld hl,es_init           ; and the Italian submarines (subd.asm)
        jr zc_hl
esub_tick:                      ; IX = Italian submarine (subd.asm)
        ld hl,es_tick3
        jr zc_hl
ally_tick:                      ; IX = friendly ship
        ld hl,al_tick3
; call HL in the subc overlay (page 3 = SEG_VB); registers except AF, HL
; pass through both ways
zc_hl:  ld a,SEG_VB
zc_go:  ld (.t+1),a
        ld a,(cur_p3)
        push af
.t:     ld a,SEG_VB
        ld (cur_p3),a
        out (0xB3),a
        call .j
        pop af
        ld (cur_p3),a
        out (0xB3),a
        ret
.j:     jp (hl)
; the same with the subr overlay (page 3 = SEG_VA; ally_tick above falls
; into zc_hl, so this one stays after it)
zq_hl:  ld a,SEG_VA
        jr zc_go
; IX = ship: NZ if it is a submerged enemy submarine (A only)
es_sub: ld a,(ix+SH_TYPE)
        cp T_ESUB
        jr nz,.no
        ld a,(ix+SH_LOST)
        or a
        ret
.no:    xor a
        ret
; NZ if a submerged enemy submarine nobody hears (hidden on charts / hydrophone)
es_hid: call es_sub
        ret z
        ld a,(ix+SH_SEEN)
        or a
        jr z,.h
        xor a
        ret
.h:     inc a
        ret

; SPACE released: the radar transmitter in its view, else a torpedo salvo of
; salvo_n+1 torpedoes fanned 1 byte-unit (1.4 deg) apart round the aim
sv_fire:
        ld a,(gs_lk)            ; just left the sight: no reflex torpedo
        or a
        ret nz
        ld a,(ext_view)
        and 2
        jp nz,sp_fire
        ld a,(salvo_n)
        or a
        jp z,fire_torpedo
        ld b,a
        inc b                   ; B = torpedoes
        srl a
        neg                     ; first offset -((n-1)/2), then +1 each
        ld hl,(view_brg)
        push hl
        ld hl,(sub_head)
        push hl
        call .add
.l:     push bc
        call fire_torpedo
        pop bc
        ld a,1
        call .add
        djnz .l
        pop hl
        ld (sub_head),hl
        pop hl
        ld (view_brg),hl
        ret
.add:   ld c,a
        ld hl,view_brg+1
        add a,(hl)
        ld (hl),a
        ld hl,sub_head+1
        ld a,c
        add a,(hl)
        ld (hl),a
        ret

; overlay messages (subd.asm): runs in code2 with page 3 = SEG_VB
; DE = text (Hungarian block), A = colour, C = digit for '#', HL = number for '$'
xmsg:   push af
        ld a,(lang)
        or a
        jr z,.h
        push hl
        ld hl,x_en-x_salvo
        add hl,de
        ex de,hl
        pop hl
.h:     ld (xm_n),hl
        ld hl,tut_buf
.l:     ld a,(de)
        inc de
        cp '$'
        jr z,.n3
        cp '#'
        jr nz,.c
        ld a,c
        add a,'0'
.c:     ld (hl),a
        inc hl
        or a
        jr nz,.l
        pop af
        ld de,tut_buf
        jr zmsg
.n3:    push de
        push bc
        ex de,hl
        ld hl,(xm_n)
        ld bc,-100
        call .dg
        ld bc,-10
        call .dg
        ld a,l
        add a,'0'
        ld (de),a
        inc de
        ex de,hl
        pop bc
        pop de
        jr .l
.dg:    ld a,'0'-1
.d1:    inc a
        add hl,bc
        jr c,.d1
        sbc hl,bc
        ld (de),a
        inc de
        ret
xm_n:   dw 0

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
radio_key:                      ; A = 1 report, 2 attack, 3 status, 4 reply (7)
        ld hl,rk_key            ; code3 (src/radio.asm) since 2026-12-17
        jp yc_hl

al_hits:    db 0
al_f:       db 0
al_d:       dw 0
al_p:       dw 0
fk_eng:     db 0
fk_out:     db 0
fk_x:       dw 0
fk_y:       dw 0
