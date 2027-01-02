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
        ld a,(sp_on)            ; special operations: ENTER
        or a
        call nz,gm_key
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
        ld a,0xFF
        jr z,.w
        ld a,0x20               ; (row -20, colour 1: extp.asm HROW)
.w:     ld b,a
        di
        ld a,(seg_x)
        out (0xB3),a
        ld a,b
        ld (ext_lew+0x4000),a
        ld hl,pa_st             ; the plane (air.asm) for code2's charts
        ld de,air_st+0x4000     ; and radar
        ld bc,5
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
        ld de,d_gun             ; "L:120 G:470" (EN "G:120 L:470"): the
        call pstr               ; Lewis rounds too (Balázs 2026-12-17)
        ld a,(gun_ammo)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,d_mg
        call pstr
        ld hl,(mg_rnd)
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
        dec a
        ld hl,ext_view
        or (hl)
        inc hl                  ; bino (vars.asm: right after ext_view)
        or (hl)
        ld hl,view_mode
        or (hl)
        jr nz,.st
        ld a,(sub_depth+1)
        cp 6
        jr c,.ok
.st:    call .x                 ; put away; G / J pressed on the chart (it closed
        jr .g                   ; just now) still open a sight (BUILD 360)
.ok:    ld a,(gs_on)            ; Lewis sight: up / down raise / lower the
        dec a                   ; ring sight (mg_ay = its row)
        jr z,.gun
        ld hl,mg_ay
        KEYTEST K_UP
        jr z,.mu
        ld a,(hl)
        cp 14
        jr c,.mu
        dec (hl)
.mu:    KEYTEST K_DOWN
        jr z,.g
        ld a,(hl)
        cp HORIZON-3
        jr nc,.g
        inc (hl)
        jr .g
.gun:   ld hl,(gs_rng)          ; range on the sight: up / down
        ld de,25
        KEYTEST K_UP
        jr z,.nu
        add hl,de
.nu:    KEYTEST K_DOWN
        jr z,.nd                ; (carry is 0 all the way)
        sbc hl,de
.nd:    ld de,200               ; 200 .. 5500 m
        sbc hl,de
        jr nc,.n1
        ld hl,0
.n1:    add hl,de
        ld de,GUN_RANGE+1
        sbc hl,de
        jr c,.n2
        ld hl,-1
.n2:    add hl,de
        ld (gs_rng),hl
.g:     ld hl,.done
        push hl
        ld c,1                  ; G: gun sight, J: Lewis sight (Balázs
        KEYHIT K_G              ; 2026-12-17: "hasonlóan a löveghez")
        jr nz,.k
        inc c
        KEYHIT K_J
        ret z
.k:     ld a,(gs_on)
        cp c
        jr z,.x                 ; the same key again: back to the bridge
        ld a,(sub_depth+1)
        cp 6
        jr c,.on
        ld de,m_gsurf
        ld a,3
        jp post_msg
.on:    ld a,c
        ld (gs_on),a
        ld a,1
        ld (zoom),a
        ld hl,0                 ; ext_view and bino
        ld (ext_view),hl
        jr .ff
.x:     ld a,40                 ; ~2 s: a reflex SPACE fires no torpedo
        ld (gs_lk),a
        xor a
        ld (gs_on),a
        ld a,(bino)             ; B put the sight away: the binoculars are X4
        ld (zoom),a             ; (until BUILD 358 they came up at X1)
.ff:    ld a,2
        ld (force_full),a
        dec a
        ld (need_pal),a
        ret
.done:  ld hl,gs_lk
        ld a,(hl)
        or a
        jr z,.d0
        dec (hl)
.d0:    pop af
        jp rad_keys

; reticle and the set range (code2 gun_draw, page 3 = the drawing buffer)
gs_draw:
        ; the gun from behind, as the layer sees it (Balázs): the barrel
        ; tapers from the breech up to the muzzle; it rises with the range.
        ; Lewis sight: its barrel jacket points at the ring sight.
        ld a,(gs_on)
        dec a
        ld a,(mg_ay)            ; (row 56 .. 76: it rises with the ring)
        srl a
        add a,50
        jr nz,.mz
        ld hl,(gs_rng)
        ld a,HORIZON+22
        sub h                   ; muzzle row: range / 256 higher
.mz:    ld (gs_mz),a
        ld b,a
