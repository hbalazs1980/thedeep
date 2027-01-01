; =====================================================================
;  view shapes (periscope / bridge / binoculars), outside view,
;  full-screen chart with compass rose   (page 2 extension)
; =====================================================================
VS_PERI     equ 0
VS_RECT     equ 1
VS_BINO     equ 2

; choose the eyepiece shape for the current situation
view_shape_check:
        ld b,VS_RECT
        ld a,(ext_view)
        or a
        jr nz,.set
        ld b,VS_PERI
        ld a,(view_mode)
        or a
        jr nz,.set
        ld a,(sub_depth+1)
        cp 6
        jr c,.surf
        xor a
        ld (bino),a
        jr .set
.surf:  ld b,VS_RECT
        ld a,(bino)
        or a
        jr z,.set
        ld b,VS_BINO
.set:   ld a,(cur_shape)
        cp b
        ret z
        ld a,b
        ld (cur_shape),a
; rewrite margins and LD1 of the 128 view entries in both LPTs
set_shape:
        MAPSEG SEG_VB
        ld c,0x80
        call .one
        MAPSEG SEG_VA
        ld c,0
        call .one
        ld a,2
        ld (force_full),a
        ld a,1
        ld (need_pal),a
        ret
.one:   ld ix,WIN+(LPT_E_VIEW&0x3FFF)+2
        ld hl,0                 ; y*80
        ld iy,lpt_vplm
        ld a,(cur_shape)
        cp VS_BINO
        jr nz,.t
        ld iy,bino_lm
.t:     ld b,LPT_NVIEW
.lp:    ld a,(cur_shape)
        cp VS_RECT
        ld a,LPT_LM0
        jr z,.r
        ld a,(iy+0)
.r:     ld (ix+0),a
        ld d,a
        ld a,2*LPT_LM0+40
        sub d
        ld (ix+1),a
        ld a,d
        sub LPT_LM0
        add a,a
        add a,l
        ld (ix+2),a
        ld a,h
        adc a,0
        or c
        ld (ix+3),a
        ld de,80
        add hl,de
        ld de,16
        add ix,de
        inc iy
        djnz .lp
        ret

; drawn over the periscope / bridge picture
view_overlay:
        call gun_draw           ; gund.asm: deck gun / Lewis gun from the bridge
        call aim_draw           ; aim.asm (page 0/1): aiming aid mark, gun
        ld hl,mx_draw           ; mex.asm: coast targets, torpedo director
        call mx_go
        jr nc,.nt
        ld hl,td_rec3           ; a shot with the director (extp.asm)
        ld a,SEG_PN
        call zc_go
.nt:
        ld a,(cur_shape)
        cp VS_RECT
        jr z,bridge_front
        cp VS_BINO
        ret nz
        ; binoculars: dark notch between the two eyepieces
        ; in colour 1 (hulls), made fully black in the notch's 11 rows (3 bands).
        ; Colour 3 was black there: the upper half of the bearing below it too
        ; (Balázs 2026-12-31 "felül feketék a számok"), and the stars beside it
        ld a,(pal_buf+1)
        or a
        jr z,.pk
        ld hl,pal_buf+1
        ld b,3
        call pal_blk
        ld hl,pal_buf+29*4+1
        ld b,3
        call pal_blk
        ld a,1
        ld (pal_req),a
.pk:    ld hl,bino_notch       ; top rows (0-terminated), mirrored below
        ld b,0
.nl:    ld a,(hl)
        or a
        ret z
        push hl
        push bc
        push af
        call .row
        pop af
        pop bc
        push bc
        ld c,a
        ld a,VIEW_H-1
        sub b
        ld b,a
        ld a,c
        call .row
        pop bc
        pop hl
        inc hl
        inc b
        jr .nl
.row:   add a,a
        add a,a
        add a,a                 ; half width in pixels
        ld e,a
        ld d,0
        ld hl,160
        push hl
        add hl,de
        ex (sp),hl
        or a
        sbc hl,de
        ex de,hl
        pop hl
        ld a,1
        jp hline

; bridge: the front of the bridge screen at the bottom of the picture
bridge_front:
        ld a,(ext_view)
        or a
        ret nz
        ; still there from the last frame in this buffer (nothing cleared or
        ; drew over it): skip the 640-byte fill
        ld a,(hl_ymax)
        cp 120
        jr nc,.draw
        ld a,(WIN+120*ROWB+3)
        cp 0x0F
        jr nz,.draw
        ld a,(WIN+120*ROWB+70)
        cp 0x0F
        jr nz,.draw
        ld hl,WIN+121*ROWB+40
        ld de,2*ROWB
        ld b,4
.ck:    ld a,(hl)
        cp 0xF0
        jr nz,.draw
        add hl,de
        djnz .ck
        ret
.draw:
        ld b,121
        ld c,7
        ld a,0xF0               ; colour 1 (darkest)
        call vfill_rows
        ld b,120
        ld c,1
        ld a,0x0F               ; colour 2 rim
        jp vfill_rows

draw_hydro:
        ld a,(back_buf)
        ld hl,lbl_sh
        or a
        jr z,.hb0
        ld hl,lbl_sh+40
.hb0:   ld (lbl_ptr),hl
        ld a,1
        ld (lbl_on),a
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,12
        ld c,4
        call at_rowcol
        ld de,s_hydro
        call pstr
        ld b,12
        ld c,24
        call at_rowcol
        ld de,s_depth
        call pstr
        call pr_dep
        ld de,s_m
        call pstr
        xor a
        ld (lbl_on),a
        ; the dock's distance and bearing as on the bridge (Balázs 2026-12-28 "A
        ; hidrofon nézetben is lássuk"): two loops of 32, once in each buffer
        ld a,(loop_cnt)
        and 30
        jr nz,.ndk
        ld a,(aid_map)
        or a
        ld hl,port_lbl.mk
        ld de,0
        call nz,yc_hl
.ndk:
        ; baseline + ticks: when the picture was cleared, else every 8th
        ; loop (a bubble may have left a hole)
        ld a,(WIN+105*ROWB)
        or a
        jr z,.btk
        ld a,(loop_cnt)
        and 6
        jr nz,.nbt
.btk:
        ld b,104
        ld de,0
        ld hl,320
        ld a,2
        call hline
        ld de,0
.tk:    push de
        ld b,105
        ld c,4
        ld l,2
        ld a,2
        call vfill
        pop de
        ld hl,40
        add hl,de
        ex de,hl
        ld hl,320
        or a
        sbc hl,de
        jr nz,.tk
