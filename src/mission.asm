; =====================================================================
;  game modes, missions, briefing / debriefing, career, service record
;  (page 2 extension)
; =====================================================================
GM_TUT      equ 0
GM_FREE     equ 1
GM_RAND     equ 2
GM_CAREER   equ 3

MT_TONS     equ 0
MT_TANK     equ 1
MT_DEST     equ 2
MT_RECON    equ 3
MT_RUN      equ 4
MT_FLEET    equ 5

MR_TYPE     equ 0
MR_GOAL     equ 1
MR_FLAGS    equ 2
MR_NM       equ 3
MR_NE       equ 4
MR_SKILL    equ 5
MR_HOUR     equ 6
MR_LIMIT    equ 7
MR_SX       equ 8
MR_SY       equ 9
MR_HEAD     equ 10
MR_CWAIT    equ 11
MR_CDIR     equ 12
MR_CSPD     equ 13
MR_TORP     equ 14

TXT_ROW     equ 5

; load a DAT entry into page 2 memory: A = id, HL = address (0x8000..0xBFFF)
dat_p2:
        ld bc,0x4000
        add hl,bc
        ld b,a
        ld a,(seg_x)
        ld c,a
        ld a,b
        ld b,c
        jp dat_load

; ---------------------------------------------------------------------
; set up mis_rec for the chosen mode, show the briefing, start the game
mission_start:
        xor a
        ld (retry_f),a
mission_again:
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.nc
        ld a,(mis_no)
        jr .rec
.nc:    cp GM_TUT
        jr nz,.nt
        ld a,30
.rec:   ; record from missions table
        push af
        ld a,D_MISSIONS
        ld hl,mis_tab
        call dat_p2
        pop af
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,mis_tab
        add hl,de
        ld de,mis_rec
        ld bc,16
        ldir
        jr .brief
.nt:    cp GM_FREE
        jr nz,.rnd
        ld hl,free_rec
        ld de,mis_rec
        ld bc,16
        ldir
        jr .brief
.rnd:   ld a,(retry_f)
        or a
        call z,random_mission
.brief: call briefing
        ; start
        xor a
        ld (title_mode),a
        call scr_close
        call new_game
        call apply_mission
        call music_game
        ld a,1
        ld (in_reset),a
        jp game_loop

free_rec:   db MT_TONS,0,0, 0,0,0, 5,0, 35,219,32, 1,0xFF,0, 8,0

; random mission: type 0..4 weighted to tonnage, difficulty 0..3
random_mission:
        ld hl,free_rec
        ld de,mis_rec
        ld bc,16
        ldir
        call rnd
        and 3
        ld (mis_rec+MR_SKILL),a
        ld c,a                  ; difficulty
        call rnd
        and 7
        cp 5
        jr c,.t
        xor a
.t:     ld (mis_rec+MR_TYPE),a
        ld b,a
        ; merchants 2 + d .. 5, escorts 1 + d
        ld a,c
        add a,2
        ld (mis_rec+MR_NM),a
        ld a,c
        inc a
        ld (mis_rec+MR_NE),a
        ld a,b
        or a
        jr nz,.n0
        ld a,c                  ; tonnage goal 6 + 4d (thousand)
        add a,a
        add a,a
        add a,6
        jr .g
.n0:    cp MT_RECON
        jr nc,.g0
        ld a,c                  ; 1 + d/2 ships
        srl a
        inc a
        jr .g
.g0:    xor a
.g:     ld (mis_rec+MR_GOAL),a
        ld a,1
        ld (mis_rec+MR_FLAGS),a
        ld a,b
        cp MT_RUN
        jr nz,.nrun
        xor a
        ld (mis_rec+MR_NM),a
        ld (mis_rec+MR_FLAGS),a
        ld a,c
        add a,2
        ld (mis_rec+MR_NE),a
        ld a,234
        ld (mis_rec+MR_SX),a
        ld a,24
        ld (mis_rec+MR_SY),a
        ld a,160
        ld (mis_rec+MR_HEAD),a
        ld a,3
        ld (mis_rec+MR_CDIR),a
        ld a,14
        ld (mis_rec+MR_CSPD),a
