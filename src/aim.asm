; =====================================================================
;  Aiming aid (code3; SETTINGS: AIMING AID, aid_aim).  A simplified
;  torpedo director: for the visible enemy ship nearest to the middle of
;  the periscope / bridge view (within 5 km) it marks, with a small
;  triangle above the horizon, where to aim so that a 45-knot Mk VIII
;  meets the target:  sin(lead) = Vt / 45 * sin(course - bearing).
;  On normal and hard difficulty the estimate of the enemy's speed is a
;  little off (a fixed error per ship), as it was with real estimates.
;  Called from view_overlay (view2.asm) through yc_hl.
; =====================================================================
AIM_Y       equ HORIZON-15      ; top row of the triangle

aim_draw:
        call gun_draw           ; gun.asm: deck gun / Lewis gun from the bridge
        ld a,(aid_aim)
        or a
        ret z
        ld a,(title_mode)
        or a
        ret nz
        ld a,(cur_shape)
        cp 2                    ; VS_BINO: no mark in the binoculars
        ret z
        ld a,0xFF
        ld (aim_best),a
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_SEEN)       ; 1 = in sight
        dec a
        jr nz,.n
        ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.n
        ld a,TF_ALLY
        call ty_flag
        jr nz,.n
        ld a,(ix+SH_DIST+1)
        cp 5000/256+1
        jr nc,.n
        ld a,(ix+SH_BRG+1)
        ld hl,view_brg+1
        sub (hl)
        jp p,.p
        neg
.p:     cp 21                   ; within ~28 degrees of the view centre
        jr nc,.n
        ld hl,aim_best
        cp (hl)
        jr nc,.n
        ld (hl),a
        ld (aim_ix),ix
.n:     pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ld a,(aim_best)
        inc a
        ret z
        ld ix,(aim_ix)
        ; lead (1/65536 turns) = Vt * sin(course - bearing) * 117 / 64
        ld a,(ix+SH_BRG+1)
        ld b,a
        ld a,(ix+SH_HEAD)
        sub b
        call sin_a
        ld (aim_sg),a
        bit 7,a
        jr z,.ps
        neg
.ps:    ld e,a
        ld d,0
        ld a,(ix+SH_SPD+1)      ; knots
        call mul16x8
        ex de,hl
        ld a,117
        call mul16x8            ; C:HL
        ld b,6
.sh:    srl c
        rr h
        rr l
        djnz .sh
        ld a,(aim_sg)
        bit 7,a
        jr z,.pos
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
.pos:   ; estimate error: (-1..2) x difficulty x 0.7 degrees, fixed per ship
        ld a,ixl
        rrca
        rrca
        rrca
        xor ixl
        and 3
        dec a
        ld e,a
        ld a,(difficulty)
        or a
        jr z,.ne
        ld b,a
        ld a,e
.em:    add a,a
        djnz .em
        sra a                   ; normal: x1, hard: x2
        ld d,a
        ld e,0
        sra d
        rr e                    ; DE = err * 128 (0.7 degrees)
        add hl,de
.ne:    ld e,(ix+SH_BRG)
        ld d,(ix+SH_BRG+1)
        add hl,de               ; aim bearing
        ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.z
        ld b,3
.z:     sra h
        rr l
        djnz .z
        ld de,160
        add hl,de               ; x
        bit 7,h
        ret nz
        ld de,4
        or a
        sbc hl,de
        ret c
        ld (aim_x),hl           ; x - 4
        ld de,312
        or a
        sbc hl,de
        ret nc
        ; triangle pointing down: 9, 7, 5, 3, 1 pixels wide
        ld bc,AIM_Y*256+9
.tr:    push bc
        ld hl,(aim_x)
        ex de,hl
        ld l,c
        ld h,0
        add hl,de
        ld a,3
        call hline
        ld hl,(aim_x)
        inc hl
        ld (aim_x),hl
        pop bc
        inc b
        dec c
        dec c
        jp p,.tr
        ret
