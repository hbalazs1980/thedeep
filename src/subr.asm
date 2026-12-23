; =====================================================================
;  subr: in-game overlay in SEG_VA after the message row (page 3 WIN+0x2F20
;  .. 0x2FFF; the message row ends at 0x2F1F, video_init clears SEG_VA only
;  up to there).  DAT entry subr, loaded with subc (subc_load), run only
;  through air.asm fq_hl (page 2 = code3 + airc, page 3 = SEG_VA).  No
;  drawing, no text here; post_msg only as a tail jump.
; =====================================================================
; a friendly ship within 20 km for the plane to bomb (from air.asm ar_pick,
; 2026-12-17 for room) -> pa_tgt = slot + 1, or 0
ar_pk:
        call rnd
        and 15
        ld c,a                  ; start the search at a random slot
        ld b,MAX_SHIPS
.l:     push bc
        ld a,c
        inc a
        ld (pa_tgt),a
        call .ok
        pop bc
        jr c,.y
        inc c
        res 4,c                 ; MAX_SHIPS = 16
        djnz .l
        xor a                   ; none (ar_pick reads pa_tgt)
        ld (pa_tgt),a
        ret
.y:     ld a,(pa_tgt)
        or a
        ret
.ok:    call ar_ship            ; carry: a friend at sea within 20 km
        ld a,(ix+SH_TYPE)
        cp T_ALLYSUB
        jr c,.no
        cp T_ALLYDD+1
        jr nc,.no
        cp T_ALLYSUB
        jr z,.s
        ld a,(ix+SH_STATE)      ; Force K: not while in harbour
        cp AS_WAIT
        jr z,.no
.s:     ld a,(ix+SH_STATE)
        cp ST_SINK
        jr z,.no
        ld l,(ix+3)
        ld h,(ix+4)
        ld de,(sub_x)
        call ar_n20
        ret nc
        ld l,(ix+6)
        ld h,(ix+7)
        ld de,(sub_y)
        jp ar_n20
.no:    or a
        ret

; A = mission phase (was help.asm mis_phase; result in mp_res, run via zq_hl)
mp_x:   call mp_b
        ld (mp_res),a
        ret
mp_b:
        ld ix,ships
        ld b,MAX_SHIPS
.l:     ld a,(ix+SH_TYPE)
        or a
        jr z,.n
        ld a,(ix+SH_SEEN)
        or (ix+SH_STATE)        ; or it hunts us (ST_HUNT; a sinking one is not
        jr z,.n                 ; counted by en_near)
        ld a,(ix+SH_DIST+1)
        cp 9000/256
        jr nc,.n
        call en_near            ; help.asm: any ship of the convoy
        jr z,.n
        ld a,(game_mode)
        cp GM_FREE
        jr z,.atk
        ld a,(mis_rec+MR_TYPE)
        cp MT_RECON
        ld a,2
        ret z
.atk:   ld a,1
        ret
.n:     ld de,SH_SIZE
        add ix,de
        djnz .l
        call wp_pos             ; on the way to the patrol point?
        ld a,0
        ret c
        ld bc,(sub_x)           ; there (within 2 km): it is done
        call .nr
        jr nc,.far
        ex de,hl
        ld bc,(sub_y)
        call .nr
        jr nc,.far
        xor a
        ld (mis_rec+MR_CFG),a
        ret
.far:   ld a,7
        ret
.nr:    or a                    ; carry: |HL - BC| < 2000
        sbc hl,bc
        call abs_hl
        ld bc,2000
        or a
        sbc hl,bc
        ret