.nrun:  call rnd
        and 15
        add a,2
        ld (mis_rec+MR_HOUR),a  ; 2..17 h
        ld a,14
        ld (mis_rec+MR_LIMIT),a
        ld a,30
        ld (mis_rec+MR_CWAIT),a
        ret

; apply mis_rec to a fresh game state
apply_mission:
        ld ix,mis_rec
        ld a,(ix+MR_HOUR)
        ld (clk_hour),a
        xor a
        ld (clk_min),a
        ld (prev_min),a
        ld l,a
        ld h,(ix+MR_SX)
        srl h
        rr l                    ; *128
        ld (sub_x),hl
        ld l,0
        ld h,(ix+MR_SY)
        srl h
        rr l
        ld (sub_y),hl
        ld a,(ix+MR_HEAD)
        ld (sub_head+1),a
        ld a,(ix+MR_TORP)
        sub 4
        ld (reserve),a
        ; convoy delay in game seconds
        ld l,(ix+MR_CWAIT)
        ld h,0
        ld de,60
        call mul_hl_de
        ld (conv_wait),hl
        ld a,120
        ld (gun_ammo),a
        xor a
        ld (air_st),a
        ld (air_seen),a
        call clock_tod
        call allies_init
        ld a,(game_mode)
        cp GM_TUT
        ret nz
        xor a
        ld (tut_step),a
        ld (conv_wait+1),a
        dec a
        ld (conv_wait),a        ; tutorial ship only when asked for
        ld hl,0xFFFF
        ld (conv_wait),hl
        ret

; ---------------------------------------------------------------------
; briefing page
briefing:
        call music_brief
        ; text: career 0..29, tutorial 30, free 31, random 32
        ld a,(game_mode)
        ld b,30
        cp GM_TUT
        jr z,.id
        inc b
        cp GM_FREE
        jr z,.id
        inc b
        cp GM_RAND
        jr z,.id
        ld a,(mis_no)
        ld b,a
.id:    ld a,(lang)
        or a
        ld a,D_BR_HU_00
        jr z,.l
        ld a,D_BR_EN_00
.l:     add a,b
        ld hl,txt_buf
        call dat_p2
        call brief_officer
        ld a,(game_mode)
        cp GM_FREE
        ret z                   ; free patrol: no orders page
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_brief
        ld b,1
        ld a,2
        call scr_ctext
        ; mission number (career)
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.nn
        ld b,3
        ld c,15
        call at_panel
        ld a,1
        ld (txt_fg),a
        ld a,(mis_no)
        inc a
        ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,s_misn
        call pstr
.nn:    ld de,txt_buf
        ld b,4
        ld a,3
        call scr_ctext          ; title
        inc de
        ld b,5
        ld a,2
        call scr_ctext          ; date / place
        ; objective
        ld a,(game_mode)
        cp GM_FREE
        jp z,.wait
        ld de,s_obj
        ld b,8
        ld c,1
        ld a,2
        call scr_text
        call objective_line
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.nr
        ld de,o_ret
        ld b,10
        ld c,2
        ld a,1
        call scr_text
.nr:    ld a,(game_mode)
        cp GM_TUT
        jr z,.wait
        ld de,o_limit
        ld b,12
        ld c,2
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_LIMIT)
        call .num
        ld de,o_esc
        ld b,13
        ld c,2
        ld a,1
        call scr_text
        ld a,(mis_rec+MR_NE)
        call .num
        ld de,o_start
        ld b,14
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_HOUR)
        ld l,a
        ld h,0
        ld b,2
        call pnum0
        ld de,s_hm00
        call pstr
        ld a,(mis_rec+MR_HOUR)
        cp 5
        jr c,.ngt
        cp 20
        jr c,.nnt
.ngt:   ld de,s_night
        call pstr
.nnt:   call ally_lines
.wait:  ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        jp scr_wait
.num:   ld l,a
        ld h,0
        ld a,3
        ld (txt_fg),a
        ld a,' '
        push hl
        call pchar
        pop hl
        ld b,2
        jp pnum

