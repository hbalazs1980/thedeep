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
MT_LAND     equ 6
MT_RESC     equ 7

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
MR_CFG      equ 15          ; free patrol setup (src/fpmenu.asm)

TXT_ROW     equ 5

; load a DAT entry into page 2 memory: A = id, HL = address (0x8000..0xBFFF)
dat_p2:
        ld bc,0x4000
        add hl,bc
        ld b,a
        ld a,(seg_y)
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
.nt:    cp GM_FREE              ; free patrol: mis_rec comes from the setup menu
        jr z,.brief
.rnd:   ld a,(retry_f)
        or a
        call z,random_mission
.brief: call briefing
        ; start
        xor a
        ld (title_mode),a
        call scr_close
        call xc_new_game
        call apply_mission
        call music_game
        ld a,1
        ld (in_reset),a
        jp xj_game_loop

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
        ld a,21                 ; 64 km area: 14 h -> 21 h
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
        ld h,(ix+MR_SX)         ; *256 (64 km area; was *128)
        ld (sub_x),hl
        ld h,(ix+MR_SY)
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
        ld (echo_on),a
        ld (ext_view),a         ; outside view / radar off
        ld (rad_tx),a
        ld hl,rad_plot
        ld b,MAX_SHIPS
.rpc:   ld (hl),a
        inc hl
        djnz .rpc
        ld (echo_n),a
        ld (echo_pos),a
        ld (fl_rp),a
        ld hl,0xFFFF
        ld (fl_cell),hl         ; floor_d recomputed at once
        call xc_clock_tod
        call xc_allies_init
        ld a,(game_mode)
        cp GM_TUT
        ret nz
        jp les_init

; ---------------------------------------------------------------------
; briefing page
briefing:
        call music_brief
        ; text: career 0..29, tutorial 30, free 31, random 32
        ld a,(tut_les)          ; training: lesson briefings 33..37
        add a,33
        ld b,a
        ld a,(game_mode)
        cp GM_TUT
        jr z,.id
        ld b,31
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
        ld a,(game_mode)
        or a                    ; GM_TUT: the goal of the lesson
        jr nz,.ob
        call les_goal
        jr .wait
.ob:    call objective_line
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
        ld de,o_land
        cp MT_LAND
        jp z,pstr
        ld de,o_resc
        cp MT_RESC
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

; mission over (mis_result set, or the boat was lost)
mission_end:
        xor a
        ld (engine_vol),a
        ; a moment to see the result in the cabin
        ld b,100
.w:     push bc
        call wait_frame
        call xc_render_view
        call panel_step
        pop bc
        djnz .w
        call log_mission
        ld a,(mis_result)
        cp 3
        jp z,lost_page
        cp 2
        jp z,fail_page
        cp 4
        jp z,hosp_page
        ; success
        call music_victory
        ld a,(game_mode)
        or a                    ; GM_TUT
        jp z,train_done
        call debrief_page
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.menu
        call career_award       ; + service record page
        call career_save
        call hof_update
        ld a,(mis_no)
        cp 30
        jp nc,career_done
        jp mission_start
.menu:  call scr_close
        jp xj_title_screen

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
        jp scr_wait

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

; a hospital ship was sunk: court martial, the patrol does not count
hosp_page:
        call music_sad
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_hosp1
        ld b,1
        ld a,3
        call scr_ctext
        ld de,s_hosp2
        ld b,3
        ld a,1
        call scr_ctext
        ld de,s_hosp3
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
        jp xj_title_screen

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
        jp scr_wait
; one typed character: A = the character; animate the mouth, SPACE skips
bo_talk:
        ld c,a
        ld a,(bo_skip)
        or a
        ret nz
        ld a,c
        sub ' '                 ; a space: A = 0 (mouth closed)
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
        jp scr_lpt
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
        call log_new
        xor a
        ld (mis_no),a
        ld (car_rank),a
        ld (car_medals),a
        ld hl,0
        ld (car_tons),hl
        ld (car_ships),hl
        ret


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
        call hof_show
        call scr_close
        jp xj_title_screen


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

dm_x:       db 0
new_rank:   db 0
new_medals: db 0
retry_f:    db 0
mis_tab:    ds 31*16
txt_buf:    ds 512
pal16:      ds PIC_BANDS*8
spr_buf:    ds 4*70

; (code3, called through yc_hl from game.asm; moved from land.asm for space)
; new game: sometimes a hospital ship crosses the area
hosp_init:
        ld a,(game_mode)
        cp GM_TUT
        ret z
        ld c,128                ; free patrol / random mission: 50%
        cp GM_CAREER
        jr nz,.ch
        ld a,(mis_no)
        cp 3
        ret c                   ; not in the first career patrols
        ld c,100                ; career: ~40%
.ch:    ld a,(mis_rec+MR_CFG)   ; free patrol setup: bit 7 never, bit 6 always
        rla
        ret c
        rla
        jr c,.go
        call rnd
        cp c
        ret nc
.go:    ld ix,ships+HOSP_SLOT*SH_SIZE
        ld a,(ix+SH_TYPE)
        or a
        ret nz
        ld a,T_HOSP
        ld (ix+SH_TYPE),a
        ld (ix+SH_STATE),ST_CRUISE
        ld (ix+SH_HP),2
        ld (ix+SH_TONS),0       ; no tonnage credit for it
        ld (ix+SH_SPD),0
        ld (ix+SH_SPD+1),12
        xor a
        ld (ix+2),a
        ld (ix+5),a
        ; across the middle: y = 24000..40320
        call rnd
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,24000
        add hl,de
        ld (ix+6),l
        ld (ix+7),h
        call rnd
        rrca
        ld hl,1200
        ld a,64                 ; west -> east (Tripoli -> Messina)
        jr nc,.d
        ld hl,62800
        ld a,192
.d:     ld (ix+SH_HEAD),a
        ld (ix+3),l
        ld (ix+4),h
        call rnd
        and 31
        ld (ix+SH_PING),a
        ret