aim_best:   db 0
aim_ix:     dw 0
aim_sg:     db 0
aim_x:      dw 0

; (view.asm helper, here after the tables ALIGN: page 0/1 code room)
; A = time-of-day palette index -> HL = its row (identical rows are stored
; once: gen.py pal_map / uw_map, 2026-12-18)
pal_ptr:
        ld hl,pal_map
        ld bc,pal_tod
        ld de,PAL_STRIDE
pal_row:                        ; HL = map, A = index, DE = row size, BC = rows
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld l,(hl)
        ld h,0
        push bc
        call mul_hl_de
        pop de
        add hl,de
        ret


; ---------------------------------------------------------------------
; sea swell + pitching (2026-12-18, after the PC port).  wv_apply runs
; before every swap of the periscope / bridge / binocular view and writes
; the back buffer's LPT view entries: LD1 shifted by wv_d lines (the boat
; pitches in a seaway: sea_state 1..3) and each line's palette from pal_buf
; with colour 0 of swell-crest rows lightened (all sea states; crests roll
; towards us, closer together with distance).  While wv_on, isr_palette
; leaves the view entries alone (this copies pal_buf every frame instead);
; wv_off (outside view, radar, hydrophone, title) puts plain entries back.
WV_R0       equ 30                  ; first sea row (below HORIZON+1) with crests
wv_tab:     db 2,250,243,237,231,225,219,214,209,204,199,195,190,186,182,179   ; 8760/(r+4)
            db 175,172,168,165,162,159,156,154,151,148,146,144,141,139,137,135
            db 133,131,129,127,125,123,122,120,118
wv_amp:     db 0,0,0,4              ; pitch lines by sea state (gale only: cost)
wv_wid:     db 0,1,2,3              ; crest rows (phase 0..n-1 of 32)
wv_set:     db 7,9,12,14            ; swell back up to this phase
wv_se:      db 0
wv_sw:      db 0
wv_on:      db 0
wv_dirty:   db 3                    ; LPT A / B needs a full pass (bits 0 / 1)
wv_ld:      db 0x80,0x80            ; pitch last written into LPT A / B
wv_lph:     db 0xFF,0xFF            ; swell phase last written into LPT A / B
wv_fl:      db 0
wv_d:       db 0
wv_ph:      db 0
wv_w:       db 0
wv_col:     db 0

wv_ext: call wv_off
        jp render_ext
wv_off: ld a,(wv_on)
        or a
        ret z
        xor a
        ld (wv_on),a
        jp set_shape                ; plain LD1 in both LPTs, palettes again

wv_apply:
        ld a,(sky_on)               ; SETTINGS sky drawing off: no swell either (speed)
        or a
        jr z,wv_off
        ld a,(view_mode)
        ld hl,title_mode
        or (hl)
        jr nz,wv_off
        ld a,(wv_on)
        or a
        jr nz,.on
        inc a
        ld (wv_on),a
        ld a,3
        ld (wv_dirty),a
.on:    ld a,(sea_state)
        ld e,a
        ld d,0
        ld hl,wv_wid
        add hl,de
        ld a,(hl)
        ld (wv_w),a
        ld hl,wv_set
        add hl,de
        ld a,(hl)
        ld (wv_se),a
        ld hl,wv_amp
        add hl,de
        ld b,(hl)                   ; B = pitch amplitude
        push bc                     ; colours of this palette (gen.py wv_pal)
        ld a,(flash_t)
        or a
        ld a,(pal_idx)
        jr z,.cf
        ld a,0xFF
.cf:    ld l,a
        inc a
        jr nz,.cp
        ld (wv_w),a                 ; flash / no daylight palette: no swell
        ld (wv_se),a
.cp:    ld h,0
        add hl,hl
        ld de,wv_pal
        add hl,de
        ld a,(hl)
        ld (wv_sw),a
        inc hl
        ld a,(hl)
        ld (wv_col),a
        pop bc
        ld a,(sea_state)            ; swell speed: calm slower
        cp 2
        ld a,(frame_cnt)
        jr nc,.f2
        rrca