s_hm00: db ":",0x30,0x30,0

; objective text on row 17
objective_line:
        ld a,1
        ld (txt_fg),a
        ld b,9
        ld c,2
        call at_panel
        ld a,(mis_rec+MR_TYPE)
        ld de,o_fleet
        cp MT_FLEET
        jr z,.tn
        or a
        jr nz,.n0
        ld de,o_tons
.tn:    call pstr
        ld a,' '
        call pchar
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,1000
        call mul_hl_de
        ld b,5
        call pnum
        ld a,1
        ld (txt_fg),a
        ld de,o_brt
        jp pstr
.n0:    ld de,o_tank
        cp MT_TANK
        jr z,.cnt
        ld de,o_dest
        cp MT_DEST
        jr z,.cnt
        ld de,o_recon
        cp MT_RECON
        jp z,pstr
        ld de,o_run
        jp pstr
.cnt:   call pstr
        ld a,3
        ld (txt_fg),a
        ld a,' '
        call pchar
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld b,1
        jp pnum

; ---------------------------------------------------------------------
; called from the game loop: objectives, time limit, tutorial
mission_tick:
        ld a,(game_mode)
        cp GM_TUT
        call z,tut_tick
        ld a,(clk_min)
        ld hl,prev_min
        cp (hl)
        ret z
        ld (hl),a
        ld hl,(mis_elapsed)
        inc hl
        ld (mis_elapsed),hl
        call phase_tick
        ld a,(game_mode)
        cp GM_FREE
        ret z
        ld a,(mis_state)
        or a
        jr nz,.ret
        call objective_done
        ret z                   ; not yet
        ld a,(game_mode)
        cp GM_TUT
        ret z                   ; tutorial ends by its own steps
        ld a,(mis_rec+MR_FLAGS)
        and 1
        jr z,.win
        ld a,1
        ld (mis_state),a
        ld de,m_objok
        ld a,3
        jp post_msg
.ret:   ld a,(docked)
        or a
        jr nz,.win
        ; time limit
.tl:    ld a,(game_mode)
        cp GM_TUT
        ret z
        ld a,(mis_rec+MR_LIMIT)
        ld l,a
        ld h,0
        ld de,60
        call mul_hl_de
        ld de,(mis_elapsed)
        or a
        sbc hl,de
        ret nc
        ld a,2
        ld (mis_result),a
        ld de,m_timeup
        ld a,2
        jp post_msg
.win:   ld a,1
        ld (mis_result),a
        ld de,m_misok
        ld a,3
        jp post_msg

; NZ when the objective of mis_rec is fulfilled
objective_done:
        ld a,(mis_rec+MR_TYPE)
        or a
        jr nz,.n0
        ; tonnage: score_t (hundreds) >= goal * 10
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ex de,hl
        ld hl,(score_t)
        or a
        sbc hl,de
        jr nc,.yes
        jr .no
.n0:    ld b,a
        ld hl,kills+T_TANKER
        cp MT_TANK
        jr z,.cnt
        cp MT_DEST
        jr nz,.nd
        ld a,(kills+T_DESTROYER)
        ld hl,kills+T_TORPBOAT
        add a,(hl)
        jr .cnt1
.nd:    cp MT_FLEET
        jr z,.fleet
        cp MT_RECON
        jr z,.recon
        ; run: reach the harbour
        ld a,(docked)
        or a
        ret
.cnt:   ld a,(hl)
.cnt1:  ld c,a
        ld a,(mis_rec+MR_GOAL)
        ld b,a
        ld a,c
        cp b
        jr nc,.yes
.no:    xor a
        ret
.yes:   or 1
        ret
.fleet: ; own + friendly tonnage >= goal * 10
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ex de,hl
        push de
        ld hl,(score_t)
        ld de,(team_t)
        add hl,de
        pop de
        or a
        sbc hl,de
        jr nc,.yes
        jr .no
.recon: ; a merchant within 6 km for 15 game minutes
        ld ix,ships
        ld b,MAX_SHIPS
