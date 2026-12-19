; =====================================================================
;  repeated convoy radio report (called from ships.asm convoy_tick; page 0/1
;  after the tables: the code before them is full)
; =====================================================================
; a new convoy report 30 game minutes after the last one, until a convoy
; ship is within 9 km (chart, hydrophone; Balázs 2026-12-19: he sailed past
; the convoy of mission 2 with only the first report); not in KIKÉPZÉS
conv_rep:
        ld hl,(rc_t)            ; L = minute, H = hour, bit 7: reported
        bit 7,h
        ret z
        ld a,(game_mode)
        or a
        ret z
        ld a,(clk_min)
        sub l
        jr nc,.p
        add a,60
.p:     cp 30
        ret nz
        ld ix,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_DIST+1)
        cp 35                   ; < 8960 m: found
        ret c
.n:     add ix,de
        djnz .l
        jp msg_convoy

; TAB chart: our torpedoes as white 3 x 3 dots (Balázs 2026-12-19; not real,
; so only with SETTINGS CHART CONTACTS on), then the plane (weapons.asm).
; Called from view2.asm (code2 is full).
map_tp:
        ld a,(aid_map)
        or a
        jp z,map_air
        ld ix,torps
        ld b,MAX_TORP
.l:     push bc
        ld a,(ix+0)
        or a
        jr z,.n
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
        push ix
        call map_xy
        jr c,.p
        ld (mk_x),de
        ld a,b
        ld (mk_y),a
        sub 1
        jr nc,.y
        xor a
.y:     ld c,3
        call ml_mark
        ld bc,0x0101
        ld a,2
        call mk_box
.p:     pop ix
.n:     pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .l
        jp map_air

; new torpedo's flags in C (torp.asm fire; moved here, code2 is full;
; torp.asm rolls the dud bit first and passes B = 4 + 4 * difficulty:
; easy ~1.6%, normal ~3%, hard ~4.7%, Balázs 2026-12-19)
; bit0 dud (10%), bit1 erratic (B/256, + 3% per sea state if shallow,
; + up to 10% with the torpedo room wrecked), bit2 deep
tp_flags:                       ; C = bit0 (dud) on entry
        ld a,(tdepth)           ; B = base chance (difficulty)
        or a
        jr z,.sh
        set 2,c
        jr .er
.sh:    ld a,(sea_state)
        add a,a
        add a,a
        add a,a
        add a,b
        ld b,a
.er:    ld a,100                ; damaged torpedo room (bow section):
        ld hl,sec_cond          ; + (100 - cond) / 4, up to ~10% more
        sub (hl)                ; (Balázs, 2026-12-19)
        jr c,.e0
        srl a
        srl a
        add a,b
        ld b,a
.e0:    call rnd
        cp b
        jr nc,.ne
        set 1,c
.ne:    ret

; end of scr_close (A = 0): a page or the TAB chart wiped the message row,
; so the next post of the same message must print it again in full; the
; repeated convoy report showed only " 028°" (Balázs 2026-12-19).
; pm_col 0 never matches a colour (1..3): post_msg takes its .new path.
scr_cl2:
        ld (pm_col),a
        jp status_bar