.bl:    push bc
        ld a,b
        ld hl,gs_mz
        sub (hl)
        rrca                    ; half width 2 + (row - muzzle) / 4
        rrca
        and 63
        add a,2
        call gs_w
        push hl
        push de
        ld a,1
        call hline
        pop de
        pop hl
        pop bc
        push bc
        dec hl                  ; grey, the right edge in the shade (Balázs
        dec hl                  ; 2026-12-26: "nappal nagyon rosszul látszik")
        ld a,2
        call hline
        pop bc
        inc b
        ld a,b
        cp 100
        jr c,.bl
        xor a
        ld (gs_rb),a
        ld a,(gs_on)
        dec a
        ld hl,gs_gbx            ; breech, cradle, telescope
        ld de,gd_fl
        jr z,.bx
        ld hl,gs_lbx            ; drum magazine, receiver, grips
        call gs_bx
        ld a,(mg_ay)            ; the ring sight round the aim point
        sub 13
        ld (gs_rb),a
        ld hl,gs_ring
        ld de,mg_fl
.bx:    push de
        call gs_bx
        pop hl
        ld a,(hl)               ; muzzle flash (fire_gun / subq.asm mq)
        or a
        jr z,.nf
        dec (hl)
        ld a,(gs_mz)
        ld b,a
        ld c,9                  ; a ragged tongue of fire, wide at the muzzle
.mf:    push bc                 ; (Balázs 2026-12-27; it was a white box)
        call rnd
        and 3
        add a,c
        call gs_w
        ld a,3
        call hline
        pop bc
        dec b
        dec c
        jr nz,.mf
        ld a,(gs_on)            ; Lewis: tracers stream up through the ring
        dec a
        jr z,.nf
        ld a,(frame_cnt)
        cpl
        and 3
        ld hl,mg_ay
        add a,(hl)
        sub 10
        ld b,a
.tr:    push bc
        ld c,2
        ld de,157
        ld hl,163
        ld a,3
        call fill_box
        pop bc
        ld a,b
        add a,5
        ld b,a
        ld hl,gs_mz
        cp (hl)
        jr c,.tr
.nf:
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ; texts beside the breech, below the horizon: nothing stands in front of
        ; the ship (Balázs 2026-12-27: "A szöveg kitakarja a vitorlát")
        ld bc,100*256+2
        call at_rowcol
        ld de,y_gsight
        call pstr
        ld a,(gs_on)
        dec a
        jp nz,mt_air            ; Lewis sight: range + bearing (air.asm)
        call .rl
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
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
.pd:    push hl
        call .r24
        ld de,y_gdist
        call pstr
        ld bc,109*256+27
        call at_rowcol
        pop hl
.p5:    ld b,4
        call pnum
.m:     ld a,' '
        call pchar
        ld a,'M'
        jp pchar
.r24:   ld bc,100*256+27
        jp at_rowcol
.rl:    ld bc,109*256+2
        jp at_rowcol
.sk:    ld ix,(gs_last)         ; no range: that ship is sinking (Balázs)
        ld a,(ix+SH_TYPE)
        or a
        ret z
        ld a,(ix+SH_SEEN)
        dec a
        ret nz
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ret nz
        call .r24
        ld de,y_gsink
        jp pstr
; DE = 160 - A, HL = 160 + A
gs_w:   ld d,a
        add a,160
        ld l,a
        ld a,160
        sub d
        ld e,a
        ld d,0
        ld h,d
        ret
; boxes from HL: row (+ gs_rb), height, x0, x1, colour; row 0 ends
gs_bx:  ld a,(hl)
        or a
        ret z
.rb:    add a,0
        ld b,a
        inc hl
        ld c,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,0
        ld a,(hl)
        inc hl
        push hl
        ld h,(hl)
        ld l,a
        ld a,h
        ld h,d
        cp 3                    ; white: dark while something burns (the ring
        call z,aim_pen          ; sight would flicker as the flames)
        call fill_box
        pop hl
        inc hl
        jr gs_bx
; the 12-pdr: breech, cradle and pedestal, the layer's telescope sight
gs_gbx: db 114,14,116,204,2,  100,28,140,180,1,  101,27,140,177,2
        ; telescope (Balázs 2026-12-21: more realistic than the grey bar):
        ; a tube along the barrel, narrowing towards the horizon, a light
        ; stripe on its top, the bracket on the breech and the
        ; rubber eyecup nearest to the layer
        db 92,4,125,129,2,  96,5,123,131,2,  92,9,125,126,3
        db 103,3,131,141,1,  101,6,117,135,1,  103,2,123,129,2,  0
; the Lewis from behind: drum magazine, receiver, the two spade grips
gs_lbx: db 94,6,132,188,2,  100,12,150,170,2
        db 110,8,140,146,2,  110,8,174,180,2,  0
; the ring sight, radius 11 round (160, gs_rb + 13), and its bead
gs_ring: db 2,1,154,166,3,  24,1,154,166,3,  8,11,148,150,3,  8,11,170,172,3
        db 4,3,150,153,3,  4,3,167,170,3,  19,3,150,153,3,  19,3,167,170,3
        db 12,2,159,161,3,  0
gs_rb   equ gs_bx.rb+1
gs_last: dw ships                   ; the ship last ranged in the sight
gs_mz:  db 0                    ; muzzle row of the big gun