.rl:    ld a,(ix+SH_TYPE)
        or a
        jr z,.rn
        cp T_DESTROYER
        jr nc,.rn
        ld l,(ix+SH_DIST)
        ld h,(ix+SH_DIST+1)
        ld de,6000
        or a
        sbc hl,de
        jr c,.near
.rn:    ld de,SH_SIZE
        add ix,de
        djnz .rl
        jr .no
.near:  ld hl,mis_rcn
        inc (hl)
        ld a,(hl)
        cp 15
        jr c,.no
        ld de,m_recon
        ld a,3
        call post_msg
        jr .yes

; ---------------------------------------------------------------------
; tutorial: one prompt at a time, shown again every few seconds
tut_tick:
        ld a,(tut_step)
        cp 12
        ret nc
        call tut_cond
        jr z,.notyet
        ld hl,tut_step
        inc (hl)
        xor a
        ld (tut_t),a
        ld (tut_flag),a
        ld a,(tut_step)
        cp 6
        call z,tut_ship
        ld a,(tut_step)
        cp 12
        jr c,.show
        ld a,1
        ld (mis_result),a
        ld de,s_tutok
        ld a,3
        jp post_msg
.notyet:
        ld a,(frame_cnt)
        and 0x0F
        ret nz
        ld hl,tut_t
        ld a,(hl)
        dec (hl)
        and 0x1F
        ret nz
.show:  ld a,(tut_step)
        add a,a
        ld l,a
        ld h,0
        ld de,tut_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,3
        jp post_msg

tut_strs:   dw t_0,t_1,t_2,t_3,t_4,t_5,t_6,t_7,t_8,t_9,t_10,t_11

; NZ when the current step is done
tut_cond:
        ld a,(tut_step)
        or a
        jr nz,.s1
        ld a,(rudder)
        or a
        ret
.s1:    dec a
        jr nz,.s2
        ld a,(telegraph)
        cp 3
        ret
.s2:    dec a
        jr nz,.s3
        ld a,(tut_flag)         ; set when the chart was closed
        or a
        ret
.s3:    dec a
        jr nz,.s4
        ld a,(engine)
        xor 1
        ret
.s4:    dec a
        jr nz,.s5
        ld a,(sub_depth+1)
        cp 7
        jr nc,.y
.n:     xor a
        ret
.y:     or 1
        ret
.s5:    dec a
        jr nz,.s6
        ld a,(peri_up)
        or a
        ret z
        ld a,(zoom)
        or a
        ret
.s6:    dec a
        jr nz,.s7
        ld a,(fired_t)          ; a torpedo was fired
        or a
        ret
.s7:    dec a
        jr nz,.s8
        ld a,(kills+T_FREIGHTER)
        or a
        ret
.s8:    dec a
        jr nz,.s9
        ld a,(tut_flag)         ; set when the outside view was used
        or a
        ret
.s9:    dec a
        jr nz,.s10
        ld a,(sub_depth+1)
        cp 40
        jr nc,.y
        jr .n
.s10:   dec a
        jr nz,.s11
        ld a,(sub_depth+1)
        cp 2
        jr c,.y
        jr .n
.s11:   ld a,(docked)
        or a
        ret

; target ship for the tutorial: a slow lone freighter crossing ahead
tut_ship:
        ld hl,0
        ld (conv_wait),hl
        ret

; ---------------------------------------------------------------------
; mission over (mis_result set, or the boat was lost)
mission_end:
        xor a
        ld (engine_vol),a
        ; a moment to see the result in the cabin
        ld b,100
.w:     push bc
        call wait_frame
        call render_view
        call panel_step
        pop bc
        djnz .w
        ld a,(mis_result)
        cp 3
        jp z,lost_page
        cp 2
        jp z,fail_page
        ; success
        call music_victory
        call debrief_page
        ld a,(game_mode)
        cp GM_CAREER
        jp nz,.menu
        call career_award
        call career_save
        call uniform_page
        ld a,(mis_no)
        cp 30
        jp nc,career_done
        jp mission_start
.menu:  call scr_close
        jp title_screen

