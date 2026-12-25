;  debriefing and fail pages: DAT overlay over tx_block (endc), called
;  through the stub end_page in src/logst.asm.  A = 0 debriefing,
;  2 failed, 3 boat lost, 4 court martial; the fail pages return Z = retry.
en_entry:
        or a
        jp z,debrief_page
        cp 3
        jp z,lost_page
        cp 2
        jp z,fail_page
        jp hosp_page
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
        ld de,s_dtons_hu
        call ov_lang
        ld b,8
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(score_t)
        call ptons
        ld de,s_dtime_hu
        call ov_lang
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
        call pnum
        ld de,o_dair_hu         ; planes shot down (Balazs 2026-12-17)
        call ov_lang
    ld b,12
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(air_k)
        call .n4
        ld a,(tg_cnt)           ; targets on the coast (mex.asm)
        or a
        ret z
        ld de,o_dcst_hu
        call ov_lang
        ld b,17
        ld c,4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(tg_cnt)
.n4:    ld l,a
        ld h,0
        ld b,4
        jp pnum

debrief_page:
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_ok_hu
        call ov_lang
        ld a,(game_mode)
        cp GM_TUT
        jr nz,.t
        ld de,s_tutok
.t:     ld b,2
        ld a,2
        call scr_ctext
        call debrief_stats
        call be.drow            ; bonus task result (2026-12-21)
        ld de,s_space
        ld b,23
        ld a,2
        call scr_ctext
        jp cd_wait              ; + the mission code (trail.asm)

fail_page:
        call music_sad
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_fail_hu
        call ov_lang
        ld b,2
        ld a,3
        call scr_ctext
        ld de,s_tout_hu
        call ov_lang
        ld a,(mis_rec+MR_TYPE)  ; reconnaissance: attacked before the report
        cp MT_RECON             ; (the alarm fails it at once, so with
        ld hl,o_rcnf_hu         ; conv_alert set it was not the clock)
        jr z,.r
        ld hl,o_phf_hu          ; photographs (spfoto.asm) the same
        cp MT_PHOTO
        jr z,.r
        cp MT_PHOTH
        jr nz,.to
.r:
        ld a,(mis_state)        ; after the report attacks are allowed: then
        or a                    ; it was the clock (Amiga thread, 2026-12-22)
        jr nz,.to
        ld a,(conv_alert)
        or a
        jr z,.to
        ex de,hl
        call ov_lang
.to:    ld b,4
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
        ld de,s_hosp1_hu
        call ov_lang
        ld b,1
        ld a,3
        call scr_ctext
        ld de,s_hosp2_hu
        call ov_lang
        ld b,3
        ld a,1
        call scr_ctext
        ld de,s_hosp3_hu
        call ov_lang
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
        ld de,s_lost_hu
        call ov_lang
        ld b,20
        ld a,3
        call scr_ctext
        ld de,s_fail_hu
        call ov_lang
        ld b,21
        ld a,1
        call scr_ctext
retry_ask:
        ld a,(rt_n)             ; R: the replay (trail.asm me_fail)
        cp 2
        ld de,s_rrep_hu
        call ov_lang
        ld b,22
        ld a,2
        call nc,scr_ctext
        ld de,s_retry_hu
        call ov_lang
        ld b,23
        ld a,2
        call scr_ctext
        jp scr_wait             ; NZ: back to the menu, Z: try again

