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
MT_SUB      equ 8           ; sink Italian submarines (kills+T_ESUB), 2026-12-16

; special operations (spcom.asm): type - 8 = kind, MR_GOAL = number 0..5
MT_MINE     equ 9
MT_PHOTO    equ 10
MT_CHAR     equ 11
MT_RAID     equ 12
MT_PHOTH    equ 13              ; photographs in the harbour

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

; the orders are read (mflow.asm): the additions of this kind of mission take
; the place of the menus and of the caller
mis_go:
        call gam_load
        xor a
        ld (title_mode),a
        call scr_close
        call xc_new_game
        call apply_mission
        call air_load
        call gt_next            ; the next in-mission tune (convrep.asm)
        call music_game
        ld a,1
        ld (in_reset),a
        jp xj_game_loop


; the aircraft code (src/air.asm) over mis_tab for the game; it starts
; with no plane in the air
air_load:
        ld a,D_AIRC
        ld hl,mis_tab
        jr dat_p2
; the subc overlay into SEG_VB 0x2800 (video_init keeps it; mission start
; and game load, before allies_init)
subc_load:
        ld a,D_SUBD
        ld b,SEG_VB
        ld hl,WIN+0x3960
        call dat_load
        ld a,D_SUBC
        ld b,SEG_VB
        ld hl,WIN+0x2800
        call dat_load
        ld a,D_SUBP             ; subp into SEG_PN 0x3EC0 (clear_seg keeps it)
        ld b,SEG_PN
        ld hl,WIN+0x3EC0
        call dat_load
        ld a,D_SUBR             ; subr into SEG_VA 0x2F20 (video_init keeps it)
        ld b,SEG_VA
        ld hl,WIN+0x2F20
        call dat_load
        ld a,D_SUBQ             ; subq into SEG_VA 0x3950 (video_init keeps it)
        ld b,SEG_VA
        ld hl,WIN+0x3950
        call dat_load
        ld a,(cur_p3)
        out (0xB3),a
        ret

; random_mission: DAT overlay rndc (src/rndm.asm), stub in logst.asm

; apply mis_rec to a fresh game state: DAT overlay brfc (src/brfl.asm am_entry)
apply_mission:
        push hl
        ld hl,am_entry
        jp bf_ov

; the overlay at gm_area (main.asm): menus / a lesson or a mission
men_load:
        ld a,D_MENC
        ld b,0
        jr gm_go
gam_load:
        ld a,(mis_no)           ; the cruiser: Dido class from mission 25 on
        cp 24
        sbc a,a
        inc a
        ld hl,cr_k              ; the one that is there already: no disk (128 KB)
        cp (hl)
        jr z,.cr
        ld (hl),a
        add a,D_SPCRU
        ld hl,spr_cruiser
        call dat_p2
.cr:    ld b,0
        ld a,(game_mode)
        or a
        jr nz,.m
        ld a,(tut_ov)           ; lessons 11..18: their own (lescom.asm)
        add a,D_TUTC
        jr gm_go
.m:
        ld a,(mis_rec+MR_TYPE)
        sub 8
        jr c,.n
        ld b,a
.n:     ld a,(lang)             ; gam_hu, gam_en, then those of kind 1..4
        add a,D_GAM_HU
        add a,b
        add a,b
gm_go:  ld hl,sp_on
        ld (hl),b
        ld hl,gm_area
        jp dat_p2
cr_k:   db 0                    ; cruiser's picture: 0 Leander (in code3's file), 1 Dido
sp_on:  db 0                    ; kind of special operation, 0 = none
gm_sec  equ gm_area
gm_pr   equ gm_area+3
gm_sc   equ gm_area+6
gm_obj  equ gm_area+9
gm_key  equ gm_area+12
gm_draw equ gm_area+15
gm_map  equ gm_area+18
gm_task equ gm_area+21
gm_now  equ gm_area+23
gm_goal equ gm_area+26
sp_st   equ ships+14*SH_SIZE    ; what is saved of it (spcom.asm)
        ASSERT D_SPMINE_HU == D_GAM_HU+2 && D_SPRAID_HU == D_GAM_HU+8

; load a saved game: SAVE_SLOT set by setm.asm (SAVED GAMES / CAREER menu)
load_start:
        xor a                   ; SAVE_SLOT set (also from setm.asm)
        ld (title_mode),a
        call xc_new_game
        call xc_load_game
        call gam_load
        ld a,(game_over)
        or a
        jp nz,xj_title_screen
        ld a,(game_mode)
        cp GM_CAREER
        call z,log_load
        call subc_load
        call air_load
        call gt_next            ; the in-mission tune: tune_buf is empty until the
        call music_game         ; first mission (2026-12-23: a loaded game was silent)
        ld a,1
        ld (in_reset),a
        jp xj_game_loop


; mission over (mis_result set, or the boat was lost)
mission_end:
        xor a
        ld (engine_vol),a
        call scr_close          ; the lesson / mission may end with the TAB chart open
                                ; (its page LPT: render_view below hung Nick)
        ; a moment to see the result in the cabin
        ld a,(frame_cnt)        ; 2,4 seconds (until BUILD 328 100 pictures: half
        add a,120               ; a minute with the harbour in view)
        ld b,a
.w:     push bc
        call wait_frame
        call xc_rv_panel
        pop bc
        ld a,(frame_cnt)
        sub b
        jp m,.w
        call men_load
        jp mis_end2             ; mflow.asm

diff_strs:  dw s_diff0, s_diff1, s_diff2
mis_tab:    ds (NMIS+1)*16
txt_buf:    ds 512              ; (briefing texts are loaded over pal16 too: brfl.asm)
BR_SZ       equ 304             ; tools/missions.py _br
pal16:      ds PIC_BANDS*8
spr_buf:    ds 4*70