; common debriefing lines
debrief_stats:
        ld de,s_dships
        ld b,6
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(score_n)
        ld l,a
        ld h,0
        ld b,4
        call pnum
        ld de,s_dtons
        ld b,8
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(score_t)
        call ptons
        ld de,s_dtime
        ld b,10
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(mis_elapsed)
        ld de,60
        call div16
        ld b,4
        jp pnum

debrief_page:
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_ok
        ld a,(game_mode)
        cp GM_TUT
        jr nz,.t
        ld de,s_tutok
.t:     ld b,2
        ld a,2
        call scr_ctext
        call debrief_stats
        ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        call scr_wait
        ret

fail_page:
        call music_sad
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_fail
        ld b,2
        ld a,3
        call scr_ctext
        ld de,s_tout
        ld b,4
        ld a,1
        call scr_ctext
        call debrief_stats
        jr retry_ask

lost_page:
        call music_funeral
        xor a
        call scr_open
        ld a,D_SUNK
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call pic_setup
        call pic_clear_text
        ld de,s_lost
        ld b,20
        ld a,3
        call scr_ctext
        ld de,s_fail
        ld b,21
        ld a,1
        call scr_ctext
retry_ask:
        ld de,s_retry
        ld b,23
        ld a,2
        call scr_ctext
        call scr_wait
        jr nz,.menu
        ld a,1
        ld (retry_f),a
        jp mission_again
.menu:  call scr_close
        jp title_screen

; friendly forces and radio keys on the orders page
ally_lines:
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS|MF_FORCEK
        ret z
        ld de,o_ally
        ld b,16
        ld c,1
        ld a,2
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_rec+MR_FLAGS)
        and MF_SUBS
        jr z,.nk
        rrca
        add a,'0'
        call pchar
        ld de,o_asubs
        call pstr
        ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld a,'+'
        call pchar
.nk:    ld a,(mis_rec+MR_FLAGS)
        and MF_FORCEK
        jr z,.r
        ld de,o_fk
        call pstr
.r:     ld de,o_radio
        ld b,18
        ld c,2
        ld a,1
        call scr_text
        ld de,o_radio2
        ld b,19
        ld c,2
        ld a,1
        jp scr_text

; ---------------------------------------------------------------------
; briefing page 1: the flotilla officer reads out the orders (typewriter text,
; talking mouth), stirring march playing.  txt_buf holds the mission text.
brief_officer:
        xor a
        call scr_open
        ld a,D_OFFICER
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        MAPSEG SEG_PN
        ld hl,WIN+OFF_BYTES
        ld de,pal16
        ld bc,OFF_BANDS*8
        ldir
        ld de,spr_buf           ; hl continues: mouth sprites closed/open
        ld bc,40
        ldir
        ld hl,WIN+OFF_BYTES
        ld de,WIN+OFF_BYTES+1
        ld bc,0x3FFF-OFF_BYTES
        ld (hl),0
        ldir
        ld hl,pal16
        ld (scr_p16),hl
        ld a,OFF_BANDS
        ld (scr_n16),a
        call scr_lpt
        MAPSEG SEG_PN
        ld de,txt_buf
        ld b,11
        ld a,3
        call scr_ctext          ; title
        inc de
        ld b,12
        ld a,2
        call scr_ctext          ; date / place
        inc de
        xor a
        ld (bo_skip),a
        ld a,1
        ld (txt_fg),a
        ld b,14
.line:  ld a,(de)
        cp 0xFF
        jr z,.done
        push bc
        push de
        ld c,1
        call at_panel
        pop de
.ch:    ld a,(de)
        inc de
        or a
        jr z,.eol
        push de
        push af
        call pchar
        pop af
        call bo_talk
        pop de
        jr .ch
.eol:   pop bc
        inc b
        jr .line
.done:  xor a
        call bo_mouth
        ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        call scr_wait
        ret
; one typed character: A = the character; animate the mouth, SPACE skips
bo_talk:
        ld c,a
        ld a,(bo_skip)
        or a
        ret nz
        ld a,c
        cp ' '
        ld a,0
        jr z,.m
        ld a,(frame_cnt)
        rra
        rra
        and 1
