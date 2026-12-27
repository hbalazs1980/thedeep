; ---------------------------------------------------------------------
; Who notices our torpedo (code3; torp.asm calls these through yc_hl).
; Balázs 2026-12-27: "Miert van az hogy ha egy rombolora torpedot lovok,
; azonnal eszrevesz?": until BUILD 315 every escort within 5 km knew our place
; for 60 s after a shot and for 30 s after a hit.  Now, the same in the PC and
; Amiga versions (chances easy / normal / hard, Balázs: "a nehézségi szint
; növelésével nőjön a valószínűség"):
;  the launch: an escort within 1200 m (rough weather: less) running below 10
;   knots hears it, 25 / 50 / 75%;
;  the track of bubbles, every second: within 400 m 3 / 6 / 9% by day, half of
;   that in poor visibility (< 5 km), at night within 200 m 0.4 / 1.2 / 1.6%;
;  whoever noticed turns on us (contact): towards the start of the track, and
;   that also combs it;
;  a hit: the cruising escorts within 5 km search around a point 500 .. 2400 m
;   back along the track.  A miss nobody saw alerts nobody.
; Gunfire is as before: heard within 5 km (fired_t).
; ---------------------------------------------------------------------
; IX = ship -> carry: a cruising escort, not deaf from our decoy.  Keeps BC, DE, HL
esc_free:
        ld a,(ix+SH_TYPE)
        or a
        ret z
        ld a,TF_ESCORT
        call ty_flag
        ret z
        ld a,(ix+SH_STATE)
        cp ST_CRUISE+1
        ret nc
        ld a,(ix+SH_LOST)
        cp 100
        ret

; DE = how far the tube is heard -> carry, IX = the escort that heard it
ear_tube:
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        push de
        call esc_free
        jr nc,.n
        ld a,(ix+SH_SPD+1)
        cp 10
        jr nc,.n
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        sbc hl,de               ; (carry set: a metre less)
        jr nc,.n
        call rnd
        and 3
        ld c,a
        ld a,(difficulty)
        cp c
        jr nc,.y
.n:     pop de
        ld bc,SH_SIZE
        add ix,bc
        pop bc
        djnz .l
        or a
        ret
.y:     pop de
        pop bc
        scf
        ret

; every second, IY = ship, DE = metres to our torpedo (< 512) -> carry: seen
wake_see:
        ld a,(tod_idx)          ; night as in is_night (land.asm)
        cp 10
        jr c,.ng
        cp 41
        jr nc,.ng
        ld a,(cur_vis+1)
        cp 20
        ld a,3
        jr c,.r
        add a,a
        jr .r
.ng:    ld a,d                  ; within 200 m
        or a
        ret nz
        ld a,e
        cp 200
        ret nc
        xor a
.r:     ld hl,difficulty
        add a,(hl)
        ld hl,-400
        add hl,de
        ccf
        ret nc                  ; 400 m or more
        ld e,a
        ld d,0
        ld hl,wk_tab
        add hl,de
        call rnd
        cp (hl)
        ret nc
        push ix
        push iy
        pop ix
        call esc_free
        pop ix
        ret
wk_tab: db 1,3,4                ; night: easy, normal, hard (of 256, a second)
        db 4,8,12               ; poor visibility
        db 8,15,23              ; day

; IX = our torpedo, just gone up: back along its track by 4 .. 19 x 127 m,
; there the escorts search
hit_alarm:
        ld hl,cld_bb            ; clouds and the column are grey beside the flash
        ld b,12                 ; from its first picture on (fire.asm fire_pal)
.g:     ld (hl),2
        inc hl
        djnz .g
        ld a,(ix+8)
        add a,128
        ld (ix+8),a
        call rnd
        and 15
        add a,4
        ld b,a
.b:     push bc
        ld hl,0x7F00
        ld a,(ix+8)
        call move_obj
        pop bc
        djnz .b
        push ix
        pop iy
        ld ix,ships
        ld b,MAX_SHIPS
.l:     push bc
        call esc_free
        jr nc,.n
        ld a,(ix+SH_DIST+1)
        cp 20                   ; 5 km
        jr nc,.n
        ld e,(iy+3)
        ld d,(iy+4)
        call .j
        ld (ix+SH_TX),l
        ld (ix+SH_TX+1),h
        ld e,(iy+6)
        ld d,(iy+7)
        call .j
        ld (ix+SH_TY),l
        ld (ix+SH_TY+1),h
        xor a
        ld (ix+SH_TIMER),a
        ld (ix+SH_LOST),a
        inc a
        ld (ix+SH_STATE),a      ; ST_HUNT
.n:     ld bc,SH_SIZE
        add ix,bc
        pop bc
        djnz .l
        ret
.j:     call rnd                ; +- 256 m
        ld l,a
        add a,a
        sbc a,a
        ld h,a
        add hl,hl
        add hl,de
        ret
