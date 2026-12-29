; =====================================================================
;  what runs between the missions: orders page, the end of a mission, career
;  files, the training menu.  With menu.asm it is the menc overlay at
;  gm_area (main.asm): never call it during a mission (BUILD 299, out of
;  mission.asm and train.asm)
; =====================================================================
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
        push af                 ; a history scene before missions 1, 6, 11 ..
.m5:    sub 5                   ; (A = 0: cine.asm decides if it plays)
        jr nc,.m5
        add a,5
        call z,cine
        jr .rec
.nc:    cp GM_TUT
        jr nz,.nt
        ld a,NMIS               ; the training record after the career
        push af
.rec:   ; record from missions table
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
        ld a,(game_mode)        ; the career's supply balance (news.asm)
        cp GM_CAREER
        call z,nw_bal
        jr .brief
.nt:    cp GM_FREE              ; free patrol: mis_rec comes from the setup menu
        jr z,.brief
.rnd:   ld a,(retry_f)
        or a
        jr nz,.brief
        call random_mission     ; its code page (rndc): ESC = back
        jp nz,mis_end2.menu
.brief: call briefing
        jp nz,mis_end2.menu  ; ESC on the orders page (career: already saved)
        jp mis_go

; ---------------------------------------------------------------------
; briefing page
briefing:
        call .ov                ; the pages: DAT overlay brfc (src/brfl.asm)
        ret z                   ; free patrol: no orders page
        ld a,(game_mode)
        or a                    ; GM_TUT: the goal of the lesson (code3 texts)
        call z,les_goal
        jp cd_wait              ; NZ = ESC: back to the main menu (mission_start)
.ov:    push hl
        ld hl,br_entry
        jp bf_ov


; objective_line, ally_lines: DAT overlay brfc (src/brfl.asm), stubs in logst.asm

; the mission is over (mission.asm mission_end)
mis_end2:
        call log_mission
        ld a,(mis_result)
        cp 2
        jr c,.ok
        call me_fail            ; lost / failed / court martial (DAT endc; trail.asm)
        jr nz,.menu
        ld a,1
        ld (retry_f),a
        jp mission_again
.ok:    ; success
        call music_victory
        ld a,(game_mode)
        or a                    ; GM_TUT
        jp z,train_done
        call me_ok              ; debriefing page, replay (trail.asm)
        ld a,(game_mode)
        cp GM_CAREER
        jr nz,.sp
        call career_award       ; + service record page
        call hof_update
        call auto_save          ; the career files + a save slot (menu.asm -> setm.asm)
        ld a,(mis_no)
        cp NMIS
        jr nc,career_done
        jp mission_start
.sp:    ld a,(mis_rec+MR_TYPE)  ; a special operation: its medal
        cp MT_MINE
        jr c,.menu
        call sp_award
        call z,auto_save
.menu:  call scr_close
        jp xj_title_screen

; debriefing / fail pages: DAT overlay endc (src/endp.asm), stub in logst.asm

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
career_new  equ log_new         ; lo_new zeroes and saves the career (ESC keeps the old one)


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
        cp NMIS
        jr c,.ok
        xor a
        ld (mis_no),a
.ok:    xor a
        ret
CAR_LEN     equ car_ships+2-mis_no

career_done:
        ld a,7                  ; the homecoming scene
        call cine
        call fin_page           ; DAT overlay finc (src/finp.asm)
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

new_rank:   db 0
new_medals: db 0
retry_f:    db 0
; KIKÉPZÉS menu, lesson goal, lesson-end page: their code and texts are the
; DAT overlay txm_hu / txm_en (src/trainm.asm + texts) over tx_block, loaded
; only while they show (2026-12-17: code3 room for the two-way radio)
train_menu:
        xor a
.ent:   push af
        call txm_load
        pop af
        call tm_menu            ; A = lesson, or 0xFF: back
        push af
        call tx_load            ; the game texts back
        pop af
        cp 18                   ; (trainm.asm TL_N)
        jp nc,main_menu
        ld (tut_les),a
        xor a                   ; GM_TUT
        ld (game_mode),a
        jp mission_start
les_goal:                       ; briefing objective of the lesson (rows 9-10)
        call txm_load
        call tm_goal
        jp tx_load
train_done:                     ; lesson completed: picture page, then KIKÉPZÉS
        call txm_load
        call tm_done
        ld a,1
        ld (tr_back),a
        call tx_load
        jp xj_title_screen
txm_load:
        ld a,(seg_y)
        ld b,a
        ld a,(lang)
        add a,D_TXM_HU
        ld hl,WIN+(tx_block-0x8000)
        jp dat_load
        ASSERT D_TXM_EN == D_TXM_HU+1
