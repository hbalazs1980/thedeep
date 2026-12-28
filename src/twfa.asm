; =====================================================================
;  twfa: loaded from the free part of page zero up over `start` once the game
;  runs (main.asm .datok); page 0/1, twfb.asm is its other half.
;  The wakes of the torpedoes stay in the picture: every buffer remembers one
;  box round them (tw_bx: first row, last row, first byte, last byte; none =
;  255, 0, 255, 0).  Only this is cleared, not whole rows, only when it is time
;  for a new picture of them, and the other buffer gets a copy (Balázs
;  2026-12-29: "Az uj torpedo legyen olyan gyors amennyire csak lehet.
;  Optimalizald maximalisan.").
; =====================================================================
TW_LOOPS equ 4                  ; new wakes every 4 loops at the soonest
; the variables lie on the texts of the start error messages
tw_bx   equ m_nodat             ; 2 buffers x 4
tw_tb   equ tw_bx+8             ; box of one wake (tw_box)
tw_bp   equ tw_tb+4             ; this buffer's box ..
tw_bo   equ tw_bp+2             ; .. and the other's
tw_fl   equ tw_bo+2             ; 1 = draw them (draw_torp_wakes)
tw_c    equ tw_fl+1             ; loops to go
tw_t    equ tw_c+1              ; frame_cnt of the last ones
tw_vb   equ tw_t+1              ; view_brg then
        ASSERT tw_vb+2 <= m_nomem+48

tw_upd: ld hl,tw_bx
        ld de,tw_bx+4
        ld bc,band_tab+2        ; rows drawn in the other buffer
        ld a,(back_buf)
        or a
        jr z,.a
        ex de,hl
        ld c,low band_tab
        ASSERT high band_tab == high (band_tab+2)
.a:     ld (tw_bp),hl
        ld (tw_bo),de
        push bc
        ld de,(band_lo)         ; E, D = first, last row cleared
        ld a,d
        cp VIEW_H
        call nc,tw_none         ; the whole picture
        jr nc,.dr
        ld a,(fog)              ; the rain rubs holes into them, the sight's box
        cp 3                    ; covers them
        jr z,.dr
        ld a,(gs_on)
        or a
        jr nz,.dr
        call tw_ov
        jr nc,.dr
        ld hl,(view_brg)
        ld de,(tw_vb)
        or a
        sbc hl,de
        jr nz,.dr
        ld hl,tw_c
        dec (hl)
        ld a,(hl)
        cp TW_LOOPS-1
        jr z,.sec
        or a
        jr nz,.no
        inc (hl)
        ld a,(frame_cnt)
        ld hl,tw_t
        sub (hl)
.fr:    cp 7                    ; frames (draw_torp_wakes)
        jr c,.no
.dr:    ld a,TW_LOOPS
        ld (tw_c),a
        ld a,(frame_cnt)
        ld (tw_t),a
        ld hl,(view_brg)
        ld (tw_vb),hl
.dr2:   call tw_clr
        call tw_none
        ld a,1
        jr .f
; the other buffer has the new ones: copy them, if nothing was drawn over them
.sec:   pop hl
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,(tw_bo)
        call tw_ov.h
        jr nc,.dr2
        call tw_cpy
.no:    xor a
.f:     ld (tw_fl),a
        pop bc
        ret

draw_torp_wakes:
        ld a,(tw_fl)
        or a
        ret z
        ld hl,tw_upd.fr+1       ; the more of them, the longer they stay
        ld (hl),4
        ld ix,torps
        ld b,MAX_TORP
.lp:    push bc
        ld a,(ix+0)
        or a
        jr z,.n
        ld a,(tw_upd.fr+1)
        add a,3
        ld (tw_upd.fr+1),a
        call tw_wake            ; view2.asm
.n:
        ld de,TP_SIZE
        add ix,de
        pop bc
        djnz .lp
        call tw_nx
        jp tw_np

; a piece of foam (view2.asm tw_wake): colour A in row D, B pixels to the left
; and C to the right of HL.  Not in the band of rows to clear (hl_ymin)
tw_ln:  ld (hl_col),a
        push de
        push hl
        ld a,d
        ld (hl_y),a
        ld a,c
.w2:    add a,1
        ld c,a
        ld a,b
.w1:    add a,0
        ld b,0
        ld d,b
        ld e,a
        push hl
        add hl,bc
        ex (sp),hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
        call hline_cl
        pop hl
        pop de
        ret

; no box in this buffer (AF kept)
tw_none:
        ld hl,(tw_bp)
        ld bc,0x00FF
        ld (hl),c
        inc hl
        ld (hl),b
        inc hl
        ld (hl),c
        inc hl
        ld (hl),b
        ret
; no carry: rows E..D touch this buffer's box
tw_ov:  ld hl,(tw_bp)
.h:     ld a,d
        cp (hl)
        ret c
        inc hl
        ld a,(hl)
        cp e
        ret
; clear this buffer's box
tw_clr: call tw_nx
        ret c
        cp 21
        jp nc,vclear_rows
        ld l,a
        ld h,0
        add hl,de
        srl a
        neg
        add a,10
        ld (.j+1),a
        ld a,c
        di
        ld (vc_sp),sp
        ld bc,ROWB
        ld d,b
        ld e,b
.r:     ld sp,hl
.j:     jr .p
.p:     DUP 10
        push de
        EDUP
        add hl,bc
        dec a
        jr nz,.r
        ld sp,(vc_sp)
        ei
        ret
; box HL into box DE
tw_un:  ld b,2
.l:     ld a,(de)
        cp (hl)
        jr c,.k
        ld a,(hl)
        ld (de),a
.k:     inc hl
        inc de
        ld a,(de)
        cp (hl)
        jr nc,.q
        ld a,(hl)
        ld (de),a
.q:     inc hl
        inc de
        djnz .l
        ret