.m:     call bo_mouth
        call wait_frame
        call wait_frame
        call kbd_edges
        KEYHIT K_SPACE
        jr nz,.sk
        KEYHIT K_ENTER
        ret z
.sk:    ld a,1
        ld (bo_skip),a
        ret
; A = 0 closed, 1 open
bo_mouth:
        MAPSEG SEG_PN
        ld hl,spr_buf
        or a
        jr z,.c
        ld hl,spr_buf+20
.c:     ld de,WIN+MOUTH_ADR
        ld b,4
.r:     push bc
        ld bc,5
        ldir
        ex de,hl
        ld bc,75
        add hl,bc
        ex de,hl
        pop bc
        djnz .r
        ret
bo_skip:    db 0

; after loading a 16-colour picture into FD: palettes -> page LPT, clear the text rows
pic_setup:
        MAPSEG SEG_PN
        ld hl,WIN+PIC_BYTES
        ld de,pal16
        ld bc,PIC_BANDS*8
        ldir
        ld hl,pal16
        ld (scr_p16),hl
        ld a,PIC_BANDS
        ld (scr_n16),a
        call scr_lpt
        ret
; clear page rows from the end of the picture (B = first text row)
pic_clear_text:
        MAPSEG SEG_PN
        ld hl,WIN+PIC_BYTES
        ld de,WIN+PIC_BYTES+1
        ld bc,0x3FFF-PIC_BYTES
        ld (hl),0
        ldir
        ret

; ---------------------------------------------------------------------
; career
career_new:
        xor a
        ld (mis_no),a
        ld (car_rank),a
        ld (car_medals),a
        ld hl,0
        ld (car_tons),hl
        ld (car_ships),hl
        ret

; award after a successful career mission: rank, medals
career_award:
        ld hl,(car_tons)
        ld de,(score_t)
        add hl,de
        ld (car_tons),hl
        ld a,(score_n)
        ld e,a
        ld d,0
        ld hl,(car_ships)
        add hl,de
        ld (car_ships),hl
        xor a
        ld (new_rank),a
        ld (new_medals),a
        ld a,(mis_no)
        inc a
        ld (mis_no),a
        ld c,a                  ; missions done
        ; promotions
        ld hl,promo_at
        ld b,5
.pl:    ld a,(hl)
        cp c
        jr nz,.pn
        ld a,(car_rank)
        inc a
        ld (car_rank),a
        ld (new_rank),a
.pn:    inc hl
        djnz .pl
        ; medals
        ld hl,medal_at
        ld b,7
        ld d,1
.ml:    ld a,(hl)
        cp c
        jr nz,.mn
        ld a,d
        call .give
.mn:    inc hl
        sla d
        djnz .ml
        ; mention in despatches: tonnage mission with double the goal
        ld a,(car_medals)
        bit 7,a
        ret nz
        ld a,(mis_rec+MR_TYPE)
        or a
        ld a,c
        jr nz,.late
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,20
        push bc
        call mul_hl_de
        pop bc
        ex de,hl
        ld hl,(score_t)
        or a
        sbc hl,de
        jr nc,.mid
        ld a,c
.late:  cp 20
        ret c
.mid:   ld a,0x80
.give:  ld e,a
        ld a,(car_medals)
        or e
        ld (car_medals),a
        ld a,(new_medals)
        or e
        ld (new_medals),a
        ret

promo_at:   db 2, 7, 14, 22, 30
medal_at:   db 3, 9, 5, 12, 17, 25, 30     ; bits 0..6

; career progress file
career_save:
        ld hl,mis_no
        ld de,car_name
        ld bc,CAR_LEN
        jp file_write
career_load:
        ld hl,mis_no
        ld de,car_name
        ld bc,CAR_LEN
        call file_read
        ret nz
        ld a,(mis_no)
        cp 30
        jr c,.ok
        xor a
        ld (mis_no),a
.ok:    xor a
        ret
CAR_LEN     equ car_ships+2-mis_no

