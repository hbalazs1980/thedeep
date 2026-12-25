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
        inc a
        ld (hl),a               ; rt_iv = 1 minute
        inc hl
        ld (hl),a               ; rt_c
        ld hl,th_n              ; torpedoes, mission extension
        ld b,MX_Z
.y:     ld (hl),0
        inc hl
        djnz .y
        ld hl,120*256+180       ; an average crew (mex.asm cr_set changes it)
        ld (cr_rl),hl
        ld hl,7000
        ld (cr_hy),hl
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
        call rep_page
        jp news_page
; replay of the route (src/replay.asm)
rep_page:
        push hl
        ld hl,rep.rp_entry
        push af
        ld a,D_REPC
        jp ov_go
; failed / lost pages: R shows the replay; Z = try again
me_fail:
        ld a,(mis_result)       ; the boat was lost: the paper first
        cp 3
        call z,news_page
me_f2:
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
        jr me_f2
; the newspaper and the supply balance (src/news.asm)
news_page:
        push hl
        ld hl,nw_entry
nw_ov:  push af
        ld a,D_NWSC
        jp ov_go
nw_bal: push hl
        ld hl,nw_balance
        jr nw_ov
; PROGRESS: MY JOLLY ROGER (src/flag.asm)
flag_view:
        push hl
        ld hl,flg.fl_entry
        push af
        ld a,D_FLGC
        jp ov_go

; the weather changes (src/wxch.asm)
wx_go:  push hl
        ld hl,wc_entry
        push af
        ld a,D_WXC
        jp ov_go

; events.  Keep IX, IY.
ev_dmg:                         ; ships.asm add_damage: keeps AF, BC
        ld hl,alarm_t
        ld (hl),ALARM_T
        push af
        push bc
        ld a,TE_DMG
        call rt_own
        pop bc
        pop af
        ret
ev_air: ld hl,air_k
        inc (hl)
        ld a,TE_AIR
; A = event, at our own place
rt_own: ld de,(sub_x)
        ld hl,(sub_y)
        ld e,h
; A = event, D, E = x, y (256 m)
rt_add: ld c,a
        ld a,(game_mode)
        or a
        ret z
        ld a,(rt_en)
        cp RT_EV
        ret nc
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        push de
        ld de,rt_ev-4
        add hl,de               ; the last event (0xFF, .. before the first)
        pop de
        ld a,c
        and 3
        jr nz,.new
        ld a,(rt_en)            ; torpedoes and damage leave room for the rest
        cp RT_EV-6
        ret nc
        ld a,(rt_n)
        cp (hl)
        jr nz,.new
        inc hl
        ld a,(hl)
        dec hl
        cp c
        ret z
.new:   inc hl
        inc hl
        inc hl
        inc hl
        ld a,(rt_n)
        ld (hl),a
        inc hl
        ld (hl),c
        inc hl
        ld (hl),d
        inc hl
        ld (hl),e
        ld hl,rt_en
        inc (hl)
        ret
