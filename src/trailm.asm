; =====================================================================
;  Route recording, mission-end flow, overlay stubs for trail.asm (page
;  0/1, before the tables: the room is there)
; =====================================================================
; empty route (new mission; load_game before reading, for older saves)
rt_init:
        ld hl,rt_n
        ld b,rt_iv-rt_n
        xor a
.z:     ld (hl),a
        inc hl
        djnz .z
        ld (th_n),a
        inc a
        ld (hl),a               ; rt_iv = 1 minute
        inc hl
        ld (hl),a               ; rt_c
        ret

; once a game minute, from bn_tick (code3 mapped): a point every rt_iv
; minutes, the main task's event, and the two radio messages (dmgc rt_chk;
; the overlay is loaded only when something changed: at 128 KB from the disk)
rt_tick:
        ld a,(game_mode)
        or a                    ; GM_TUT
        ret z
        ld hl,wx_t
        dec (hl)
        call z,wx_go
        ld hl,rt_f
        ld a,(mis_state)
        or a
        jr z,.s
        bit 0,(hl)
        set 0,(hl)
        ld a,TE_DONE
        call z,rt_own
.s:     ld hl,rt_c
        dec (hl)
        jr nz,.b
        ld a,(rt_n)
        cp RT_MAX
        call nc,.half
        ld a,(rt_iv)
        ld (rt_c),a
        ld hl,rt_n
        ld e,(hl)
        inc (hl)
        ld d,0
        ld hl,rt_p
        add hl,de
        add hl,de
        ld a,(sub_x+1)
        ld (hl),a
        inc hl
        ld a,(sub_y+1)
        ld (hl),a
.b:     ld hl,rt_f
        bit 1,(hl)              ; the convoy left (rt_gone)
        jr nz,.go
        ld a,(bn_st)            ; a bonus task announced, not yet reported done:
        sub 0x41                ; look at it when a counter changed
        cp 10
        ret nc
        ld hl,score_n
        add a,(hl)
        inc hl                  ; air_k
        add a,(hl)
        ld hl,docked
        add a,(hl)
        ld hl,rt_b
        cp (hl)
        ret z
        ld (hl),a
.go:    push hl
        ld hl,rt_chk            ; helpo.asm
        jp dm_go
.half:  push hl                 ; every second point goes (dmgc overlay)
        ld hl,rt_half
        jp dm_go
        ASSERT air_k == score_n+1

; ships.asm ship_tick: ship IX leaves the area.  The last merchant afloat of
; a reported convoy: Malta tells it (rt_chk), the old position report goes
rt_gone:
        ld a,(ix+SH_TYPE)
        ld (ix+SH_TYPE),0
        cp T_DESTROYER
        ret nc
        ld a,(game_mode)
        or a
        ret z
        ld iy,ships
        ld b,CONV_SLOTS
        ld de,SH_SIZE
.l:     ld a,(iy+SH_TYPE)
        dec a
        cp T_TANKER
        jr nc,.n
        ld a,(iy+SH_STATE)
        cp ST_SINK
        ret nz
.n:     add iy,de
        djnz .l
        ld hl,rc_t+1
        bit 7,(hl)
        ret z
        ld (hl),b
        ld hl,rt_f
        set 1,(hl)
        ret

; random mission: weather, submarines and the convoy from the code's seed
rn_set: ld a,(game_mode)
        cp GM_RAND
        ret nz
        ld hl,(rn_seed)
        ld a,h
        or l
        ret z
        ld (rnd_state),hl
        ret

; orders and debriefing pages: the mission code (helpo.asm cd_line), scr_wait
cd_wait:
        ld a,(game_mode)
        cp GM_RAND
        jp nz,scr_wait
        ld hl,scr_wait
        push hl
        push hl
        ld hl,cd_line
        jp dm_go
; mission_end (code3): the debriefing page, then the replay
me_ok:  xor a
        call end_page
; replay of the route (src/replay.asm)
rep_page:
        push hl
        ld hl,rep.rp_entry
        push af
        ld a,D_REPC
        jp ov_go
; failed / lost pages: R shows the replay; Z = try again
me_fail:
        ld hl,KX_R
        ld (scr_xk),hl
        ld a,(mis_result)
        call end_page
        push af
        ld a,0xFF
        ld (scr_xk),a
        KEYHIT K_R
        jr nz,.r
        pop af
        ret
.r:     pop af
        call rep_page
        jr me_fail
; PROGRESS: MY JOLLY ROGER (src/flag.asm)
flag_view:
        push hl
        ld hl,flg.fl_entry
        push af
        ld a,D_FLGC
        jp ov_go
