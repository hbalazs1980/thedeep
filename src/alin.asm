; =====================================================================
;  alin: friendly units and Italian submarines at the start of a mission: read
;  over mis_tab (free there until air_load) and called by brfl.asm al_go.
;  (Out of extp.asm in BUILD 313, for the depth charges of the outside view.)
; =====================================================================
alin:
        call al_ini
        jp es_init
al_ini:
        xor a
        ld (fk_eng),a
        ld (fk_out),a           ; career and free patrol set MR_FLAGS
        ld ix,ships+ALLY_SLOT*SH_SIZE
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS
        rrca
        jr z,.fk
        ld b,a
        ld c,0                  ; index on the patrol line
.sl:    push bc
        ld a,T_ALLYSUB
        ld (ix+SH_TYPE),a
        ld a,TY_HP
        call ty_get
        ld (ix+SH_HP),a
        ld (ix+SH_STATE),AS_WAIT
        ld (ix+SH_DROPS),8      ; torpedoes on board
        ld a,c
        ld (ix+SH_TONS),a       ; name index
        ; patrol line across the convoy route, 10 km apart, centred on the map
        ld a,c
        ld l,a
        ld h,0
        ld de,10000
        call mul_hl_de
        ld de,22000
        add hl,de               ; across: 22000, 32000, 42000
        ex de,hl
        ld hl,32000             ; along: middle of the area
        ld a,(mis_rec+MR_CDIR)
        cp 2
        jr c,.ew
        ex de,hl                ; N-S route: line runs west-east
.ew:    ld (ix+3),l
        ld (ix+4),h
        ld (ix+6),e
        ld (ix+7),d
        ld (ix+SH_OFFX),l
        ld (ix+SH_OFFX+1),h
        ld (ix+SH_OFFY),e
        ld (ix+SH_OFFY+1),d
        call rnd
        ld (ix+SH_HEAD),a
        ld (ix+SH_THEAD),a
        ld (ix+SH_PING),a
        ld de,SH_SIZE
        add ix,de
        pop bc
        inc c
        djnz .sl
.fk:    ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        ret z
        ; Force K: a light cruiser and a destroyer waiting in Grand Harbour
        ld a,T_CRUISER
        ld c,3
        call .fku
        ld a,T_ALLYDD
        ld c,4
.fku:   ld (ix+SH_TYPE),a
        ld a,c
        ld (ix+SH_TONS),a
        ld a,TY_HP
        call ty_get
        ld (ix+SH_HP),a
        ld (ix+SH_STATE),AS_WAIT
        ld hl,PORT_X+1200
        ld a,c
        cp 4
        jr nz,.fx
        ld hl,PORT_X+2200
.fx:    ld (ix+3),l
        ld (ix+4),h
        ld hl,PORT_Y-600
        ld (ix+6),l
        ld (ix+7),h
        ld (ix+SH_HEAD),64
        ld (ix+SH_THEAD),64
        ld de,SH_SIZE
        add ix,de
        ret

es_init:
        ld a,(mis_rec+MR_FLAGS) ; DMG: depth-charged before the start
        rla
        jr nc,.nd
        ld hl,sec_cond+1
        ld (hl),45              ; tower
        inc hl
        inc hl
        ld (hl),38              ; engine room
        inc hl
        inc hl
        ld (hl),52              ; hull
        call dmg_recalc
.nd:    ld a,(mis_rec+MR_FLAGS)
        and F_ESUB|F_ESUB2
        ret z
        ld b,1
        cp F_ESUB|F_ESUB2
        jr nz,.one
        inc b
.one:   ld ix,ships+(MAX_SHIPS-2)*SH_SIZE
.l:     ld a,(ix+SH_TYPE)
        or a
        jr nz,.n
        push bc
        call es_place
        pop bc
        dec b
        ret z
.n:     ld de,-SH_SIZE
        add ix,de
        ld a,ixl
        cp low (ships+(ALLY_SLOT-1)*SH_SIZE)
        jr nz,.l
        ret
; IX = free slot: an Italian boat 10+ km from us, surfaced, heading for a waypoint
es_place:
        ld (ix+SH_TYPE),T_ESUB
        ld (ix+SH_HP),1
        ld (ix+SH_DROPS),4
        ld (ix+SH_TONS),9       ; hundreds of tons (Adua class ~700 t surfaced)
        ld (ix+SH_OFFY),40
.try:   call esi_rnd
        ld (ix+3),e
        ld (ix+4),d
        call esi_rnd
        ld (ix+6),e
        ld (ix+7),d
        call obj_delta
        call approx_dist
        ld a,h
        cp 10000/256
        jr c,.try
        call esi_rnd            ; its first waypoint (subd.asm es_way, es_rnd:
        ld (ix+SH_TX),e         ; another segment)
        ld (ix+SH_TX+1),d
        call esi_rnd
        ld (ix+SH_TY),e
        ld (ix+SH_TY+1),d
        ret
esi_rnd:
        call rnd
        ld e,a
        call rnd
        and 0xBF
        add a,0x20
        ld d,a
        ret