career_done:
        ; finale: Grand Harbour celebration with its own march, then back to the menu
        call music_finale
        xor a
        call scr_open
        ld a,D_FINALE
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        call pic_setup
        call pic_clear_text
        ld de,s_fin1
        ld b,19
        ld a,2
        call scr_ctext
        ld de,s_fin2
        ld b,20
        ld a,1
        call scr_ctext
        ld de,s_utons
        ld b,21
        ld c,10
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(car_tons)
        call ptons
        ld de,s_fin3
        ld b,22
        ld a,2
        call scr_ctext
        ld de,s_fin4
        ld b,23
        ld a,1
        call scr_ctext
        call scr_wait
        call scr_close
        jp title_screen

; ---------------------------------------------------------------------
; service record: uniform with rank rings and medals
uniform_page:
        xor a
        call scr_open
        ld a,D_UNIFORM
        ld b,SEG_PN
        ld hl,WIN
        call dat_load
        ; keep the medal sprites
        MAPSEG SEG_PN
        ld hl,WIN+PIC_BYTES+PIC_BANDS*8
        ld de,spr_buf
        ld bc,4*70
        ldir
        call pic_setup
        call pic_clear_text
        call draw_rank
        call draw_medals
        ; text
        ld a,(car_rank)
        add a,a
        ld l,a
        ld h,0
        ld de,rank_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld b,19
        ld a,2
        call scr_ctext
        ld de,s_umis
        ld b,21
        ld c,2
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(mis_no)
        ld l,a
        ld h,0
        ld b,3
        call pnum
        ld de,s_utons
        ld b,21
        ld c,18
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(car_tons)
        call ptons
        ; what is new
        ld b,22
        ld a,(new_rank)
        or a
        jr z,.nr
        push bc
        ld de,s_promo
        ld c,2
        ld a,2
        call scr_text
        pop bc
        inc b
.nr:    ld a,(new_medals)
        ld c,0
.nm:    or a
        jr z,.done
        rra
        jr nc,.nx
        push af
        push bc
        ld a,c
        add a,a
        ld l,a
        ld h,0
        ld de,medal_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,b
        cp 25
        jr nc,.skip
        push de
        ld de,s_award
        ld c,1
        ld a,2
        call scr_text
        pop de
        ld a,1
        ld (txt_fg),a
        ld a,' '
        push de
        call pchar
        pop de
        call pstr
.skip:  pop bc
        pop af
        inc b
.nx:    inc c
        jr .nm
.done:  jp scr_wait

; print HL hundreds of tons
ptons:  ld b,5
        ld a,h
        or l
        jp z,pnum
        call pnum
        ld a,'0'
        call pchar
        ld a,'0'
        jp pchar

rank_strs:  dw r_0, r_1, r_2, r_3, r_4, r_5
medal_strs: dw d_0, d_1, d_2, d_3, d_4, d_5, d_6, d_7

; 16-colour box: B = y, C = h, D = x byte, E = width bytes, A = colour index
fill16:
        push hl
        ld hl,tbl_c16
        add a,l
        ld l,a
        jr nc,.n
        inc h
.n:     ld a,(hl)
        pop hl
        ld (f16_c),a
.row:   push bc
        push de
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld bc,view_rowaddr
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld c,d
        ld b,0
        add hl,bc
        ld b,e
        ld a,(f16_c)
.b:     ld (hl),a
        inc hl
        djnz .b
        pop de
        pop bc
        inc b
        dec c
        jr nz,.row
        ret
f16_c:  db 0

; sleeve rings by rank (gold = index 2), both cuffs
draw_rank:
        ld a,(car_rank)
        or a
        jr nz,.rings
        ; midshipman: white collar patches
        ld b,12
        ld c,5
        ld d,29
        ld e,3
        ld a,5
        call fill16
        ld b,12
        ld c,5
        ld d,48
        ld e,3
        ld a,5
        jp fill16
.rings: ld hl,ring_tab-4
        ld de,4
.f:     add hl,de
        dec a
        jr nz,.f
        ld b,4
