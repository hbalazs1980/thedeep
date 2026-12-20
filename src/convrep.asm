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

; TAB chart: our torpedoes as white, the enemy's as red 5 x 5 discs (Balázs 2026-12-19; not real,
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
        sub 2
        jr nc,.y
        xor a
.y:     ld c,5
        call ml_mark
        ld a,(ix+11)            ; bit 7: an enemy torpedo -> red (3),
        rlca                    ; ours white (2) (Balázs 2026-12-20)
        ld a,2
        adc a,0
        ld bc,0x0201            ; a filled 5 x 5 disc (his wish: not a square
        push af                 ; like a merchant's mark)
        call mk_box
        pop af                  ; (fill_box loses A)
        ld bc,0x0102
        call mk_box
.p:     pop ix
.n:     pop bc
        ld de,TP_SIZE
        add ix,de
        djnz .l
        jp map_air

; end of scr_close (A = 0): a page or the TAB chart wiped the message row,
; so the next post of the same message must print it again in full; the
; repeated convoy report showed only " 028°" (Balázs 2026-12-19).
; pm_col 0 never matches a colour (1..3): post_msg takes its .new path.
scr_cl2:
        ld (pm_col),a
        jp status_bar

