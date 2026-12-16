; ---------------------------------------------------------------------
; deck gun and Lewis gun seen from the bridge (code3, called first thing
; from aim_draw).  The 12-pdr stood on the casing forward of the bridge,
; always there: it shows above the bridge front when the view looks ahead
; (it turns out of the picture with Z/X).  The Lewis gun was only shipped
; on its bridge mounting for action: it shows (front right of the bridge)
; while a J burst is heard and for about 15 seconds after.  Only the bare
; bridge (no binoculars, no X4); the drawing does not widen the cleared
; row band (hl_ymin/hl_ymax kept), its own old box is wiped on a change.
; ---------------------------------------------------------------------
GN_Y    equ 100                 ; top row of the drawings (to 119)
GN_LX   equ 112                 ; Lewis: ~20 degrees right of the bow

; every game loop (from radar.asm rad_keys, any view): the Lewis timer,
; and the outside view's Lewis rows on or off (code2 ext_lew via page 3)
gun_tick:
        push af
        ld a,(sub_depth+1)      ; dived: the gun went below with the crew
        cp 6
        jr c,.sf
        ld hl,0
        ld (gd_mt),hl
.sf:
        ; a burst on the voice of FX_MG -> Lewis on for 750 frames
        ld hl,(voices+2*V_SIZE+V_PTR)
        ld de,sc_mg
        or a
        sbc hl,de
        jr c,.tn
        ld de,sc_plane-1-sc_mg
        sbc hl,de
        jr nc,.tn
        ld hl,750
        ld (gd_mt),hl
.tn:    ld a,(frame_cnt)
        ld hl,gd_lf
        ld c,(hl)
        ld (hl),a
        sub c
        ld e,a
        ld d,0
        ld hl,(gd_mt)
        or a
        sbc hl,de
        jr nc,.tt
        ld hl,0
.tt:     ld (gd_mt),hl
        ld a,h
        or l
        ld a,0x80
        jr z,.w
        ld a,-20
.w:     ld b,a
        di
        ld a,(seg_x)
        out (0xB3),a
        ld a,b
        ld (ext_lew+0x4000),a
        ld hl,pa_st             ; the plane (air.asm) for code2's charts
        ld de,air_st+0x4000     ; and radar
        ld bc,6
        ldir
        ld a,(cur_p3)
        out (0xB3),a
        ei
        pop af
        ret

gd_lf:  db 0

; ---- panel lamps, rudder box, time scale, chart scale, gun rounds (code3 since 2026-12-16; callers go through yc_hl)
ps_ts:  ld b,11
        ld c,26
        call at_panel
        ld a,(time_scale)
        add a,a
        ld e,a
        ld d,0
        ld hl,ts_chars
        add hl,de
        ld a,(hl)
        push hl
        call pchar
        pop hl
        inc hl
        ld a,(hl)
        call pchar
        ; map scale under the chart
        ld b,12
        ld c,31
        call at_panel
        ld a,(map_scale)
        ld e,a
        ld d,0
        ld hl,ms_km
        add hl,de
        ld l,(hl)
        ld h,0
        ld b,2
        call pnum
        ld de,s_km              ; " KM"
        call pstr
        ; deck gun rounds under the chart table (Balázs 2026-12-16)
        ; (panel row 13 = SEG_VA row NICK_PROW, beside the ECHO lamp)
        ld a,SEG_VA
        ld (cur_p3),a
        out (0xB3),a
        ld b,(NICK_PROW&0x3FFF)/640
        ld c,29
        call at_panel
        ld de,d_gun
        call pstr
        ld a,(gun_ammo)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ret