.f2:    rrca
        rrca
        and 31
        ld (wv_ph),a
        ld a,(frame_cnt)            ; pitch = amp * sin(frame * 2) / 128, new
        and 0xF0                    ; every 16 frames (each change = full passes)
        add a,a
        ld l,a
        ld h,tbl_sin>>8
        ld e,(hl)
        ld a,e
        rla
        sbc a,a
        ld d,a
        ld hl,0
        inc b
        jr .m1
.m:     add hl,de
.m1:    djnz .m
        add hl,hl
        ld a,h
        ld (wv_d),a
        ; full pass (LD1 + all colours) after a palette change or a new
        ; pitch for this LPT, else only colour 0 of the swell rows
        ld a,(pal_req)              ; isr_palette leaves it set while wv_on
        or a
        jr z,.nq
        xor a
        ld (pal_req),a
        ld a,3
        ld (wv_dirty),a
.nq:    ld a,(back_buf)
        ld e,a
        ld d,0
        ld hl,wv_ld
        add hl,de
        inc a                       ; bit of this LPT: 1 (A) / 2 (B)
        ld b,a
        ld a,(wv_dirty)
        and b
        ld c,a
        ld a,(wv_d)
        cp (hl)
        ld (hl),a
        ld a,1
        jr nz,.fu
        inc hl                      ; same pitch: has the swell moved on
        inc hl                      ; since this LPT was written? (wv_lph)
        ld a,(wv_ph)
        cp (hl)
        ld (hl),a
        ld a,c
        jr nz,.fu
        or a
        ret z                       ; nothing to do for this LPT
.fu:    ld (wv_fl),a                ; nonzero: full pass
        ld a,b
        cpl
        ld hl,wv_dirty
        and (hl)
        ld (hl),a
        ; the back buffer's LPT (mapped at page 3 by map_back)
        ld a,(back_buf)
        or a
        ld c,0
        jr z,.c0
        ld c,0x80
.c0:    ld ix,WIN+(LPT_E_VIEW&0x3FFF)
        ld a,(wv_d)
        neg
        ld e,a                      ; E = picture row of this entry (signed)
        ld b,LPT_NVIEW
        ld a,(wv_fl)                ; quick pass: start at the first swell row
        or a
        jr nz,.lp
        ld a,HORIZON+1+WV_R0
        sub e                       ; its entry (rows 87 + d: always 82..92)
        ld l,a
        add a,e
        ld e,a
        ld a,b
        sub l
        ld b,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        push de
        ex de,hl
        add ix,de
        pop de
.lp:    ld a,e
        inc e
        bit 7,a
        jr z,.p
        xor a
.p:     cp VIEW_H
        jr c,.r
        ld a,VIEW_H-1
.r:     ld d,a                      ; D = row
        ld a,(wv_fl)
        or a
        jr nz,.full
        ld a,d                      ; quick: swell rows only, colour 0
        cp HORIZON+1+WV_R0
        jr c,.nx
        call .pal
        call .cr
        ld (ix+8),a
        jr .nx
.full:  push de
        ld l,d                      ; LD1 = (LM - LM0) * 2 + row * 80
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(ix+2)
        sub LPT_LM0
        add a,a
        add a,e
        ld (ix+4),a
        ld a,d
        adc a,0
        and 0x3F
        or c
        ld (ix+5),a
        pop de
        call .pal
        call .cr
        ld (ix+8),a
        inc hl
        ld a,(hl)
        ld (ix+9),a
        inc hl
        ld a,(hl)
        ld (ix+10),a
        inc hl
        ld a,(hl)
        ld (ix+11),a
.nx:    push de
        ld de,16
        add ix,de
        pop de
        dec b
        jp nz,.lp
        ret
.pal:   ld a,d                      ; HL = palette of row D's band
        and 0xFC
        ld l,a
        ld h,0
        push de
        ld de,pal_buf
        add hl,de
        pop de
        ret
