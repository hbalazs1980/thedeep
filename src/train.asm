; =====================================================================
;  KIKÉPZÉS (training): lessons, steps, the lesson menu and the end page
;  (code3).  A lesson is a range of steps (les_tab); each step shows its
;  task (t_N) and, a few seconds later, a hint (u_N), by turns.  '@'+letter
;  in the texts is a game key (action 'A'+n), written with the player's own
;  key (keys.asm tut_fmt).
; =====================================================================
TUT_N   equ 56
TUT_HOME equ 33                 ; return to harbour (navigator's distance)
TUT_GUN equ 34                  ; weapons lesson: gun target, then the aircraft
TUT_AIR equ 36
TUT_JU88 equ 40                 ; aircraft lesson: a fast Ju 88 after the CANT
TUT_ETP equ 54                  ; lesson 10: the sinking boat's last torpedo
TUT_FLT equ 46                  ; fleet lesson: the target ship after the status report
TUT_SHIP equ 30                 ; the target ship turns up at this step (periscope up)
TUT_EXT equ 15                  ; the outside-view step (sim.asm sets tut_flag)
TUT_HLP equ 8                   ; lesson 1: H task and hint page (help.asm sets tut_flag)
; TAB chart (view2.asm, chart aids on): DE = px, B = py of the harbour
; mark -> its distance and bearing written just right of it
port_map:
        ld a,b
        rrca
        rrca
        rrca
        and 31
        ld b,a
        ld a,e
        add a,6
        rrca
        rrca
        rrca
        and 31
        cp 15                   ; 12 characters: keep it on the chart
        jr c,.c
        ld a,14
.c:     ld c,a
        push ix
        call at_panel
        ld hl,ps_buf
        call port_str
        ld de,ps_buf
        call pstr
        pop ix
        ret
; bridge / binoculars label row (lbl.asm, not in the title demo), CHART
; CONTACTS on: columns 23..39 = "D:12,4 KM 225° X1" (Balázs 2026-12-20:
; "D: ..." short, so X1 / X4 stays, moved to columns 38..39)
; -> NZ: done; Z: lbl.asm draws X1 / X4 at column 33
; T: time warp one step up (X32 -> X1 again), ERASE: one step down
; (Balázs 2026-12-19); from X1 it goes round to X32 (2026-12-22) -> C: changed (sim.asm shows it on the panel); code3 (sim.asm calls it with yc_hl, flags kept)
ts_keys:
        ld hl,time_scale
        KEYHIT K_ERASE
        jr nz,.dn
        KEYHIT K_T
        ret z
        ld a,(hl)
        inc a
        cp 5
        jr c,.st
        xor a
.st:    ld (hl),a
        scf                     ; C: changed (KEYHIT's AND / OR A clear it)
        ret
.dn:    ld a,(hl)
        dec a
        jp p,.st
        ld a,4                  ; X1: round to X32, like T from X32 to X1
        jr .st                  ; (Balázs 2026-12-22)

; outside view (view2.asm render_ext, before our hull, through yc_hl): a ship within
; 160 m is a dark hull at the surface, 80 m long (3 px/m like our boat),
; 3 m above and 5 m below the water (the bottom 56 m long), where it is along our hull (our bow
; is to the right) (Balázs 2026-12-21: "felettünk ment el egy hajó. Ez
; legyen látható oldalnézetben.")
ext_ships:
        ld a,(ext_ys)
        cp VIEW_H-15
        ret nc                  ; the surface is not in the picture
        ld (.ys+1),a
        ld a,(sub_depth+1)      ; true scale (3 rows per metre both ways); shallower
        sub 14                  ; than 14 m only a ship within 45 m, which is one
        sbc a,a                 ; that rams us (ships.asm ship_ram): a ship beside
        and 45-160              ; us must not seem to touch our tower
        add a,160
        ld (.c+1),a
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        or a
        jr nz,.n
        ld a,(ix+SH_DIST)
.c:     cp 160
        jr nc,.n
        ld a,(sub_head+1)
        ld c,a
        ld a,(ix+SH_BRG+1)
        sub c
        call cos_a              ; (sin_a uses HL)
        ld l,(ix+SH_DIST)
        ld h,0
        ld e,l
        ld d,h
        add hl,hl
        add hl,de               ; 3 px per metre
        call mulsin             ; HL = px along our hull (signed)
        ld de,160
        add hl,de
        ld (.cx+1),hl           ; the ship's centre column
        ld hl,ext_shp
.r:     ld a,(hl)               ; first row (from the surface), 0x80 = end
        cp 0x80
        jr z,.n
.ys:    add a,0                 ; rows above 0 wrap to >= 200: hline skips them
        ld b,a
        inc hl
        ld c,(hl)               ; rows
        inc hl
        ld a,(hl)               ; x0 from the centre (signed)
        inc hl
        push hl
        ld l,a
        add a,a
        sbc a,a
        ld h,a
.cx:    ld de,0
        add hl,de
        ex de,hl                ; DE = x0
        pop hl
        ld a,(hl)               ; width
        inc hl
        push hl
        ld l,a
        ld h,0
        add hl,de               ; HL = x1 (hline clips both)
        ld a,1
        call fill_box
        pop hl
        jr .r
.n:     pop bc
        ld de,SH_SIZE
        add ix,de
        djnz .l
        ret
; side profile of a freighter, 80 m = 240 px, 3 rows per metre, bow to the right:
; first row from the surface, rows, x0 from the centre, width (Balazs 2026-12-21:
; "lehetne részletesebb, mert most 2 db téglalapból áll")
ext_shp:
        db -9, 9, -116, 230     ; hull above the water (3 m freeboard)
        db -14, 5, 84, 36       ; forecastle, the stem rises
        db -13, 4, -120, 30     ; poop
        db 0, 9, -116, 228      ; hull under the water
        db 9, 6, -96, 200       ; bottom: the keel at 5 m, bow and stern cut away
        db 3, 10, -122, 8       ; rudder
        db -21, 12, -26, 50     ; bridge house
        db -27, 6, -14, 30      ; wheelhouse
        db -42, 21, -24, 11     ; funnel, on the bridge house
        db -57, 48, 56, 3       ; foremast, down to the deck
        db -54, 45, -78, 3      ; mainmast, down to the deck
        db -17, 8, 84-58, 2     ; cargo king posts by the hatches (no yards:
        db -17, 8, -54, 2       ; Balazs: "mintha 2 feszület lenne")
        db 0x80

port_lbl:
        ld a,(sub_depth+1)
        cp 6
        jr nc,.no               ; periscope / hydrophone
        ld a,(gs_on)            ; gun sight: its range is in that place
        dec a                   ; (Balázs saw "D2050 MKM", 2026-12-21)
        jr z,.no
        ld a,(aid_map)
        or a
        ret z
        ld hl,pl_z              ; the text: every 8th loop or on a zoom change
        ld a,(zoom)             ; (atan2, divisions: 8% of a calm picture)
        cp (hl)
        ld (hl),a
        jr nz,.mk
        ld a,(loop_cnt)
        and 7
        jr z,.mk
        ld a,(lbl_on)           ; see-through labels are drawn every time
        dec a
        jr nz,.dr
        ld hl,pl_n              ; both view buffers have it already
        cp (hl)
        jr z,.ok
        dec (hl)
        jr .dr
.mk:    ld a,1
        ld (pl_n),a
        ld hl,ps_buf
        ld (hl),'D'
        inc hl
        ld (hl),':'
        inc hl
        push ix
        call port_str           ; HL ends on its 0
        pop ix
.pd:    ld a,l                  ; spaces up to 15 characters
        cp low (ps_buf+15)
        jr z,.pe
        ld (hl),' '
        inc hl
        jr .pd
.pe:    ld (hl),'X'
        inc hl
        ld a,(zoom)
        or a
        ld a,'1'
        jr z,.z
        ld a,'4'
.z:     ld (hl),a
        inc hl
        ld (hl),0
.dr:    ld b,12
        ld c,23
        call at_rowcol
        ld de,ps_buf
        call pstr
.ok:    or 1
        ret
.no:    ld a,0xFF               ; written again when it is back
        ld (pl_z),a
        inc a
        ret
ps_deg: dw 0
; HL = buffer -> "12,4 KM 225°",0: the harbour's distance and bearing
port_str:
        push hl
        ld hl,(sub_y)           ; in 2 m units: 64 km fits in 16 bits
        srl h
        rr l
        ex de,hl
        ld hl,PORT_Y/2
        or a
        sbc hl,de               ; dy, south +
        push hl
        ld hl,(sub_x)
        srl h
        rr l
        ex de,hl
        ld hl,PORT_X/2
        or a
        sbc hl,de
        ex de,hl                ; DE = dx, east +
        pop hl
        push de
        push hl
        call atan2
        ld a,h
        call deg_from_byte
        ld (ps_deg),hl
        pop hl
        pop de
        call approx_dist        ; the same distance as dock_check
        ld de,500               ; under 1 km: metres (Balazs)
        push hl
        or a
        sbc hl,de
        pop hl
        jr nc,.km
        add hl,hl
        call utoa
        pop hl
        ld de,num_buf
        ld b,5
.mi:    ld a,(de)
        inc de
        cp ' '
        jr z,.ms
        ld (hl),a
        inc hl
.ms:    djnz .mi
        ld de,ps_m
        jr .un
.km:    ld de,50
        call div16              ; tenths of a km
        call utoa
        pop hl
        ld de,num_buf
        ld b,3
.i:     ld a,(de)
        inc de
        cp ' '
        jr z,.is
        ld (hl),a
        inc hl
.is:    djnz .i
        ld a,(de)
        inc de
        cp ' '
        jr nz,.u
        ld a,'0'
.u:     ld (hl),a
        inc hl
        ld a,(lang)
        or a
        ld a,','
        jr z,.c
        ld a,'.'
.c:     ld (hl),a
        inc hl
        ld a,(de)
        ld (hl),a
        inc hl
        ld de,s_km
.un:    call ps_cp
        ld (hl),' '
        inc hl
        push hl
        ld hl,(ps_deg)
        call utoa
        pop hl
        ld de,num_buf+2
        ld b,3
.d:     ld a,(de)
        inc de
        cp ' '
        jr nz,.d1
        ld a,'0'
.d1:    ld (hl),a
        inc hl
        djnz .d
        ld (hl),FONT_DEG
        inc hl
        ld (hl),0
        ret
; copy the string DE to HL, HL ends on its 0
ps_m:   db " M",0
ps_cp:  ld a,(de)
        ld (hl),a
        or a
        ret z
        inc hl
        inc de
        jr ps_cp
; new torpedo's flags in C (torp.asm fire_torpedo via yc_hl): bit0 dud 5%, bit1
; erratic: easy 0.8%, normal 1.6%, hard 2.3%, + 1.6% per sea state if set
; shallow, + up to 5% with the torpedo room wrecked; bit2 set deep.  Half of
; what it was before BUILD 304; SETTINGS: TORPEDÓHIBÁK (tf_on) switches both
; faults off (Balázs 2026-12-25: three of eight went wrong)
tp_flags:
        ld c,0
        ld a,(tdepth)
        or a
        jr z,.s
        set 2,c
.s:     ld a,(tf_on)
        or a
        ret z
        call rnd
        cp 13
        jr nc,.nd
        inc c                   ; bit 0
.nd:    ld a,(difficulty)
        add a,a
        add a,2
        ld b,a
        bit 2,c
        jr nz,.er
        ld a,(sea_state)
        add a,a
        add a,a
        add a,b
        ld b,a
.er:    ld a,100                ; the bow section's damage / 8
        ld hl,sec_cond
        sub (hl)
        jr c,.e0
        srl a
        srl a
        srl a
        add a,b
        ld b,a
.e0:    call rnd
        cp b
        ret nc
        set 1,c
        ret

ps_buf: ds 19