; ---------------------------------------------------------------------
; Gun sight (Balázs 2026-12-16, his choice: a separate gun-sight view).
; G opens it on the surface: the bridge picture at X4 with a reticle; Z / X
; train it, up / down set the range on the sight (gs_rng, 25 m a step),
; SPACE fires (allies.asm sv_fire -> fire_gun).  G again, another view
; key, the chart or diving closes it.  The gun crew still corrects about
; 4 degrees of bearing; the range is the gunlayer's job now: a round set
; more than 60 m + range/16 off her range falls short or over, and the
; water column shows which (in front of her / behind her).
; ---------------------------------------------------------------------
; every game loop, A = map_on (code2); then radar.asm rad_keys with A
gs_keys:
        push af
        or a
        jp nz,.done
        ld a,(gs_on)
        or a
        jr z,.g
        ld a,(zoom)             ; left by another view key, or dived
        or a
        jr z,.x
        ld a,(sub_depth+1)
        cp 6
        jr nc,.x
        ld a,(bino)
        ld hl,ext_view
        or (hl)
        ld hl,view_mode
        or (hl)
        jr nz,.x
        ld hl,(gs_rng)          ; range on the sight: up / down
        ld de,25
        KEYTEST K_UP
        jr z,.nu
        add hl,de
.nu:    KEYTEST K_DOWN
        jr z,.nd
        or a
        sbc hl,de
.nd:    ld de,200               ; 200 .. 5500 m
        or a
        sbc hl,de
        jr nc,.n1
        ld hl,0
.n1:    add hl,de
        ld de,GUN_RANGE+1
        or a
        sbc hl,de
        jr c,.n2
        ld hl,-1
.n2:    add hl,de
        ld (gs_rng),hl
.g:     KEYHIT K_G
        jr z,.done
        ld a,(gs_on)
        or a
        jr nz,.x                ; G again: back to the bridge
        ld a,(sub_depth+1)
        cp 6
        jr c,.on
        ld de,m_gsurf
        ld a,3
        call post_msg
        jr .done
.on:    ld a,1
        ld (gs_on),a
        ld (zoom),a
        xor a
        ld (bino),a
        ld (ext_view),a
        jr .ff
.x:     ld a,40                 ; ~2 s: a reflex SPACE fires no torpedo
        ld (gs_lk),a
        xor a
        ld (gs_on),a
        ld (zoom),a
.ff:    ld a,2
        ld (force_full),a
        ld a,1
        ld (need_pal),a
.done:  ld hl,gs_lk
        ld a,(hl)
        or a
        jr z,.d0
        dec (hl)
.d0:    pop af
        jp rad_keys

; reticle and the set range (code2 gun_draw, page 3 = the drawing buffer)
gs_draw:
        ld b,HORIZON-6          ; horizontal hair across the centre line
        ld de,128
        ld hl,192
        ld a,3
        call hline
        ld hl,gs_fr             ; a thick frame: this is the gun sight, not
        ld b,4                  ; the bridge (Balázs)
.fr:    push bc
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,GS_FRC
        call fill_box
        pop hl
        inc hl
        inc hl
        pop bc
        djnz .fr
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld b,12
        ld c,4
        call at_rowcol
        ld de,y_gsight
        call pstr
        ld b,12
        ld c,24
        call at_rowcol
        ld hl,(gs_rng)
        ld b,4
        call pnum
        call .m
.ns:    ld a,(aid_aim)          ; aiming aid on: the range of the ship on the
        or a                    ; hair (aim.asm picks it, within 5 km)
        ret z
        ld a,(aim_best)
        inc a
        jr z,.sk
        ld ix,(aim_ix)
        ld (gs_last),ix
        ld b,24
        ld c,4
        call at_rowcol
        ld de,y_gdist
        call pstr
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld b,5
        call pnum
.m:     ld a,' '
        call pchar
        ld a,'M'
        jp pchar
.sk:    ld ix,(gs_last)         ; no range: that ship is sinking (Balázs)
        ld a,ixh
        or ixl
        ret z
        ld a,(ix+SH_TYPE)
        or a
        ret z
        ld a,(ix+SH_SEEN)
        dec a
        ret nz
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ret nz
        ld b,24
        ld c,4
        call at_rowcol
        ld de,y_gsink
        jp pstr
gs_last: dw 0                   ; the ship last ranged in the sight
GS_FRC  equ 3
; frame of the gun sight: y, height, x0, x1 (fill_box)
gs_fr:  db 0,4 : dw 0,320
        db VIEW_H-4,4 : dw 0,320
        db 4,VIEW_H-8 : dw 0,8
        db 4,VIEW_H-8 : dw 312,320