.cr:    ld a,d                      ; A = colour 0 of row D (HL = its palette)
        sub HORIZON+1+WV_R0
        jr c,.wn
        push hl
        push de
        ld l,a
        ld h,0
        ld de,wv_tab
        add hl,de
        ld a,(wv_ph)
        add a,(hl)
        and 31                      ; swell phase of this row
        pop de
        pop hl
        push bc
        ld b,a
        ld a,(wv_w)
        cp b
        jr c,.ws
        jr z,.ws
        ld a,(wv_col)               ; front of the swell: crest colour
        jr .wp
.ws:    ld a,(wv_se)
        cp b
        jr c,.wo
        jr z,.wo
        ld a,(wv_sw)                ; back of the swell: a step lighter
        jr .wp
.wo:    ld a,(hl)
.wp:    pop bc
        ret
.wn:    ld a,(hl)
        ret

; render_ship waterline: A = H/8 -> A + HORIZON+1, rising and falling in
; rough seas by the ship's size (sea_state 2: up to +-2 lines, gale +-4),
; each ship in its own phase
wv_bob: ld c,a                      ; C = H/8
        add a,HORIZON+1
        ld b,a                      ; B = still-water waterline
        ld a,(sea_state)
        sub 2
        ld a,b
        ret c
        ld a,c                      ; amplitude = H/8 (gale) or H/16, max 4 / 2
        jr nz,.g
        srl a
        cp 2
        jr c,.a
        ld a,2
        jr .a
.g:     cp 4
        jr c,.a
        ld a,4
.a:     or a
        ld c,a                      ; C = amplitude
        ld a,b
        ret z
        push bc
        push de
        push hl
        ld a,ixl
        add a,a
        add a,a
        ld l,a
        ld a,(frame_cnt)
        ld h,a
        add a,a
        add a,h
        add a,l
        ld l,a
        ld h,tbl_sin>>8
        ld e,(hl)
        ld a,e
        rla
        sbc a,a
        ld d,a
        ld hl,0
        ld b,c
.m:     add hl,de
        djnz .m
        add hl,hl
        ld a,h
        pop hl
        pop de
        pop bc
        add a,b
        ret

; land.asm ship_lights: the water column of a torpedo hit / gun flash, drawn
; like fill_box (B = top row, C = rows, DE = x0 of the old 5 px box) but
; shaped (2026-12-18, after the PC port): a spray head at the top, a slim
; stem, a wide foam foot on the water; twice as wide on a big (near) ship
wc_hw:  db 3,4,3,2,2,2,2,3              ; half widths, top to foot (8 parts)
wc_acc: db 0
wc_t:   db 0
wc_n:   db 0
wcol:   ld a,c
        or a
        ret z
        ld (wc_n),a
        inc de
        inc de                          ; DE = centre
        xor a
        ld (wc_acc),a
        ld (wc_t),a
.row:   push bc
        push de
        ld a,(wc_t)
        ld hl,wc_hw
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld c,(hl)                       ; C = half width
        ld a,(wc_t)
        cp 2
        jr nc,.nj
        call rnd                        ; ragged spray
        and 1
        add a,c
        ld c,a
.nj:    pop de
        pop hl                          ; L = rows left
        push hl
        push de
        dec l
        jr nz,.nf
        inc c                           ; foot row: foam
        inc c
.nf:    ld a,(rs_h)
        cp 24
        jr c,.sm
        sla c
.sm:    ld l,c                          ; HL = centre + hw + 1, DE = centre - hw
        ld h,0
        push hl
        add hl,de
        inc hl
        ex (sp),hl
        ex de,hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
        ld a,3
        call hline
        pop de
        pop bc
        ld a,(wc_acc)                   ; part = row * 8 / rows
        add a,8
.ac:    ld hl,wc_n
        cp (hl)
        jr c,.an
        sub (hl)
        ld hl,wc_t
        inc (hl)
        jr .ac
.an:    ld (wc_acc),a
        inc b
        dec c
        jr nz,.row
        ret