.r:     ld a,(hl)
        or a
        jr z,.n
        push bc
        push hl
        ld b,a                  ; y
        ld c,2
        cp 138                  ; lieutenant-commander: thin middle ring
        jr nz,.th
        ld c,1
.th:    ld d,1
        ld e,13
        ld a,2
        push bc
        call fill16
        pop bc
        ld d,67
        ld e,12
        ld a,2
        call fill16
        pop hl
        pop bc
.n:     inc hl
        djnz .r
        ; executive curl above the top ring
        ld a,(car_rank)
        ld hl,ring_tab-4
        ld de,4
.f2:    add hl,de
        dec a
        jr nz,.f2
        ld a,(hl)
        sub 4
        ld b,a
        ld c,4
        ld d,6
        ld e,2
        ld a,2
        push bc
        call fill16
        pop bc
        ld d,72
        ld e,2
        ld a,2
        jp fill16

; ring y positions per rank 1..5 (0 = none)
ring_tab:
        db 140,0,0,0            ; sub-lieutenant
        db 136,140,0,0          ; lieutenant
        db 134,138,141,0        ; lt-cdr (thin middle ring)
        db 132,136,140,0        ; commander
        db 128,132,136,140      ; captain

; ribbons + medals in order of precedence
draw_medals:
        ld a,RIB_X
        ld (dm_x),a
        ld hl,med_order
.lp:    ld a,(hl)
        cp 0xFF
        ret z
        push hl
        ld b,a
        ld a,(car_medals)
        and b
        jr z,.nx
        inc hl
        ; ribbon pattern
        push hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld a,(dm_x)
        ld d,a
        ld c,5
.st:    push bc
        push de
        push hl
        ld a,(hl)
        ld b,RIB_Y
        ld c,8
        ld e,1
        call fill16
        pop hl
        pop de
        pop bc
        inc hl
        inc d
        dec c
        jr nz,.st
        pop hl
        inc hl
        inc hl
        ld a,(hl)               ; sprite
        call .spr
        pop hl
        push hl
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)               ; bar / rosette bit
        ld b,a
        ld a,(car_medals)
        and b
        jr z,.nb
        ld a,(dm_x)
        add a,2
        ld d,a
        ld b,RIB_Y+3
        ld c,2
        ld e,1
        ld a,2
        call fill16
.nb:    ld a,(dm_x)
        add a,5
        ld (dm_x),a
.nx:    pop hl
        ld de,5
        add hl,de
        jr .lp
; medal sprite A below the ribbon at dm_x
.spr:   ld l,a
        ld h,0
        ld de,70
        call mul_hl_de
        ld de,spr_buf
        add hl,de
        ld b,RIB_Y+8
        ld c,14
.sr:    push bc
        push hl
        ld a,b
        ld l,a
        ld h,0
        add hl,hl
        ld de,view_rowaddr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(dm_x)
        add a,e
        ld e,a
        jr nc,.sn
        inc d
.sn:    pop hl
        ld bc,5
        ldir
        pop bc
        inc b
        dec c
        jr nz,.sr
        ret

; medal bit, ribbon pattern, sprite, bar bit
med_order:
        db 0x40 : dw rib_vc : db 0, 0
        db 0x10 : dw rib_dso : db 1, 0x20
        db 0x04 : dw rib_dsc : db 2, 0x08
        db 0x01 : dw rib_star : db 3, 0x80
        db 0x02 : dw rib_afr : db 3, 0
        db 0xFF
; ribbon band palette: 0 navy 1 navyd 2 gold 3 red 4 dkblue 5 white 6 ltblue 7 sand
rib_vc:     db 3,3,3,3,3
rib_dso:    db 4,3,3,3,4
rib_dsc:    db 4,4,5,4,4
rib_star:   db 4,4,3,6,6
rib_afr:    db 7,4,3,6,7

dm_x:       db 0
new_rank:   db 0
new_medals: db 0
retry_f:    db 0
mis_tab:    ds 31*16
txt_buf:    ds 512
pal16:      ds PIC_BANDS*8
spr_buf:    ds 4*70
