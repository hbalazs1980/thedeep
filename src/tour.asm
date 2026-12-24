; =====================================================================
;  tutorial tours, page 0/1 part: trigger and loader.  The engine
;  (src/tourc.asm) and the texts (tools/tours.py) live in the DAT and are
;  loaded over tx_block (code3) only while a tour runs.
;  Tours: 0+1 panel (two parts, the first chains into the second),
;  2 bridge, 3 binoculars, 4 full chart, 5 outside view, 6 periscope,
;  7 hydrophone.  tr_seen: one bit per tour shown.
; =====================================================================
; from tut_tick (sim tick, tutorial running): start the tour of the view
; that is on screen if it has not been shown yet (after ~2 s on it)
tour_check:
        ld a,(tr_seen)
        rra
        ld b,0
        jr nc,.cand             ; the panel first
        ld b,4
        ld a,(map_on)
        or a
        jr nz,.cand
        inc b
        ld a,(ext_view)
        dec a                   ; 1 = outside view (2, 3: radar)
        jr z,.cand
        ld b,3
        ld a,(bino)
        or a
        jr nz,.cand
        ld b,7
        ld a,(view_mode)
        or a
        jr nz,.cand
        dec b
        ld a,(sub_depth+1)
        cp 6
        jr nc,.cand
        ld b,2                  ; bridge
.cand:  ld a,b
        ld hl,tr_last
        cp (hl)
        ld (hl),a
        inc hl                  ; tr_wait
        jr z,.same
        ld (hl),0
.same:  ld a,1                  ; bit of the tour
        inc b
.bit:   dec b
        jr z,.bk
        add a,a
        jr .bit
.bk:    ld c,a
        ld a,(tr_seen)
        and c
        ret nz
        inc (hl)
        ld a,(hl)
        cp 40                   ; ~2 s on this view first
        ret c
        ld a,(tr_seen)
        or c
        ld (tr_seen),a
        ld a,(tr_last)
; A = tour: load the engine and the texts, run it with the game frozen
tour_go:
        push af
        call tour_one
        pop bc
        or b
        jr nz,.done             ; skipped, or not the panel
        ld a,(tr_seen)          ; the panel: part 2 follows
        or 2
        ld (tr_seen),a
        ld a,1
        call tour_one
.done:  call tx_load
        call scr_close
        ld a,(map_on)
        or a
        call nz,map_open
        ld a,(frame_cnt)
        ld (last_frame),a
        jp input_reset
; tour_one: fast.asm (behind the tables, 2026-12-24)