.nbt:
        ; contacts: this picture's list in dat_buf (coast.asm's cache there is
        ; off now): count, then bar top, bearing off the bow, colour each
        ld a,SEG_PN
        ld hl,hy_list           ; (extp.asm)
        call zc_go
        call hy_upd
        ; own noise on the baseline (Balazs: no rising bubbles): 8 thin
        ; random spikes, 1..kn+3 rows; the faster we go, the taller the grass
        ; (own generator: the game's rnd sequence is not touched)
        ld b,8                  ; (hy_upd has set .kn)
.gl:    push bc
        call .grnd
        and 15
.kn:    cp 3
        jr c,.bh
        and 1
.bh:    inc a
        ld c,a                  ; height
        ld a,104
        sub c
        ld b,a                  ; top row
        call .grnd
        ld e,a
        ld d,0
        ld hl,32
        add hl,de
        ex de,hl
        ld l,1
        ld a,3
        call vfill
        pop bc
        djnz .gl
        ret
.grnd:  push bc
        ld a,(.gs)              ; x = (x*5+1) xor R
        ld c,a
        add a,a
        add a,a
        add a,c
        inc a
        ld c,a
        ld a,r
        xor c
        ld (.gs),a
        pop bc
        ret
.gs:    db 0

; The bars of the hydrophone, only the rows that differ from what this buffer
; holds (BUILD 307; all of them were cleared and drawn again until then): a bar
; that only got longer or shorter changes the rows between its old and new top;
; when one moved, came or went, all rows are done again.  The lowest rows, with
; the spikes of our own noise and the centre mark, always.
; Record per buffer: first of the lowest rows, count, bars (top, bearing, colour); in
; the ships' scale table (not used here, made anew after .full in view.asm)
hy_upd:
        ld hl,scl_tab
        ld a,(back_buf)
        or a
        jr z,.b0
        ld l,low (scl_tab+50)
.b0:    ld a,(hy_ok)            ; the last picture is still there?
        or a
        jr nz,.ok
        ld (hl),104             ; (view.asm has cleared it, hl_ymin = 20 below)
        inc hl
        ld (hl),a
        dec hl
        ; the lowest rows: 8, or as high as the spikes can be
.ok:    ld a,(sub_spd+1)
        or a
        jp p,.sp
        neg
.sp:    add a,3
        ld (draw_hydro.kn+1),a
        ld b,a
        ld a,104
        sub b
        cp 96
        jr c,.s1
        ld a,96
.s1:    ld b,(hl)
        ld (hl),a
        inc hl
        ld (.ob+1),hl
        cp b
        jr c,.s2
        ld a,b
.s2:    ld (.st+1),a
        ; did any bar move, come or go?
        ld de,dat_buf
        ld a,(de)
        cp (hl)
        jr nz,.mov
        or a
        jp z,.low
        ld b,a
.p1:    inc hl
        inc de
        inc hl
        inc de
        ld a,(de)
        cp (hl)
        jr nz,.mov
        inc hl
        inc de
        ld a,(de)
        cp (hl)
        jr nz,.mov
        djnz .p1
        ld iy,dat_buf+1         ; no: rows between old and new tops
        ld hl,(.ob+1)
        ld b,(hl)
        inc hl
.d1:    push bc
        ld b,(iy+0)
        ld c,(hl)
        ld a,b
        cp c
        jr c,.d2
        ld b,c
        ld c,a
.d2:    ld a,(.st+1)
        cp c
        jr nc,.d3
        ld c,a
.d3:    push hl
        push iy
        ; another bar within 2 pixels of it? (they share pixels then)
        push bc
        ld hl,dat_buf
        ld b,(hl)
        ld c,0
.o1:    inc hl
        inc hl
        ld a,(iy+1)
        sub (hl)
        add a,2
        cp 5
        jr nc,.o2
        inc c
.o2:    inc hl
        djnz .o1
        dec c                   ; (itself)
        pop bc
        jr z,.own
        call .rd
        jr .d4
.own:   ld a,c                  ; no: only its own pixels, on or off
        sub b
        jr c,.d4
        jr z,.d4
        ld c,a
        call hy_x
        ld a,(iy+0)
        cp b
        ld a,(iy+2)
        jr z,.o3
        xor a
.o3:    call vfill
.d4:
        pop iy
        pop hl
        ld bc,3
        add hl,bc
        add iy,bc
        pop bc
        djnz .d1
        jr .low
.mov:   ld c,104                ; yes: from the highest top of both on
        ld hl,dat_buf
        call hy_mi
        ld hl,(.ob+1)
        call hy_mi
        ld b,c
        ld a,(.st+1)
        ld c,a
        call .rd
.low:
.st:    ld b,0
        ld c,104
        call .rd
.ob:    ld de,0
        ld hl,dat_buf
        ld bc,49
        ldir
        ld a,20
        ld (hl_ymin),a
        ret
; rows B..C-1 again
.rd:    ld a,c
        sub b
        ret c
        ret z
        push bc
        ld c,a
        call vclear_rows
        pop bc
        ld a,c
        cp 104
        jr nz,.r0
        push bc
        ld bc,96*256+16         ; the centre mark, behind the bars
        ld de,159
        ld l,2
        ld a,3
        call vfill
        pop bc
.r0:    ld iy,dat_buf+1
        ld a,(iy-1)
        or a
        ret z
        ld h,a
.r1:    push hl
        push bc
        ld a,(iy+0)             ; from the lower of B and her top
        cp b
        jr c,.r2
        ld b,a
.r2:    ld a,c
        sub b
        jr c,.r3
        jr z,.r3
        ld c,a
        call hy_x
        ld a,(iy+2)
        call vfill
.r3:    pop bc
        pop hl
        ld de,3
        add iy,de
        dec h
        jr nz,.r1
        ret
hy_ok:  db 0


; ---------------------------------------------------------------------
; the bubble wake of torpedo IX (Balázs 2026-12-29); subt.asm finds where it lies
; on the water, here ragged pieces of foam are drawn along it
tw_wake:
        xor a
        ld (tw_n),a
        ld hl,tw_geo
        call zq_hl
        ld a,(tw_n)
        or a
        ret z
        ld b,a
.y:     ld d,0
        ld e,0
.x:     ld hl,0                 ; x (13.3)
.st:    push bc
        push de
        push hl
.r:     ld a,0                  ; C = chance
        ld c,a
        rlca
        rlca
        add a,c
        inc a
        ld (.r+1),a
        ld c,a
.a:     ld hl,0                 ; its age by its share of the wake ..
        push de
.ai:    ld de,0
        ld a,h
        add hl,de
        ld (.a+1),hl
        pop de
        ld h,a
        bit 0,b                 ; (age and width for every other piece)
        jr nz,.old
        push bc
        ld a,d                  ; .. or by its distance from the torpedo, whichever
        call tw_dist            ; is more: 0..108 = TW_LEN
        pop bc
.dh:    sub 0
        jr nc,.ab
        neg
.ab:    add a,a
        add a,a
.z4:    nop
        nop
        cp h
        jr nc,.am
        ld a,h
.am:    ld (.g+1),a
        push bc
        push de
        add a,16                ; half its width: it spreads with its age ("egyre
        ld e,a                  ; jobban szelesedjenek (valosaghuen) majd szepen
        ld a,d                  ; tunjenek el")
        ld d,0
        sub HORIZON+1
        call mul16x8
        ld a,h
        inc a                   ; (still to be seen far away)
        ld (.w+1),a
        pop de
        pop bc
.old:
.g:     ld h,0
        ld a,c                  ; whole for 180 m, then fewer and fewer pieces
        xor d
        and 63
        add a,45
        cp h
        jr c,.nx
        ld a,c
        rlca
        jr nc,.w
        inc d
.w:     ld l,0
        ld a,l                  ; ragged by up to half the width
        srl a
        ld b,a
        srl a
        or b
        ld b,a
        ld a,c
        rlca
        rlca
        and b
        neg
        add a,l
        ld h,a                  ; to the left
        ld a,c
        rra
        rra
        rra
        and b
        neg
        add a,l
        ld c,a                  ; to the right
        ld b,h
        ld a,(.g+1)
        cp 50                   ; the white middle is the first to go
        pop hl
        push hl
        push af
        DUP 3                   ; -> pixels
        sra h
        rr l
        EDUP
        push bc
        ld a,2
        call tw_ln
        pop bc
        pop af
        jr nc,.nx
        srl b
        srl c
.core:  ld a,3
        call tw_ln
.nx:    pop hl
.xi:    ld de,0
        add hl,de
        pop de
        ex de,hl
.yi:    ld bc,0
        add hl,bc
        ex de,hl
        pop bc
        dec b
        jp nz,.st
        ret
; row A of the water -> A = its distance in 16 m (X4: 64 m)
tw_dist:
        sub HORIZON+1
        ld c,a
        ld l,150
        xor a
        ld b,8
.l:     sla l
        rla
        cp c
        jr c,.n
        sub c
        inc l
.n:     djnz .l
        ld a,l
        ret
tw_n:   db 0

; ---------------------------------------------------------------------
; outside view: the boat from the side, surface line by depth
render_ext:
        call sky_inval_all
        call view_shape_check
        call map_back
        ld a,(ext_view)         ; bit 1: radar (code3 radar.asm)
        and 2
        jr z,.nrad
        ld hl,rad_prof          ; (extp.asm)
        ld a,SEG_PN
        call zc_go
        ld hl,rad_render
        jp yc_hl
.nrad:
        ld hl,ext_geo           ; where the boat, the surface and the bottom are,
        ld a,SEG_PN             ; and the palette (extp.asm)
        call zc_go
        ld a,VIEW_H
        call vclear
        ld a,255
        ld (hl_ymin),a
        xor a
        ld (hl_ymax),a
        ; wave line
        ld a,(ext_ys)
        cp VIEW_H
        jr nc,.nw
        ld b,a
        ld de,0
        ld hl,320
        ld a,3
        call hline
.nw:    ld hl,ext_ships         ; train.asm (code3): ships at the surface,
        call yc_hl              ; behind our boat
.ag:    ld hl,ex_build          ; hull + damage + Lewis gun -> a list in dat_buf
        ld a,SEG_PN             ; (extp.asm)
        call zc_go
        ld hl,dat_buf
.hl:    ld a,(hl)
        cp 0x80
        jr z,.hd
        ld b,a
        ld a,(ext_by)
        add a,b
        ld b,a
        inc hl
        ld e,(hl)               ; x0, x1: signed bytes from the centre
        inc hl
        ld c,(hl)
        inc hl
        ld a,(hl)               ; colour
        inc hl
        push hl
        push af
        ld a,e
        call .sx
        ex de,hl                ; DE = x0
        ld a,c
        call .sx                ; HL = x1
        pop af
        call hline
        pop hl
        jr .hl
.sx:    ld l,a                  ; HL = 160 + signed A
        add a,a
        sbc a,a
        ld h,a
        push bc
.cx:    ld bc,160               ; (a depth charge: its own centre)
        add hl,bc
        pop bc
        ret
.ph:    db 0                    ; which list comes next (extp.asm)
.hd:    ld a,(.ph)              ; charges on our port side, the hull, those to
        or a                    ; starboard: 0 = that was the last list
        jr nz,.ag
        ; periscope raised
        ld a,(peri_up)
        or a
        jr z,.np2
        ld a,(ext_by)
        sub 36                  ; ~7 m above the tower: breaks the surface at 14 m
        jr nc,.pt
        xor a
.pt:    ld b,a
        ld c,20
        ld de,162
        ld hl,164
        ld a,1
        call fill_box
.np2:   ; propeller wash by the telegraph: none at stop, more and longer
        ; with each step (astern counts as slow)
        ld a,(telegraph)
        sub 1
        jr z,.nb
        jr nc,.tl
        ld a,1
.tl:    ld e,a
        ld d,0
        ld hl,wash_tab-3
        add hl,de
        add hl,de
        add hl,de
        ld a,(hl)
        ld (wash_xm),a          ; x spread mask
        inc hl
        ld a,(hl)
        ld (wash_ym),a          ; y spread mask
        inc hl
        ld b,(hl)               ; dots
.bl:    push bc
        call rnd
        ld hl,wash_xm
        and (hl)
        ld e,a
        ld d,0
        ld hl,77
        or a
        sbc hl,de
        ex de,hl                ; x = 77 - r (behind the screws)
        call rnd
        ld hl,wash_ym
        and (hl)
        ld c,a
        ld a,(hl)
        srl a
        ld b,a
        ld a,(ext_by)
        sub b
        add a,c                 ; y = boat row +- spread/2
        ld b,a
        ld a,(ext_ys)           ; surfaced: the foam stays on the water
        inc a
        jr z,.wd
        dec a
        cp b
        jr c,.wd
        ld b,a
.wd:    ld a,b
        cp VIEW_H
        jr nc,.wn
        ld a,3
        call pset
.wn:    pop bc
        djnz .bl
.nb:    call oil_look           ; oil + debris rising (key 5, subd.asm; real.asm):
        or a                    ; a dark cloud from the hull to the
        jr z,.nb1               ; surface in 10 game seconds
        neg
        add a,10
        ld b,a
        add a,a
        add a,b
        add a,a                 ; 6 rows a second
        ld b,a
        ld a,(ext_by)
        sub 26
        sub b
        jr nc,.o1
        xor a
.o1:    ld c,a
        ld a,(ext_ys)           ; not above the surface
        inc a
        jr z,.o2
        dec a
        cp c
        jr nc,.o3
.o2:    ld a,c
.o3:    ld c,1                  ; dark: oil drops and wreckage
        ld b,28
        call .dots
.nb1:   ld a,(bl_blow)
        or a
        jr z,.lab
        ld a,(ext_by)
        sub 40
        jr nc,.ay
        xor a
.ay:    ld c,3
        ld b,8
        call .dots
        jr .lab
; B random 3 x 2 px blobs in 64 x 32 px from column 130, row A, colour C
.dots:  ld (.yb+1),a
        ld a,c
        ld (.cl+1),a
.ab:    push bc
        call rnd
        and 63
        ld e,a
        ld d,0
        ld hl,130
        add hl,de
        ex de,hl
        ld hl,3
        add hl,de
        call rnd
        and 31
.yb:    add a,0
        ld b,a
        ld c,2
.cl:    ld a,3
        call fill_box
        pop bc
        djnz .ab
        ret
.lab:   ld ix,torps             ; enemy torpedoes running over us (torp.asm
        ld b,MAX_TORP           ; etorp_one: +1 = metres along our hull)
.et:    push bc
        ld a,(ix+0)
        or a
        jr z,.etn
        bit 6,(ix+11)
        jr z,.etn
        ld a,(sub_depth+1)      ; it runs at ~4 m: row = boat row - 3*depth + 20
        ld c,a
        add a,a
        jr c,.etn
        add a,c
        jr c,.etn
        ld c,a
        ld a,(ext_by)
        add a,20
        sub c
        jr c,.etn
        cp VIEW_H-3
        jr nc,.etn
        ld b,a
        ld a,(ix+1)             ; x = 160 + 3 * metres (bow to the right)
        ld l,a
        rla
        sbc a,a
        ld h,a
        ld e,l
        ld d,h
        add hl,hl
        add hl,de
        ld de,160-10            ; 7 m long: 21 px
        add hl,de
        bit 7,h
        jr nz,.etn
        ld de,299
        or a
        sbc hl,de
        jr nc,.etn
        add hl,de
        ex de,hl                ; DE = x0
        ld hl,21
        add hl,de
        push bc
        push de
        push hl
        ld c,2                  ; the dark body
        ld a,1
        call fill_box
        pop hl
        pop de
        pop bc
        dec b                   ; its white bubble wake just above
        dec b
        ld c,1
        ld a,3
        call fill_box
.etn:   pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .et
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,4
        ld c,2
        call at_rowcol
        ld de,s_vext
        call pstr
        ld a,' '
        call pchar
        call pr_dep
        ld a,'M'
        call pchar
        jp swap_view


; Lewis gun on the bridge, only while it is shipped for action: code3
; gun_tick writes 0x20 here (row -20, colour 1) or 0xFF (stowed: the table ends)
ext_lew: db 0xFF, 7, 12             ; pan magazine
        db 0x21, 5, 16              ; gun, muzzle forward  (packed rows: extp.asm HROW)
        db 0x22, 10, 12             ; pillar
        db 0x23, 10, 12
        db 0xFF

EXT_Y0      equ 52              ; boat row when surfaced (= surface row)
EXT_SINK    equ 60              ; rows the boat sinks in the picture (~22 m)
; wash per telegraph step (slow, half, full): x mask, y mask, dots
wash_tab:   db 15, 3, 10,  31, 7, 24,  63, 11, 48
wash_xm:    db 0
wash_ym:    db 0
ext_by:     db EXT_Y0
ext_shared: db EXT_C1, EXT_C2, EXT_C3
ext_ys_old: db 0xFE
ext_odo:    dw 0                ; pixels run ahead, 8.8 (sim.asm): the bottom goes by
ext_pal:    ds NB_VIEW

; ---------------------------------------------------------------------
; full-screen chart (TAB).  Game keeps running, view and panel are off.
MAP_PX      equ 2

map_open:
        call swap_wait
        xor a
        call scr_open
        ld hl,scr_pal
        ld b,24
.p:     ld (hl),MAP_C0
        inc hl
        ld (hl),MAP_C1
        inc hl
        ld (hl),MAP_C2
        inc hl
        ld (hl),MAP_C3
        inc hl
        djnz .p
        call scr_lpt
        ld hl,map_mrow          ; the message row below the key row (logst.asm)
        call yc_hl
        MAPSEG SEG_PN
        ; compass rose
        xor a
.cr:    push af
        ld b,44
        ld c,1
        call rose_dot
        pop af
        push af
        and 31
        jr nz,.nt
        pop af
        push af
        ld b,40
        ld c,1
        call rose_dot
        pop af
        push af
        ld b,36
        ld c,3
        call rose_dot
.nt:    pop af
        add a,2
        jr nz,.cr
        ld hl,rose_txt
.rt:    ld a,(hl)
        cp 0xFF
        jr z,.rtd
        ld b,a
        inc hl
        ld c,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld a,b                  ; the key legend is sand
        cp 19
        ld a,2
        jr c,.rc
        dec a
.rc:    call scr_text
        pop hl
        jr .rt
.rtd:   ld de,s_maph
        ld b,24
        ld a,2
        call scr_ctext
        ld hl,pal_buf           ; the marks' places (mk_rows); the palette of the
        ld de,pal_buf+1         ; view is made anew when the chart closes
        ld bc,NB_VIEW*4-1
        ld (hl),b
        ldir
        ld a,0xFF
        ld (map_sel),a
        ld a,1
        ld (map_fol),a
        ld (map_on),a
        xor a
        ld (map_t),a
        jp map_draw

rose_txt:   db 0,32 : dw s_rn
            db 12,32 : dw s_rs
            db 6,25 : dw s_rw
            db 6,38 : dw s_re
            db 19,27 : dw s_ml1
            db 20,27 : dw s_ml2
            db 21,27 : dw s_ml3
            db 22,27 : dw s_ml4
            db 23,27 : dw s_ml5
            db 0xFF

; point on the compass circle: A = angle, B = radius -> DE = x, B = y
ROSE_CX     equ 260
ROSE_CY     equ 52
rose_pt:
        ld (rp_a),a
        ld a,b
        ld (rp_r),a
        ld a,(rp_a)
        call sin_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ld de,(rp_cx)
        add hl,de
        push hl
        ld a,(rp_a)
        call cos_a
        ld l,a
        ld a,(rp_r)
        call smul8
        ex de,hl
        ld hl,(rp_cy)
        or a
        sbc hl,de
        ld b,l
        pop de
        ret
; L = signed sine, A = radius -> HL = sine*radius/128 (signed)
smul8:
        ld e,a
        ld a,l
        rla
        sbc a,a
        ld h,a
        ld d,0
        push hl
        pop bc
        ld hl,0
        ld a,8
.m:     add hl,hl
        sla e
        jr nc,.n
        add hl,bc
.n:     dec a
        jr nz,.m
        ; HL = sine*radius, /128 (arithmetic)
        add hl,hl               ; carry = the sign
        ld l,h
        sbc a,a
        ld h,a
        ret
; the same point as a dot of colour C
rose_dot:
        ld hl,.c+1
        ld (hl),c
        call rose_pt
.c:     ld a,0
        jp pset
rp_a:   db 0
rp_r:   db 0
; TAB chart compass needles: heading (white, every 2nd pixel) and the VIEW
; direction (red, every 4th pixel: bridge, binoculars, periscope, view_brg)
map_ndl:
        ld hl,(mn_hold)         ; only when one of them turned
        ld a,(sub_head+1)
        sub l
        ld l,a
        ld a,(view_brg+1)
        sub h
        or l
        ld hl,ml_full
        or (hl)
        ret z
        ld a,(mn_hold)          ; erase the old needles
        ld c,0
        ld d,2
        call .nd
        ld a,(mn_vold)
        ld c,0
        ld d,4
        call .nd
        ld a,(view_brg+1)       ; view first, the heading on top of it
        ld (mn_vold),a
        ld c,3
        ld d,4
        call .nd
        ld a,(sub_head+1)
        ld (mn_hold),a
        ld c,2
        ld d,2
.nd:    ld b,32
.ndb:   ld (.a+1),a             ; A = angle, B = radius, C = colour, D = pixel step
        ld a,c
        ld (.c+1),a
.l:     push bc
        push de
.a:     ld a,0
        call rose_pt
.c:     ld a,0
        call pset
        pop de
        pop bc
        ld a,b
        sub d
        ld b,a
        jr nz,.l
        ret
mn_hold:    db 0
mn_vold:    db 0
rp_cx:  dw ROSE_CX          ; circle centre (radar dial moves it for a moment)
rp_cy:  dw ROSE_CY

; radar view: small dial top right, north up; the needle is the aerial
RD_CX       equ 292
RD_CY       equ 22
rad_dial:
        ld hl,RD_CX
        ld (rp_cx),hl
        ld hl,RD_CY
        ld (rp_cy),hl
        xor a
.r:     push af                 ; ring
        ld b,13
        ld c,2
        call rose_dot
        pop af
        add a,8
        jr nz,.r
        ld b,16                 ; north tick
        ld c,3
        call rose_dot
        ld b,11                 ; aerial
.n:     push bc
        ld a,(view_brg+1)
        ld c,3
        call rose_dot
        pop bc
        djnz .n
rp_home:
        ld hl,ROSE_CX
        ld (rp_cx),hl
        ld hl,ROSE_CY
        ld (rp_cy),hl
        ret

map_close:
        xor a
        ld (map_on),a
        ld a,1
        ld (tut_flag),a
        jp scr_close

; per frame while the chart is open
map_step:
        call engine_sound
        ; redraw once a second (the chart is cleared and drawn in place)
        ld a,(map_t)
        ld b,a
        ld a,(frame_cnt)
        sub b
        cp 50
        ret c
        call msg_tick           ; a message stays for about 6 s
        call msg_tick
        call msg_tick
        xor a                   ; only the rows our markers touched
        jr map_redraw
map_draw:
        ld a,1                  ; everything
; Nothing may blink (Balázs 2027-01-01 "itt meg villog a kórházhajó, és a
; bekarikázott részek"): the marks are first gone through with nothing drawn
; (.lim 0); mk_rows compares their places with the last ones.  Only when one
; has moved the old places are wiped and all is drawn: the marks at once,
; then what stands still, then the marks over it.
; nothing below row 191: a mark at the bottom edge used to leave a yellow smear
; in the key row, which is never redrawn (Balázs 2026-12-23 "itt van egy kis bug")
map_redraw:
        ld (ml_full),a
        call .all
        ld a,200
.lim:   ld (hline_lim+1),a
        ld (pset_lim+1),a
        ret
.all:
        ld a,(frame_cnt)
        ld (map_t),a
        MAPSEG SEG_PN
        call map_origin
        ld hl,(map_ox)
        ld de,(ml_lox)
        or a
        sbc hl,de
        jr nz,.mv
        ld hl,(map_oy)
        ld de,(ml_loy)
        or a
        sbc hl,de
        jr z,.nmv
.mv:    ld a,1
        ld (ml_full),a
.nmv:   ld hl,(map_ox)
        ld (ml_lox),hl
        ld hl,(map_oy)
        ld (ml_loy),hl
        xor a
        ld (mk_chg),a
        call .lim
        call .mks
        ld a,192
        call .lim
        ld hl,(mk_chg)          ; L = mk_chg, H = ml_full
        ld a,h
        or l
        jp z,.txt
        call map_land
        call .mks
        call .still
        call .mks
        call map_mines          ; slow (every dot)
        jp .txt
.mks:   ld hl,pal_buf
        ld (mk_p),hl
        call dr_org             ; what moves is drawn round our reckoned place
        ; own boat and the selection frame first: they blink least
        ; own boat: yellow with a heading line
        ld hl,(sub_x)
        ld de,(sub_y)
        call mk_at
        jp c,.hdx               ; the chart is scrolled away from her
        ld hl,(sub_head)        ; her lines turn
        ld a,(view_brg+1)
        rlca
        xor h
        ld (mk_k),a
        ld a,b
        ld c,17
        call mk_rows
        ld c,4
        dec b
        dec b
        ld hl,4
        add hl,de
        dec de
        dec de
        ld a,2
        call fill_box
        ; where we look (bridge, periscope, binoculars, sights): red, dense, with
        ; TÉRKÉPJELÖLÉSEK on (Balázs 2026-12-23, as on the cabin chart); the
        ; heading over it: white, every 4th pixel
        ld hl,(mk_x)           ; the needles' centre for a moment
        ld (rp_cx),hl
        ld hl,(mk_y)
        ld (rp_cy),hl
        ld a,(aid_map)
        or a
        ld a,(view_brg+1)
        ld bc,16*256+3
        ld d,2
        call nz,map_ndl.ndb
        ld a,(sub_head+1)
        ld bc,16*256+2
        ld d,4
        call map_ndl.ndb
        call rp_home
.hdx:   call sel_frame
        jp .shp
.still: ; frame
        ld b,0
        call map_fl
        ld b,191
        call map_fl
        ; grid crosses every 8 km
        ld c,0
.gy:    ld b,0
.gx:    push bc
        ld h,b
        ld l,0
        ld d,c
        ld e,l
        call map_xy
        jr c,.gn
        ld a,1
        call pset
.gn:    pop bc
        ld a,b
        add a,32                ; 8192 m
        ld b,a
        jr nc,.gx
        ld a,c
        add a,32
        ld c,a
        jr nc,.gy
        ; lighthouses (Balázs 2026-12-23): white cross with a red middle, always
        ; shown, as on a real chart
        ld ix,light_tab
        ld b,LIGHT_N
        call .lh
        ld ix,cg_tab            ; targets on the coast (mex.asm): red bars
        ld b,TG_N
        call .lh
        jr .lx
.lh:    push bc
        ld h,(ix+0)
        ld d,(ix+1)
        ld l,128
        ld e,l
        call mk_at
        jr c,.ln
        ld a,(ix+2)
        or a
        ld bc,0x0201
        jr z,.lt
        dec c
        call mk_b2
        ld bc,0x0002
        call mk_b2
        ld bc,0
.lt:    ld a,3
        call mk_box
.ln:    pop bc
        ld de,3
        add ix,de
        djnz .lh
        ret
.lx:    ; harbour
        ld hl,PORT_X
        ld de,PORT_Y
        call mk_at
        ret c
        ld bc,0x0303
        call mk_b2
        ld bc,0x0101
        ld a,1
        jp mk_box
.shp:
        ; ships: enemy red (warships a bar), mission targets framed in white,
        ; friendly units a sand-coloured ring (only enemies within 9 km)
        ld ix,ships
        ld b,MAX_SHIPS
.sl:    push bc
        ld a,(ix+SH_TYPE)
        or a
        jp z,.sn
        ld a,TF_ALLY
        call ty_flag            ; friendly units: positions known by radio
        jr nz,.sk
        call map_see
        jr nz,.sk
        ld a,(aid_map)          ; farther: a radar fix of the last 3 minutes
        or a
        jp z,.sn
        call es_hid             ; a submerged submarine only when heard
        jp nz,.sn
        ld a,(ix+SH_DIST+1)
        cp 9000/256
        jr c,.sk
        pop bc
        push bc
        ld a,MAX_SHIPS
        sub b
        ld e,a
        ld d,0
        ld hl,rad_plot
        add hl,de
        ld a,(hl)
        or a
        jp z,.sn
        ld b,a
        ld a,(clk_min)
        inc a
        sub b
        jr nc,.rp
        add a,60
.rp:    cp 3
        jr nc,.sn
.sk:    call obj_xy
        call mk_at
        jr c,.sn
        ld a,(ix+SH_STATE)      ; the ring of a hunter
        ld (mk_k),a
        ld a,b
        ld c,3
        call mk_rows
        ld a,TF_ALLY
        call ty_flag
        jr z,.en
        ; friendly: sand ring 5 x 5
        ld bc,0x0202
        ld a,1
        call mk_ring
        jr .sn
.en:    ld a,(ix+SH_TYPE)
        cp T_HOSP
        jr nz,.nh2
        ; hospital ship: white square with a red cross
        ld bc,0x0303
        call mk_b2
        ld bc,0x0200
        call mk_b3
        ld bc,0x0002
        call mk_b3
        jr .sn
.nh2:   ld a,(aid_map)          ; it has detected us: red ring 9 x 9
        or a
        jr z,.nhu
        ld a,(ix+SH_STATE)
        cp ST_HUNT
        jr nz,.nhu
        ld bc,0x0404
        ld a,3
        call mk_ring
.nhu:   call is_target
        jr z,.nt
        ; mission target: white frame around the red mark
        ld a,TF_ESCORT
        call ty_flag
        ld bc,0x0302            ; 7 x 5 around a warship bar
        jr nz,.tf
        ld bc,0x0202            ; 5 x 5 around a merchant
.tf:    ld a,2
        call mk_box
.nt:    ld a,TF_ESCORT
        call ty_flag
        ld bc,0x0201            ; warship: bar 5 x 3
        jr nz,.ec
        ld bc,0x0101            ; merchant: 3 x 3
.ec:    ld a,3
        call mk_box
.sn:    ld de,SH_SIZE
        add ix,de
        pop bc
        dec b
        jp nz,.sl
        call map_tp             ; convrep.asm: our torpedoes, then the plane (weapons.asm)
        call dr_orgx            ; the patrol point is a place of the chart
        call map_wp
        call map_spot
        call ul_map
.end:   ld hl,(mk_p)            ; marks that are gone: wipe their places
        ld a,(hl)
        or a
        ret z
        ld bc,0
        ld e,b
        call mk_rows.in
        jr .end
.txt:   call map_ndl            ; compass needles: heading + view direction
        call dr_lbl             ; real.asm: ESTIMATED
        ; info: zoom, time, warp, speed, depth
        ld bc,13*256+27
        call at_panel
        ld a,2
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld de,s_mzoom
        call pstr
        ld a,(map_zs)
        ld b,a
        inc b
        xor a
        scf
.zm:    rla
        djnz .zm
        add a,'0'
        call pchar
        ld bc,14*256+27
        call at_panel
        ld a,1
        ld (txt_fg),a
        call pr_clk
        ld a,' '
        call pchar
        call ts_print
        ld bc,15*256+27
        call at_panel
        ld a,(sub_spd+1)
        bit 7,a
        jr z,.sp
        neg
.sp:    ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,s_kn_hu
        call ov_lang
        call pstr
        ld bc,16*256+27
        call at_panel
        call pr_dep
        ld a,' '
        call pchar
        ld a,'M'
        call pchar
        ld bc,16*256+35         ; our place beside it, in km with tenths
        call at_panel
        ld a,0x80
        call own_co
        ld bc,17*256+35
        call at_panel
        ld a,0x81
        call own_co
        ld bc,17*256+27
        call at_panel
        ld hl,(sub_head)
        call pdeg
        ; scale bar (row 18): 24 px = one 8 km grid square at X1, 4 km at X2,
        ; 2 km at X4 (Balazs asked for a distance mark)
        ld b,148
        ld de,216
        ld hl,239
        ld a,1
        call hline
        ld bc,18*256+31
        call at_panel
        ld a,(map_zs)
        ld b,a
        inc b
        ld a,16
.sc:    rrca                    ; 8 >> zoom
        djnz .sc
        add a,'0'
        call pchar
        ld de,s_km              ; " KM"
        call pstr
        ld a,(aid_map)          ; chart aids on: the harbour's distance and
        or a                    ; bearing under it (train.asm port_map)
        ret z
        ld hl,PORT_X            ; next to the harbour mark
        ld de,PORT_Y
        call map_xy
        ret c
        dec b                   ; py 192 is still text row 23
        ld hl,port_map
        jp yc_hl

; needle of the compass: A = heading, C = colour

; map_xy, kept in mk_x / mk_y for mk_box; carry: off the chart, A = B = py
mk_at:  call map_xy
        ret c
        ld (mk_x),de
        ld a,b
        ld (mk_y),a
        ret
; IX = ship or torpedo -> HL = x, DE = y (m)
obj_xy: ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        ret

; world HL = x, DE = y -> DE = px x, B = px y
map_xy:                         ; HL = x, DE = y (m) -> DE = px, B = py; carry: off the chart
        call half_hd            ; the chart works in 2 m units (64 km = 32768)
        push de
        ld de,(map_ox)
        or a
        sbc hl,de
        call .ax
        pop hl
        ret c
        push af
        ld de,(map_oy)
        or a
        sbc hl,de
        call .ax
        ld b,a
        pop hl                  ; H = px
        ret c
        ld a,h
        ld e,a
        ld d,0
        ret
.ax:    bit 7,h                 ; HL = offset -> A = pixel + MAP_PX
        scf
        ret nz
        ld de,(map_span)
        or a
        sbc hl,de
        ccf
        ret c                   ; beyond the chart
        add hl,de
        ld a,(map_zs)
        or a
        jr z,.a0
.as:    add hl,hl
        dec a
        jr nz,.as
.a0:    ld l,h
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de
        srl h
        rr l
        ld a,l
        add a,MAP_PX
        or a
        ret

; chart origin for the zoom: centred on our boat, kept inside the area
map_origin:
        ld a,(map_zs)
        ld hl,32768
        or a
        jr z,.s0
.sp:    srl h
        dec a
        jr nz,.sp
.s0:    ld (map_span),hl
        ld a,(map_fol)
        or a
        jr z,.nf
        call sel_pos            ; following: centre on the selected ship
        call dr_add
        call half_hd
        ld (map_cx),hl
        ld (map_cy),de
.nf:    ld hl,(map_cx)
        call .o
        ld l,0
        res 0,h                 ; whole 512 m cells
        ld (map_ox),hl
        ld hl,(map_cy)
        call .o
        ld l,0
        res 0,h
        ld (map_oy),hl
        ret
.o:     ld de,(map_span)
        srl d
        rr e
        or a
        sbc hl,de               ; pos - span/2
        jr nc,.p
        ld hl,0
.p:     push hl
        ld hl,32768
        ld de,(map_span)
        or a
        sbc hl,de               ; max origin
        ex de,hl
        pop hl
        push hl
        or a
        sbc hl,de
        pop hl
        ret c
        ex de,hl
        ret

; the whole chart square, cell by cell, as horizontal runs (sea blue,
; low land cream, hills cream/yellow checker, mountains yellow): it
; overwrites the old picture, so the once-a-second redraw does not flicker
map_land:
        ld a,(map_zs)
        ld b,a
        ld c,3
        ld e,64
        or a
        jr z,.z0
.zs:    sla c
        srl e
        djnz .zs
.z0:    ld a,c
        ld (ml_s),a
        ld a,e
        ld (ml_n),a
        ld a,(map_ox+1)
        srl a
        ld (ml_cx0),a
        ld a,(map_oy+1)
        srl a
        ld (ml_cy),a
        xor a
        ld (ml_py),a
        ld a,(ml_n)
        ld (ml_r),a
.row:   ; only marked rows, unless everything is redrawn
        ld a,(ml_full)
        or a
        ld a,0xFB               ; all 12 column groups
        jr nz,.rdo
        ld a,(ml_r)
        ld e,a
        ld d,0
        ld hl,ml_dirty
        add hl,de
        ld a,(hl)
        or a
        jp z,.rnext
        ld (hl),0
.rdo:   ld (ml_rng),a   ; row pointer = land_map + cy*16
        ld a,(ml_cy)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,land_map
        add hl,de
        ld (ml_rp),hl
        ld a,0xFF
        ld (ml_col),a
        ld hl,MAP_PX
        ld (ml_px),hl
        ld a,(ml_cx0)
        ld (ml_cx),a
        ld a,(ml_n)
        ld (ml_c),a
.cell:  ld a,(ml_cx)
        ld c,a
        srl a
        srl a
        ld e,a
        ld d,0
        ld hl,(ml_rp)
        add hl,de
        ld a,c
        and 3
        ld b,a
        ld a,(hl)
        jr z,.s0
.sh:    rrca
        rrca
        djnz .sh
.s0:    and 3
        jr z,.cv                ; sea: colour 0
        cp 2
        jr c,.cv                ; low land: 1
        ld b,a
        ld a,(ml_s)             ; X2 and closer: all land plain sand
        cp 4                    ; (Balázs: no chessboard at big cells)
        jr nc,.cl1
        ld a,(ml_cy)
        xor c
        and 1
        jr z,.cl1               ; checker: sand on even cells
        ld a,b
        cp 3
        ld a,3                  ; mountains: sand / red (brown)
        jr z,.cv
        xor a                   ; hills: sand / sea (lighter)
        jr .cv
.cl1:   ld a,1
.cv:    ld hl,ml_col
        cp (hl)
        jr z,.same
        push af
        call .flush
        pop af
        ld (ml_col),a
        ld hl,(ml_px)
        ld (ml_x0),hl
.same:  ld a,(ml_s)
        ld e,a
        ld d,0
        ld hl,(ml_px)
        add hl,de
        ld (ml_px),hl
        ld hl,ml_cx
        inc (hl)
        ld hl,ml_c
        dec (hl)
        jr nz,.cell
        call .flush
        ld a,(ml_full)          ; margins of this row: only on a full redraw
        or a
        jr z,.rnext
        ld a,(ml_py)
        ld b,a
        ld a,(ml_s)
        ld c,a
        push bc
        ld de,0
        ld hl,MAP_PX
        xor a
        call fill_box
        pop bc
        ld de,MAP_PX+192
        ld hl,196
        xor a
        call fill_box
.rnext: ld a,(ml_s)
        ld hl,ml_py
        add a,(hl)
        ld (hl),a
        ld hl,ml_cy
        inc (hl)
        ld hl,ml_r
        dec (hl)
        jp nz,.row
        ret
; draw the pending run [ml_x0, ml_px) of colour ml_col
.flush: ld a,(ml_col)
        cp 0xFF
        ret z
        ld a,(ml_py)
        ld b,a
        ld a,(ml_s)
        ld c,a
        ld de,(ml_x0)
        ld hl,(ml_px)
        ; only the marked 16 px column groups: [lo*16, (hi+1)*16)
        ld a,(ml_rng)
        and 0xF0
        xor 0xF0
        add a,MAP_PX
        cp e
        jr c,.f1
        ld e,a
.f1:    ld a,(ml_rng)
        add a,a
        add a,a
        add a,a
        add a,a
        add a,MAP_PX+16
        cp l
        jr nc,.f2
        ld l,a
.f2:    ld a,e
        cp l
        ret nc
        ld a,(ml_col)
        jp fill_box
ml_rng:     db 0

ml_s:       db 0
ml_n:       db 0
ml_cx0:     db 0
ml_cx:      db 0
ml_cy:      db 0
ml_py:      db 0
ml_r:       db 0
ml_c:       db 0
ml_col:     db 0
ml_rp:      dw 0
ml_px:      dw 0
ml_x0:      dw 0
mk_chg:     db 0                ; a mark moved (ml_full must follow)
ml_full:    db 1
ml_lox:     dw 0xFFFF
ml_loy:     dw 0
ml_dirty    equ WIN+0x3E7F      ; SEG_PN 0x3E80..0x3EBF, below the 200 shown lines: by remaining-row count (1..64)

; B = middle pixel row, C = half height, E = x: wipe those chart rows
ml_mark:
        ld a,c                  ; columns: E = x, +-(C + 2) px
        add a,2
        ld l,a
        ld a,e
        sub MAP_PX
        sub l
        jr nc,.x0
        xor a
.x0:    and 0xF0
        xor 0xF0
        ld d,a                  ; (15 - first group) << 4
        ld a,e
        add a,c                 ; (MAP_PX = 2)
        rrca
        rrca
        rrca
        rrca
        and 0x0F
        or d
        ld h,a                  ; ((15 - first) << 4) | last; 0 = clean
        ld a,b
        sub c
        jr nc,.y
        xor a
.y:     call .row               ; first cell row
        ld e,a
        ld a,b
        add a,c
        call .row               ; last
        ld b,a
        ld c,h
        ld a,e
        ld d,0
.lp:    cp b
        jr z,.l1
        ret nc
.l1:    push af
        ld e,a
        ld a,(ml_n)
        sub e
        ld e,a                  ; remaining count = n - row
        ld hl,ml_dirty
        add hl,de
        push bc                 ; merge: lower first, higher last group
        ld a,(hl)               ; the bigger byte has the lower first group
        cp c
        jr nc,.m1
        ld a,c
.m1:    and 0xF0
        ld b,a
        ld a,(hl)
        and 0x0F
        ld e,a
        ld a,c
        and 0x0F
        cp e
        jr nc,.m2
        ld a,e
.m2:    or b
        ld (hl),a
        pop bc
        pop af
        inc a
        jr .lp
; A = pixel row -> A = cell row (row / (3 << zs)); saturates
.row:   cp 192
        jr c,.r0
        ld a,191
.r0:    push bc
        ld b,-1
.d3:    inc b
        sub 3
        jr nc,.d3
        ld a,(map_zs)
        or a
        jr z,.r1
.r2:    srl b
        dec a
        jr nz,.r2
.r1:    ld a,b
        pop bc
        ret
; our depth in m, 3 characters
pr_dep: ld a,(sub_depth+1)
        ld l,a
        ld h,0
        ld b,3
        jp pnum
map_fl: ld de,0
        ld hl,196
        ld a,1
        jp hline
; A = middle row, E = x, C = half height, mk_k = how it looks: a moving mark.
; Has it changed since the last time (4 bytes in pal_buf: x, row, half, look)?
; Then its old rows are wiped and everything is drawn.
mk_rows:
        ld b,a
.in:    push hl
        push de
        push bc
        ld hl,mk_k
        ld d,(hl)
        ld hl,(mk_p)
        ld a,(hl)
        ld (hl),e
        ld e,a
        cp (hl)
        inc hl
        ld a,(hl)
        ld (hl),b
        jr nz,.c1
        cp b
.c1:    ld b,a
        inc hl
        ld a,(hl)
        ld (hl),c
        jr nz,.c2
        cp c
.c2:    ld c,a
        inc hl
        ld a,(hl)
        ld (hl),d
        jr nz,.c3
        cp d
.c3:    inc hl
        ld (mk_p),hl
        jr z,.same
        ld hl,mk_chg
        inc (hl)
        inc hl                  ; ml_full: all is drawn anyway (and ml_n is still that
        ld a,(hl)               ; of the last zoom: the marks fell into subp)
        or a
        call z,ml_mark
.same:  pop bc
        pop de
        pop hl
        ret
mk_p:       dw 0                ; the next mark's slot
mk_k:       db 0
; as mk_box, only a 1 px frame, sea inside
mk_ring:
        push bc
        call mk_box
        pop bc
        dec b
        dec c
        xor a
        jr mk_box
; mark centred on (mk_x, mk_y): B = half width, C = half height, A = colour
mk_b3:  ld a,3
        jr mk_box
mk_b2:  ld a,2
mk_box:
        push af
        ld a,(mk_y)
        sub c
        jr nc,.y
        xor a
.y:     ld h,b
        ld b,a
        ld a,c
        add a,a
        inc a
        ld c,a                  ; height
        ld a,h
        ld e,a
        ld d,0
        ld hl,(mk_x)
        push hl
        or a
        sbc hl,de
        ex (sp),hl
        add hl,de
        inc hl                  ; x1 (excl)
        pop de                  ; x0
        pop af
        jp fill_box
mk_x:       dw 0
mk_y:       dw 0                ; (the high byte stays 0)
map_ox:     dw 0
map_oy:     dw 0
map_span:   dw 32768
map_zs:     db 0
map_cx:     dw 16384            ; chart centre (2 m units)
map_cy:     dw 16384
map_sel:    db 0xFF             ; selected ship slot, FF = own boat
map_fol:    db 1                ; not 0: the chart follows the selected ship

; selected ship -> IX, NZ; own boat (or a ship that has gone) -> Z
sel_ix:
        ld a,(map_sel)
        cp 0xFF
        ret z
        ld ix,ships
        ld de,SH_SIZE
        or a
        jr z,.g
        ld b,a
.m:     add ix,de
        djnz .m
.g:     ld a,(ix+SH_TYPE)
        or a
        ret nz
        dec a
        ld (map_sel),a
        xor a
        ret
; HL = x, DE = y of the selected ship
sel_pos:
        call sel_ix
        jr z,.own
        jp obj_xy
.own:   ld hl,(sub_x)
        ld de,(sub_y)
        ret
; white 13 x 13 frame around the selected ship
sel_frame:
        call sel_pos
        call mk_at
        ret c
        sub 6
        cp 180
        ret nc
        ld a,e
        sub MAP_PX+6
        cp 180
        ret nc
        ld a,b
        ld c,6
        call mk_rows
        ld hl,mk_y              ; top, bottom
        ld bc,0x0600
        call .f
        ld hl,mk_x              ; left, right
        ld bc,0x0006
.f:     ld a,(hl)
        push af
        sub 6
        call .g
        add a,12
        call .g
        pop af
        ld (hl),a
        ret
.g:     ld (hl),a
        push af
        push hl
        push bc
        call mk_b2
        pop bc
        pop hl
        pop af
        ret

map_keys:
        ld hl,map_zs            ; X1 X2 X4 X8: M closer, N farther, round and round
        ld b,(hl)               ; (Balázs 2026-12-31; it was N only)
        KEYHIT K_M
        jr z,.nzi
        inc b
.nzi:   KEYHIT K_N
        jr z,.nzo
        dec b
.nzo:   ld a,b
        and 3
        cp (hl)
        ld (hl),a
        call nz,map_draw
        ld hl,(map_span)
        srl h
        rr l
        srl h
        rr l                    ; step = span/4
        ld (mk_step),hl
        KEYHIT K_LEFT
        ld hl,map_cx
        jr nz,.neg
        KEYHIT K_UP
        ld hl,map_cy
        jr nz,.neg
        KEYHIT K_RIGHT
        ld hl,map_cx
        jr nz,.pos
        KEYHIT K_DOWN
        ld hl,map_cy
        jr nz,.pos
        KEYHIT K_O
        jr z,.no
        ld a,0xFF
        jp .pick
.no:    KEYHIT K_I
        ld c,0
        jr nz,.cyc
        KEYHIT K_U
        ld c,1
        jr nz,.cyc
        KEYHIT K_ENTER
        ret z
        ld a,1
        ld (map_fol),a
        jp map_draw
.neg:   call .ld
        or a
        sbc hl,de
        jr nc,.st
        ld hl,0
        jr .st
.pos:   call .ld
        add hl,de
        bit 7,h
        jr z,.st
        ld hl,32767
.st:    ex de,hl
        pop hl
        ld (hl),e
        inc hl
        ld (hl),d
        xor a
        ld (map_fol),a
        call map_origin         ; keep the centre where the origin can follow
        ld hl,(map_span)
        srl h
        rr l
        push hl
        ld de,(map_ox)
        add hl,de
        ld (map_cx),hl
        pop hl
        ld de,(map_oy)
        add hl,de
        ld (map_cy),hl
        jp map_draw
.ld:    pop bc                  ; HL = variable -> DE = step, HL = value
        push hl
        push bc
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld de,(mk_step)
        ret
        ; C = 0 enemies shown on the chart, 1 friendly units
.cyc:   ld a,(map_sel)
        ld (cyc_old),a
        ld b,MAX_SHIPS
.cl:    inc a
        cp MAX_SHIPS
        jr c,.ci
        xor a
.ci:    push af
        push bc
        ld (map_sel),a
        call sel_ix
        jr z,.cn
        ld a,TF_ALLY
        call ty_flag
        ld a,0
        jr z,.ce
        inc a
.ce:    cp c
        jr nz,.cn
        or a
        jr nz,.ok               ; friendly: always on the chart
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,9000
        or a
        sbc hl,de
        jr c,.ok
.cn:    pop bc
        pop af
        djnz .cl
        ld a,(cyc_old)
        jr .pick
.ok:    pop bc
        pop af
.pick:  ld (map_sel),a
        call sel_pos            ; off the chart: centre on it, else stay put
        call dr_add
        call map_xy
        sbc a,a
        ld (map_fol),a
        jp map_draw
mk_step:    dw 0
cyc_old:    db 0xFF

; time warp as text (X1 .. X32)
ts_print:
        ld a,'X'
        call pchar
        ld a,(time_scale)
        ld e,a
        ld d,0
        ld hl,ts_ticks
        add hl,de
        ld l,(hl)
        ld h,0
        ld a,l
        cp 10
        ld b,2
        jp nc,pnum              ; X16, X32
        dec b
        call pnum               ; X1 .. X8: no gap after the X,
        ld a,' '                ; a space wipes a former second digit
        jp pchar

map_on:     db 0
map_t:      db 0

; minefields: red checker dots, about 6 px apart at every zoom
; career, on the way from Malta: the patrol point, a white ring
map_wp:
        call wp_pos
        ret c
        call mk_at
        ret c
        ld c,5
        call mk_rows
        ld bc,0x0404
        ld a,2
        jp mk_ring

; special mission: white ring with a dot at the meeting point
map_spot:
        ld a,(game_mode)
        cp GM_FREE
        ret z
        ld a,(mis_state)
        or a
        ret nz
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        ret c
        cp MT_SUB
        ret z
        ld hl,gm_map            ; special operations (spcom.asm)
        jp nc,yc_hl
        call sp_point
        call mk_at
        ret c
        ld c,4
        call mk_rows
        ld bc,0x0303
        ld a,2
        call mk_ring
        ld bc,0x0101
        jp mk_b2

; the place a convoy was reported for (evt.asm): a white cross
ul_map: ld hl,(ul_h)            ; L = hour | 0x80, H = x
        bit 7,l
        ret z
        ld a,(ul_y)
        ld d,a
        call mk_at              ; (the odd metres do not matter)
        ret c
        push bc
        push de
        ld c,8
        call mk_rows
        pop de
        pop bc
        ld hl,ul_lbl            ; the time beside it (moon.asm)
        call yc_hl
        ld bc,0x0400
        call .b
        ld bc,0x0004
.b:     ld a,2
        jp mk_box

map_mines:
        ld a,(map_zs)
        ld b,a
        ld hl,2048              ; dot spacing (m) at X1
        or a
        jr z,.s0
.sl:    srl h
        rr l
        djnz .sl
.s0:    ld (mm_st),hl
        ld hl,mine_tab
        ld b,MINE_N
.f:     push bc
        push hl
        ld de,5
        add hl,de
        call mine_on
        pop hl
        push hl
        jp c,.next
        ld bc,mm_x0             ; x0, y, then x1, y1 = the far side of their cells
.co:    ld a,c
        sub low mm_x1
        ccf
        ld a,(hl)
        adc a,0
        call .m512
        inc hl
        ld a,e
        ld (bc),a
        inc bc
        ld a,d
        ld (bc),a
        inc bc
        ld a,c
        cp low (mm_y1+2)
        jr nz,.co
        xor a
        ld (mm_odd),a
.row:   ld hl,(map_ox)          ; a row off the chart: none of its dots (at X8 the
        inc h                   ; chart took half a second and key presses were lost)
        add hl,hl
        ld de,(mm_y)
        call map_xy
        jr c,.re
        ld hl,(mm_x0)
        ld a,(mm_odd)
        or a
        jr z,.ev
        ld de,(mm_st)
        srl d
        rr e
        add hl,de
.ev:    ld (mm_x),hl
.pt:    ld hl,(mm_x)
        ld de,(mm_y)
        call map_xy
        jr c,.off
        ld a,3
        call pset
.off:   ld hl,(mm_x)
        ld de,(mm_st)
        add hl,de
        ld (mm_x),hl
        ld de,(mm_x1)
        or a
        sbc hl,de
        jr c,.pt
.re:    ld a,(mm_odd)
        xor 1
        ld (mm_odd),a
        ld hl,(mm_st)
        srl h
        rr l
        ld de,(mm_y)
        add hl,de
        ld (mm_y),hl
        ld de,(mm_y1)
        or a
        sbc hl,de
        jr c,.row
.next:  pop hl
        ld de,6
        add hl,de
        pop bc
        dec b
        jp nz,.f
        ret
.m512:  ld d,a                  ; A cells -> DE = A * 1024 m (64 cells = 64000: the
        ld e,0                  ; loops add a step to it, so it must not wrap past 65535)
        sla d
        sla d
        ret nc
        ld de,64000
        ret
mm_st:  dw 0
mm_x0:  dw 0                    ; (these four in this order, in one page)
mm_y:   dw 0
mm_x1:  dw 0
mm_y1:  dw 0
        ASSERT high mm_x0 == high (mm_y1+2)
mm_x:   dw 0
mm_odd: db 0
