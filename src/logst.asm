; =====================================================================
;  patrol log + hall of fame: the code (src/log.asm) is an overlay over
;  tx_block (DAT entry logc), loaded for each call; the code3 texts are
;  loaded back afterwards (tx_load).  Registers in and out are kept.
; =====================================================================
; animated history scenes (src/cine.asm, DAT cinc): A = 0 mission 1, 6 ..,
; 0xFE replay menu, 7 the closing one
cine:           push hl
                ld hl,ci_entry
        push af
        ld a,D_CINC
        jr ca_go
log_load:       push hl
                ld hl,lo_load
                jr lg_ov
log_mission:    push hl
                ld hl,lo_mission
                jr lg_ov
log_new:        push hl
                ld hl,lo_new
                jr lg_ov
hof_update:     push hl
                ld hl,lo_hofupdate
                jr lg_ov
log_view:       push hl
                ld hl,lo_view
                jr lg_ov
hof_show:       push hl
                ld hl,lo_hofshow
lg_ov:  push af
        ld a,D_LOGC
        jr ca_go
; career award + service record overlay (src/career.asm, DAT carc)
career_award:   push hl         ; award + service record page
                ld hl,ca_award
ca_ent: push af
        ld a,D_CARC
ca_go:  jp ov_go
sp_award:       push hl         ; a special operation was won
                ld hl,ca_spec
                jr ca_ent
uni_view:       push hl         ; main menu MY UNIFORM (Balázs 2026-12-19)
                ld hl,ca_view
                jr ca_ent
; D damage report (src/dmg.asm, DAT endc)
dmg_show:       push hl
                ld hl,dm_show
                jr en_go
help_ov:        push hl         ; H page body (helpo.asm, same overlay)
                ld hl,hp_entry
dm_go:  push af
        ld a,D_DMGC
        jp ov_go
; L echo sounder page (src/echo.asm, DAT echoc)
echo_show:      push hl
                ld hl,ec_show
        push af
        ld a,D_ECHOC
        jp ov_go
; free patrol setup menu (src/fpmenu.asm, DAT fpm)
fp_menu:        push hl
                ld hl,fp_entry
        push af
        ld a,D_FPM
        jp ov_go
; briefing orders lines (src/brfl.asm, DAT brfc)
wx_init:        push hl         ; weather at new_game (brfl.asm)
                ld hl,wx_entry
                jr bf_ov
les_init:       push hl         ; training lesson start (brfl.asm)
                ld hl,li_entry
bf_ov:  push af
        ld a,D_BRFC
        jp ov_go
; save slot chooser (src/slots.asm, DAT slotc): A = 0 save / 1 load
slot_pick:      push hl
                ld hl,sl_entry
        push af
        ld a,D_SLOTC
        jr ov_go
; career finale page (src/finp.asm, DAT finc)
fin_page:       push hl
                ld hl,fi_entry
        push af
        ld a,D_FINC
        jr ov_go
; random mission (src/rndm.asm, DAT rndc)
random_mission: push hl
                ld hl,rm_entry
        push af
        ld a,D_RNDC
        jr ov_go
; debriefing / fail pages (src/endp.asm, DAT endc)
end_page:       push hl
                ld hl,en_entry
en_go:  push af
        ld a,D_ENDC
        jr ov_go
; in-game K page (src/helpk.asm, in the keyc overlay)
help_keys:      push hl
                ld hl,hk_entry
        push af
        ld a,D_KEYC
        jr ov_go
; redefine keys menu (src/keysm.asm, DAT keyc)
keys_menu:      push hl
                ld hl,km_entry
        push af
        ld a,D_KEYC
        jr ov_go                ; weather, time, convoy, hospital, friends
; preload THEDEEP.DAT into RAM if there is memory (src/dcinit.asm, DAT dcc)
dc_init:        push hl
                ld hl,ci_first  ; the intro, then dk_init (cine.asm)
        push af
        ld a,D_CINC
        jr ov_go
dc_try:     db 0
fp_cfg:     db 0,0,0,0,0,2,2,0  ; weather .. friends, scouts, bombers (index: 0,1,2,4,8 an hour), Italian subs
; rare events of a patrol (src/evt.asm, DAT evtc, BUILD 311); A is passed on
convoy_spawn:   push hl         ; a new convoy (conspawn.asm)
                ld hl,ev_conv
                jr ev_go
ev_new:         push hl         ; IX = slot: a schooner or a fishing boat
                ld hl,sc_new
                jr ev_go
ev_boat:        push hl         ; IX = slot: the lifeboat of a sunk one
                ld hl,ev_bt
                jr ev_go
ev_ask:         push hl         ; its people are asked
                ld hl,ev_as
                jr ev_go
ev_hail:        push hl         ; "questioning"
                ld hl,ev_ha
                jr ev_go
ev_call:        push hl         ; a fishing boat has reported us
                ld hl,ev_ca
                jr ev_go
ev_plane:       push hl
                ld hl,ev_pl
                jr ev_go
ev_ultra:       push hl         ; a report from Malta
                ld hl,ev_ul
                jr ev_go
ev_late:        push hl         ; the time for the bonus task is up
                ld hl,ev_lt
                jr ev_go
ev_kind:        push hl         ; IX = ship: the picture of her kind (IX kept)
                ld hl,ev_kx  ; or the radio text (mex.asm)
ev_go:  push af
        ld a,D_EVTC
ov_go:  ld (.d+1),a
        pop af
        ld (.j+1),hl
        pop hl
        push af
        push bc
        push de
        push hl
        ld a,(cur_p3)
        push af
        ld a,(seg_y)
        ld b,a
.d:     ld a,0
        ld hl,WIN+(tx_block-0x8000)
        call dat_load
        pop af
        ld (cur_p3),a
        out (0xB3),a
        pop hl
        pop de
        pop bc
        pop af
.j:     call 0
        push af
        push bc
        push de
        push hl
        ld a,(cur_p3)
        push af
        call tx_load
        pop af
        ld (cur_p3),a
        out (0xB3),a
        pop hl
        pop de
        pop bc
        pop af
        ret

; the full chart (TAB): the message row of the bridge below the key row (Balázs
; 2026-12-28 "de miért nem itt alatta jelenjen meg?"): the game's own line for it
; goes into the page LPT before the lower empty lines (26 -> 16)
MR_AT   equ WIN+(NICK_PLPT&0x3FFF)+16+16*SCR_BANDS
MR_LEN  equ 16+LPT_REST_LEN-16*LPT_NREST        ; empty lines + sync tail
map_mrow:                       ; (right after scr_lpt: SEG_VA is mapped)
        ld hl,MR_AT+MR_LEN-1
        ld de,MR_AT+MR_LEN+15
        ld bc,MR_LEN
        lddr
        ld hl,WIN+(LPT_E_MSG&0x3FFF)
        ld de,MR_AT
        ld c,16                 ; (B = 0)
        ldir
        ld a,256-16
        ld (de),a
        ret
