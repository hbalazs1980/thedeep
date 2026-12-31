; =====================================================================
;  THE DEEP - tengeralattjáró-szimulátor Enterprise 128-ra
;  Z80 assembly, sjasmplus.  Loads as an EXOS type-5 (.COM) program.
; =====================================================================
        DEVICE NOSLOT64K

; ---- memory / hardware -------------------------------------------------
        IFNDEF SAVE_NAME
            DEFINE SAVE_NAME "THEDEEP1.SAV"   ; slot digit = game.asm SAVE_SLOT
        ENDIF
ALARM_T     equ 150
SEG_VA      equ 0xFC        ; view buffer A + status + msg + LPT
SEG_PN      equ 0xFD        ; panel bitmap
SEG_VB      equ 0xFE        ; view buffer B

NICK_VA     equ 0x0000
NICK_VB     equ 0x8000
NICK_STAT   equ 0x2800
NICK_MSG    equ 0x2C00
NICK_LPT    equ 0x3000
NICK_LPTB   equ 0xB000        ; second LPT (buffer B shown), in SEG_VB
        ASSERT low (NICK_LPT>>4) == low (NICK_LPTB>>4)
NICK_PANEL  equ 0x4000

WIN         equ 0xC000      ; page 3 window
VIEW_H      equ 128
HORIZON     equ 56
ROWB        equ 80

        MACRO MAPSEG seg
            ld a,seg
            ld (cur_p3),a
            out (0xB3),a
        ENDM

        ORG 0x00F0
        db 0,5
        dw prog_end-0x0100
        ds 12,0

; =====================================================================
start:
        ld sp,stack_top
        ; keep EXOS' interrupt entry for later (save / load)
        ld hl,0x0038
        ld de,exos_irq
        ld bc,3
        ldir
        call alloc_segments
        ld a,SEG_VB             ; LPT B (lpt_soft at start: back_buf 0) may hold the previous run's
        call clear_seg          ; menu: exos_leave would show it (cleared = black)
        ; real requirement: 2 free segments for the page-2 overlays besides the
        ; program and the video RAM (an unexpanded 128 KB Enterprise has them)
        ld a,(seg_y)
        or a
        jr nz,.memok
        inc a                   ; A = 1, NZ
        ld (start_err),a
        jr .daterr
.memok:
        ld a,D_STR_HU
        ld b,0
        ld hl,str_block
        call dat_load
        jr nz,.daterr
        ld a,(seg_y)            ; (code2: after the intro, cine.asm ci_intro)
        ld b,a
        ld a,D_CODE3
        ld hl,WIN
        call dat_load
        call z,tx_load
.daterr:
        push af
        ld a,(seg_x)
        ld (cur_p2),a
        out (0xB2),a
        di
        ld a,0xC3
        ld (0x0038),a
        ld hl,isr
        ld (0x0039),hl
        im 1
        call snd_init
        ld a,0x30               ; video interrupt only
        out (0xB4),a
        ld a,1
        ld (isr_on),a
        ei
        pop af
        jr z,.datok             ; EXOS' black screen until the opening screen
        call video_init
        ld de,m_nodat
        ld a,(start_err)
        or a
        jr z,.e1
        ld de,m_nomem
.e1:    ld a,2
        call post_msg
        jr $
.datok: call key_load
        call map_y              ; the opening screen is a DAT overlay in code3's segment
        call dc_init            ; (it also seeds rnd_state)
        ld hl,xj_title_screen
        push hl
        ld b,0                  ; twf.asm over the start code, which is done with
        ld a,D_TWB
        ld hl,twb
        call dat_load
        ld a,D_TWA
        ld hl,twa
        jp dat_load
        ds 7                    ; (room for twa)

; =====================================================================
;  interrupt: once per frame (VINT in LPT)
; =====================================================================
isr:
        ld (isr_sp),sp
        ld sp,isr_stack_top
        push af
        push bc
        push de
        push hl
        push ix
        ld a,0x30
        out (0xB4),a
        ld hl,frame_cnt
        inc (hl)
        ; video segment FC for LPT work
        ld a,SEG_VA
        out (0xB3),a
        ld a,(swap_req)
        or a
        call nz,isr_swap
        ld a,(pal_req)
        or a
        call nz,isr_palette
        ld a,(cur_p3)
        out (0xB3),a
        call kbd_scan
        call kbd_latch
        call snd_frame
        ; alarm: cabin light flashes red
        ld a,(alarm_t)
        or a
        jr z,.na
        dec a
        ld (alarm_t),a
        ld a,(pic_on)
        or a
        jr nz,.na
        ld a,(alarm_t)
        or a
        ld a,(border_col)
        jr z,.bo
        ld a,(frame_cnt)
        and 8
        ld a,(border_col)
        jr z,.bo
        ld a,ALARM_COL
.bo:    out (0x81),a
.na:    pop ix
        pop hl
        pop de
        pop bc
        pop af
        ld sp,(isr_sp)
        ei
        reti

; write LD1 of all view entries for the buffer that was just drawn
isr_swap:
        xor a
        ld (swap_req),a
        ld a,(back_buf)         ; buffer just drawn -> show it
        xor 1
        ld (back_buf),a
        ; back_buf 1 = A shown
        ld a,0xC0|(NICK_LPT>>12)
        jr nz,.a
        ld a,0xC0|(NICK_LPTB>>12)
.a:     out (0x83),a            ; new LPT base, taken at the next frame reload
        ret

; copy view palettes (colour 0..3 of each 4-line band) from pal_buf to LPT
isr_palette:
        xor a
        ld (pal_req),a
        ld de,WIN+(LPT_E_VIEW&0x3FFF)+8
        call .one
        ld a,SEG_VB
        out (0xB3),a
        ld de,WIN+(LPT_E_VIEW&0x3FFF)+8
        call .one
        ; panel / status flash colour (border)
        ld a,(border_col)
        out (0x81),a
        ret
.one:   ld hl,pal_buf
        ld a,NB_VIEW
.lp:    ex af,af'
        REPT 4
        push hl
        ldi
        ldi
        ldi
        ldi
        pop hl
        ex de,hl
        ld bc,12
        add hl,bc
        ex de,hl
        ENDR
        ld bc,4
        add hl,bc
        ex af,af'
        dec a
        jr nz,.lp
        ret

; =====================================================================
;  keyboard
; =====================================================================
kbd_scan:
        ld hl,kbd
        ld bc,0x0A00
        ld d,0xFF
.lp:    ld a,c
        out (0xB5),a
        in a,(0xB5)
        ld (hl),a
        and d
        ld d,a
        inc hl
        inc c
        djnz .lp
        ld hl,kbd_busy          ; bit 1: a key is down or an external joystick
        ld a,(ctrl_mode)        ; is on, bit 0: work left from before
        and 2
        inc d
        jr z,.nk
        ld a,2
.nk:    or (hl)
        ld (hl),a
        ret z                   ; nothing: kbd_latch has nothing to do either
        ld a,(kmap_on)
        or a
        call nz,kbd_remap
        ld a,(ctrl_mode)
        cp 2
        ret nz
        ; external joysticks (CONTROL 1: rows 0-4, CONTROL 2: rows 5-9, port B6 bit 0)
        ; merged into the internal joystick / cursor keys (row 7) and SPACE (row 8)
        ld hl,joy_map
        ld c,0
.jl:    ld a,c
        out (0xB5),a
        in a,(0xB6)
        rrca
        jr c,.jn                ; 1 = not pressed
        ld e,(hl)
        ld d,0
        inc hl
        ld a,(hl)
        dec hl
        push hl
        ld hl,kbd
        add hl,de
        and (hl)
        ld (hl),a
        pop hl
.jn:    inc hl
        inc hl
        inc c
        ld a,c
        cp 10
        jr c,.jl
        ret
; redefined keys (in the game only, kmap_on): kbd becomes the logical
; matrix.  1) every redefined action's default key is let go,  2) it is
; pressed again if the key bound to it is down on the real keyboard.
; Bindings are unique (the menu swaps), so no key does two things.
kbd_remap:
        ld a,(kmap_n)
        or a
        ret z
        ld hl,kbd
        ld de,kphys
        ld bc,10
        ldir
        ld ix,kmap_list
        ld b,a
.p1:    ld a,(ix+0)
        call kaddr
        ld a,(hl)
        or c
        ld (hl),a
        inc ix
        inc ix
        djnz .p1
        ld ix,kmap_list
        ld a,(kmap_n)
        ld b,a
.p2:    ld a,(ix+1)
        ld hl,kphys
        call kadd2
        ld a,(hl)
        and c
        jr nz,.n2               ; not down
        ld a,(ix+0)
        call kaddr
        ld a,c
        cpl
        and (hl)
        ld (hl),a
.n2:    inc ix
        inc ix
        djnz .p2
        ret
; list the redefined actions (default, bound key) for kbd_remap
key_prepare:
        ld hl,key_def
        ld de,kmap_list
        ld c,0
        ld b,N_ACT
.l:     push bc
        ld a,(hl)
        ld bc,KB_OFS
        push hl
        add hl,bc
        cp (hl)
        jr z,.s
        ld (de),a
        inc de
        ld a,(hl)
        ld (de),a
        inc de
        pop hl
        pop bc
        inc c
        jr .n
.s:     pop hl
        pop bc
.n:     inc hl
        djnz .l
        ld a,c
        ld (kmap_n),a
        ret
; A = key code -> HL = its kbd byte, C = bit mask (keeps B)
kaddr:  ld hl,kbd
kadd2:  ld c,a
        rrca
        rrca
        rrca
        and 15
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a
        ld a,c
        and 7
        ld c,1
        ret z
.s:     sla c
        dec a
        jr nz,.s
        ret

; key bindings: THEDEEP.KEY (magic "K4" + N_ACT codes; K1 = 30 keys, before L; K2 = 31, before Y; K3 = 32, before U and ;)
; The magic's digit also keeps the difficulty (Balázs 2026-12-22): '4' + (difficulty xor 1),
; so "K4" = normal (files from before), "K5" easy, "K7" hard; + 4 ("K8".."K;") = torpedo
; faults switched off (BUILD 304).  Since BUILD 323: 0x40 + (difficulty xor 1)
; + 4 torpedo faults + 8 oil trail + 16 dead reckoning
; NZ if any key is redefined
key_custom:
        ld hl,key_def
        ld de,key_bind
        ld b,N_ACT
.l:     ld a,(de)
        cp (hl)
        ret nz
        inc hl
        inc de
        djnz .l
        ret

; per row: kbd index, AND mask  (fire, up, down, left, right)
joy_map:
        db 8,0xBF, 7,0xF7, 7,0xFD, 7,0xDF, 7,0xFB
        db 8,0xBF, 7,0xF7, 7,0xFD, 7,0xDF, 7,0xFB

; key codes: (row<<3)|bit  ->  test with KEY macro
        MACRO KEYTEST code      ; Z = pressed? -> returns NZ if pressed
            ld a,(kbd+(code>>3))
            cpl
            and 1<<(code&7)
        ENDM

K_N     equ 0x00
K_B     equ 0x02
K_C     equ 0x03
K_V     equ 0x04
K_TAB   equ 0x17
K_G     equ 0x0A
K_J     equ 0x30
K_F3    equ 0x22
K_1     equ 0x19
K_2     equ 0x1E
K_3     equ 0x1D
K_4     equ 0x1B            ; fixed keys (not remappable): 4 salvo size
K_5     equ 0x1C            ; 5 oil / debris decoy
K_6     equ 0x1A            ; 6 repair party at sea
K_7     equ 0x18            ; 7 radio: answer (VETTEM / ROGER)
K_X     equ 0x05
K_Z     equ 0x06
K_LSH   equ 0x07
K_H     equ 0x08
K_D     equ 0x0B
K_S     equ 0x0D
K_A     equ 0x0E
K_Q     equ 0x11
K_R     equ 0x13
K_T     equ 0x14
K_ERASE equ 0x2E            ; fixed key: time warp one step down (Balázs 2026-12-19)
K_E     equ 0x15
K_W     equ 0x16
K_ESC   equ 0x1F
K_STOP  equ 0x38
K_DOWN  equ 0x39
K_RIGHT equ 0x3A
K_UP    equ 0x3B
K_LEFT  equ 0x3D
RUD_HOLD equ 10                 ; frames: tap = 0.1 degree, longer = hard rudder (turn.asm)
K_ENTER equ 0x3E
K_M     equ 0x40
K_L     equ 0x34
K_O     equ 0x4A
K_I     equ 0x48
K_U     equ 0x10
K_K     equ 0x32
K_SPACE equ 0x46
K_P     equ 0x4C
K_F     equ 0x0C
K_Y     equ 0x12
K_SEMI  equ 0x33
; scr_xk values (kpress offset | bit<<8): the key that also closes its page
KX_R    equ (K_R>>3) | ((1<<(K_R&7))<<8)
KX_D    equ (K_D>>3) | ((1<<(K_D&7))<<8)
KX_L    equ (K_L>>3) | ((1<<(K_L&7))<<8)
KX_H    equ (K_H>>3) | ((1<<(K_H&7))<<8)
KX_K    equ (K_K>>3) | ((1<<(K_K&7))<<8)
K_F1    equ 0x27

; edge detection: call once per frame; kpress = newly pressed bits
kbd_edges:
        ; presses latched by the interrupt since the last call (a slow
        ; frame, e.g. a chart redraw, must not lose a short key press)
        di
        ld hl,klatch
        ld de,kpress
        ld b,10
.lp:    ld a,(hl)
        ld (de),a
        ld (hl),0
        inc hl
        inc de
        djnz .lp
        xor a
        ld (klatch_age),a
        ei
        ; F3 anywhere (Balázs 2026-12-16): music on/off.  In the mission (game
        ; tune, also on its pages) = JÁTÉKZENE (mus_game, and ZENE back on if
        ; it was off); elsewhere (menus, briefing, end pages) = ZENE (music_on)
        ld a,(kpress+4)         ; K_F3 = 0x22
        and 4
        ret z
        ld hl,music_on
        ld a,(mus_tune)
        cp low tune_game
        jr z,.gm
        ld a,(hl)
        xor 1
        ld (hl),a
        ret
.gm:    ld a,(mus_act)          ; audible now (playing and ZENE on)?
        and (hl)
        xor 1                   ; new state
        ld (mus_game),a
        jr z,.g0
        ld (hl),a               ; turning on: ZENE on too
.g0:    jp music_game

; interrupt: latch new presses (1 = up before AND down now); old ones expire
kbd_latch:
        ld a,(kbd_busy)
        or a
        ret z
        ld hl,kbd
        ld de,kbd_prev
        ld ix,klatch
        ld b,10
        ld c,0
.lp:    ld a,(de)
        cpl
        or (hl)
        cpl
        or (ix+0)
        ld (ix+0),a
        or c
        ld c,a
        ld a,(hl)
        ld (de),a
        inc hl
        inc de
        inc ix
        djnz .lp
        ld hl,kbd_busy          ; keys were down now: one more round for
        srl (hl)                ; kbd_prev; latched: until it is taken
        ld a,c
        or a
        ret z
        ld (hl),1
        ld hl,klatch_age
        inc (hl)
        ld a,(hl)
        cp 50                   ; a second; 25 lost the keys pressed as the chart began
        ret c                   ; its redraw, which takes 25 frames (BUILD 357)
        ld (hl),0
        ld hl,klatch
        ld b,10
.cl:    ld (hl),0
        inc hl
        djnz .cl
        ret

kbd_busy:   db 1

        MACRO KEYHIT code       ; NZ if newly pressed this frame
            ld a,(kpress+(code>>3))
            and 1<<(code&7)
        ENDM

        MACRO KEYDN code                ; NZ: held, or tapped between two loops
            KEYHIT code
            jr nz,.kd
            KEYTEST code
.kd:
        ENDM

any_key:        ; NZ if any key down
        ld hl,kbd
        ld b,10
        ld a,0xFF
.lp:    and (hl)
        inc hl
        djnz .lp
        cpl
        or a
        ret

wait_frame:
        ld a,(frame_cnt)
        ld b,a
.w:     halt
        ld a,(frame_cnt)
        cp b
        jr z,.w
        ret

; =====================================================================
;  random
; =====================================================================
        INCLUDE "video.asm"
        INCLUDE "text.asm"
        INCLUDE "math.asm"
        INCLUDE "sound.asm"
        INCLUDE "view.asm"
        INCLUDE "panel.asm"
        INCLUDE "ships.asm"
        INCLUDE "game.asm"
        INCLUDE "dat.asm"
        INCLUDE "screen.asm"
        INCLUDE "music.asm"
        INCLUDE "tour.asm"
        INCLUDE "trailm.asm"

; =====================================================================
;  data
; =====================================================================
        INCLUDE "gen/tables.inc"
        INCLUDE "gen/font.inc"
        INCLUDE "gen/strings.inc"
        INCLUDE "gen/palettes.inc"
        INCLUDE "gen/lpt.inc"
        INCLUDE "gen/vis.inc"
        INCLUDE "gen/panelgfx.inc"
        INCLUDE "gen/dat.inc"
        INCLUDE "gen/nmis.inc"

        INCLUDE "vars.asm"
        INCLUDE "aim.asm"           ; page 0/1 since 2026-12-16 (code3 room)
        INCLUDE "convrep.asm"       ; page 0/1, 2026-12-19
        INCLUDE "fast.asm"          ; page 0/1, 2026-12-23
        INCLUDE "egun.asm"
        INCLUDE "real.asm"          ; page 0/1, 2026-12-27 (realism)
        INCLUDE "trail.asm"         ; page 0/1, 2026-12-25 (route, mission code)
key_save:
        call key_prepare
        ld a,(difficulty)
        xor 0x41
        ld hl,(sw_oil)          ; L, H = sw_dr
        or l
        or h
        ld hl,(sw_bow)          ; L, H = sw_tf
        or l
        or h
        ld (key_magic+1),a
        ld hl,key_magic
        ld de,key_fname
        ld bc,N_ACT+2
        jp file_write

prog_end:
        ASSERT prog_end <= 0x8000
        ; a file of exactly 32502 bytes fails to LOAD about every other time on a
        ; 1 MB machine in ep128emu, whatever it holds (tesztrobot lg4.py)
        ASSERT prog_end-0x00F0 != 32502
        SAVEBIN "../build/thedeep.com",0x00F0,prog_end-0x00F0

; =====================================================================
;  page 2 extension: loaded from THEDEEP.DAT into seg_x
; =====================================================================
        ORG 0x8000
code2:
        INCLUDE "sim.asm"
        INCLUDE "mtick.asm"
        INCLUDE "view2.asm"
        INCLUDE "weapons.asm"
        INCLUDE "allies.asm"
        INCLUDE "torp.asm"
        INCLUDE "land.asm"
        INCLUDE "help.asm"
        INCLUDE "lbl.asm"
        INCLUDE "gund.asm"
        INCLUDE "shell.asm"
        INCLUDE "gen/ovs_vw2.inc"
        INCLUDE "gen/shapes.inc"
        INCLUDE "gen/pics.inc"
code2_end:
        ASSERT code2_end <= 0xC000
        SAVEBIN "../build/dat/code2.bin",code2,code2_end-code2

; =====================================================================
;  page 2 overlay: menus and mission screens, loaded into seg_y.
;  It is mapped instead of code2 (map_y / map_x in game.asm): from here
;  call in-game code only through the xc_ / xj_ trampolines.
; =====================================================================
        ORG 0x8000
code3:
; gm_area: one of three overlays: the menus (menc), the steps of a lesson
; (tutc) or the additions of the other missions (gam_hu / gam_en); men_load
; and gam_load in mission.asm
GM_SZ   equ 1560
gm_area:
        INCLUDE "menu.asm"
        INCLUDE "mflow.asm"
        INCLUDE "gen/ovs_men.inc"
menc_end:
        SAVEBIN "../build/dat/menc.bin",gm_area,menc_end-gm_area
        ASSERT menc_end-gm_area <= GM_SZ
        ds GM_SZ-(menc_end-gm_area)
        INCLUDE "mission.asm"
        INCLUDE "logst.asm"
        INCLUDE "keys.asm"
        INCLUDE "train.asm"
        INCLUDE "moon.asm"
        INCLUDE "radio.asm"
        INCLUDE "radar.asm"
        INCLUDE "fire.asm"
        INCLUDE "turn.asm"
        INCLUDE "tpear.asm"
        INCLUDE "coast.asm"
        INCLUDE "gun.asm"
        INCLUDE "plane.asm"
        INCLUDE "gen/ships.inc"         ; ship sprites: render_ship maps seg_y around the blit
code3_end:
        ASSERT code3_end <= 0xC000
        SAVEBIN "../build/dat/code3.bin",code3,code3_end-code3

; ---------------------------------------------------------------------
;  tutorial tour engine: overlay over tx_block (DAT entry tourc), see
;  src/tour.asm.  Its texts (DAT tourN_hu/en) follow at TOUR_TXT.
; ---------------------------------------------------------------------
        ORG tx_block
        INCLUDE "tourc.asm"
        SAVEBIN "../build/dat/tourc.bin",tx_block,TOUR_TXT-tx_block
        INCLUDE "gen/tours.inc"
        ASSERT TOUR_TXT-tx_block+TOUR_MAX <= TX_LEN

; ---------------------------------------------------------------------
;  patrol log + hall of fame: overlay over tx_block (DAT entry logc),
;  called through the stubs in src/logst.asm
; ---------------------------------------------------------------------
        ORG tx_block
logc:
        INCLUDE "log.asm"
        MODULE bl
        INCLUDE "bonus.asm"
        ENDMODULE
        INCLUDE "gen/ovs_log.inc"
        INCLUDE "gen/mdates.inc"   ; patrol log dates (only log.asm uses them)
logc_end:
        SAVEBIN "../build/dat/logc.bin",logc,logc_end-logc
        ASSERT logc_end-logc <= TX_LEN

; ---------------------------------------------------------------------
;  career award + service record: overlay over tx_block (DAT entry
;  carc), called through the stubs in src/logst.asm
; ---------------------------------------------------------------------
        ORG tx_block
carc:
        INCLUDE "career.asm"
        INCLUDE "gen/ovs_car.inc"
carc_end:
        SAVEBIN "../build/dat/carc.bin",carc,carc_end-carc
        ASSERT carc_end-carc <= TX_LEN

; ---------------------------------------------------------------------
;  H page and bonus announcement: overlay over tx_block (DAT entry dmgc),
;  called through dm_go in src/logst.asm
; ---------------------------------------------------------------------
        ORG tx_block
dmgc:
        INCLUDE "helpo.asm"
        MODULE bh
        INCLUDE "bonus.asm"
        ENDMODULE
        INCLUDE "gen/ovs_dmg.inc"
dmgc_end:
        SAVEBIN "../build/dat/dmgc.bin",dmgc,dmgc_end-dmgc
        ASSERT dmgc_end-dmgc <= TX_LEN

; ---------------------------------------------------------------------
;  L echo sounder page: overlay over tx_block (DAT entry echoc), called
;  through the stub echo_show in src/logst.asm (it uses no code3 texts)
; ---------------------------------------------------------------------
        ORG tx_block
dcc:
        INCLUDE "dcinit.asm"
dcc_end:
        SAVEBIN "../build/dat/dcc.bin",dcc,dcc_end-dcc
        ASSERT dcc_end-dcc <= TX_LEN

        ORG tx_block
brfc:
        INCLUDE "brfl.asm"
        MODULE bb
        INCLUDE "bonus.asm"
        ENDMODULE
        INCLUDE "gen/ovs_brf.inc"
brfc_end:
        SAVEBIN "../build/dat/brfc.bin",brfc,brfc_end-brfc
        ASSERT brfc_end-brfc <= TX_LEN

        ORG tx_block
slotc:
        INCLUDE "slots.asm"
slotc_end:
        SAVEBIN "../build/dat/slotc.bin",slotc,slotc_end-slotc
        ASSERT slotc_end-slotc <= TX_LEN

        ORG tx_block
finc:
        INCLUDE "finp.asm"
        INCLUDE "gen/ovs_fin.inc"
finc_end:
        SAVEBIN "../build/dat/finc.bin",finc,finc_end-finc
        ASSERT finc_end-finc <= TX_LEN

        ORG tx_block
cinc:
        INCLUDE "cine.asm"
cinc_end:
        SAVEBIN "../build/dat/cinc.bin",cinc,cinc_end-cinc
        ASSERT cinc_end-cinc <= TX_LEN
        ASSERT tx_block+TX_LEN-ci_data >= CINE_TMAX && ci_data == CINE_BASE  ; tools/cine.py

        ORG tx_block
rndc:
        INCLUDE "rndm.asm"
        INCLUDE "gen/ovs_rnd.inc"
rndc_end:
        SAVEBIN "../build/dat/rndc.bin",rndc,rndc_end-rndc
        ASSERT rndc_end-rndc <= TX_LEN

        ORG tx_block
repc:
        MODULE rep
        INCLUDE "replay.asm"
        ENDMODULE
        INCLUDE "gen/ovs_rep.inc"
repc_end:
        SAVEBIN "../build/dat/repc.bin",repc,repc_end-repc
        ASSERT repc_end-repc <= TX_LEN

        ORG tx_block
flgc:
        MODULE flg
        INCLUDE "flag.asm"
        ENDMODULE
        INCLUDE "gen/ovs_flg.inc"
flgc_end:
        SAVEBIN "../build/dat/flgc.bin",flgc,flgc_end-flgc
        ASSERT flgc_end-flgc <= TX_LEN

        ORG tx_block
wxc:
        INCLUDE "wxch.asm"
        INCLUDE "gen/ovs_wxc.inc"
wxc_end:
        SAVEBIN "../build/dat/wxc.bin",wxc,wxc_end-wxc
        ASSERT wxc_end-wxc <= TX_LEN

        ORG 0x8000+57*80        ; a segment of its own, after the work bitmap
sprc:
        INCLUDE "sprc.asm"
sprc_end:
        SAVEBIN "../build/dat/sprc.bin",sprc,sprc_end-sprc
        ASSERT SC_H+1 == 57 && 0xC000-sprc_end > 8000

        ORG tx_block
evtc:
        INCLUDE "evt.asm"
        INCLUDE "conspawn.asm"
        INCLUDE "gen/evspr.inc"
        INCLUDE "gen/ovs_evt.inc"
evtc_end:
        SAVEBIN "../build/dat/evtc.bin",evtc,evtc_end-evtc
        ASSERT evtc_end-evtc <= TX_LEN

        ORG tx_block            ; the two cruisers, read to spr_cruiser (cr_load)
spdid:
        INCLUDE "gen/dido.inc"
        SAVEBIN "../build/dat/spdid.bin",spdid,CRU_N
        SAVEBIN "../build/dat/spcru.bin",spr_cruiser,CRU_N

        ORG tx_block
nwsc:
        INCLUDE "news.asm"
        INCLUDE "gen/ovs_nws.inc"
nwsc_end:
        SAVEBIN "../build/dat/nwsc.bin",nwsc,nwsc_end-nwsc
        ASSERT nwsc_end-nwsc <= TX_LEN

        ORG tx_block
endc:
        INCLUDE "endp.asm"
        INCLUDE "dmg.asm"
        MODULE be
        INCLUDE "bonus.asm"
        ENDMODULE
        INCLUDE "gen/ovs_end.inc"
endc_end:
        SAVEBIN "../build/dat/endc.bin",endc,endc_end-endc
        ASSERT endc_end-endc <= TX_LEN


        ORG tx_block
keyc:
        INCLUDE "keysm.asm"
        INCLUDE "gen/ovs_key.inc"
keyc_end:
        SAVEBIN "../build/dat/keyc.bin",keyc,keyc_end-keyc
        ASSERT keyc_end-keyc <= TX_LEN

        ORG tx_block
fpm:
        INCLUDE "fpmenu.asm"
fpm_end:
        SAVEBIN "../build/dat/fpm.bin",fpm,fpm_end-fpm
        ASSERT fpm_end-fpm <= TX_LEN

; ---------------------------------------------------------------------
;  SETTINGS menu: overlay over mis_tab (free in the main menu), DAT entry
;  setc, loaded by the set_menu / game_menu stubs in menu.asm (2026-12-19: code3 room
;  for the MY UNIFORM menu item)
; ---------------------------------------------------------------------
        ORG mis_tab
setc:
        INCLUDE "setm.asm"
setc_end:
        SAVEBIN "../build/dat/setc.bin",setc,setc_end-setc
        ASSERT setc_end <= pal16+PIC_BANDS*8 ; (pal16: loaded with every picture) txt_buf is only used by the briefing
        DISPLAY "setc left ",/D,pal16+PIC_BANDS*8-setc_end

; ---------------------------------------------------------------------
;  enemy aircraft: in-game overlay over mis_tab .. spr_buf (only used
;  before a mission starts), DAT entry airc, loaded by air_load
; ---------------------------------------------------------------------
        ORG mis_tab
airc:
        INCLUDE "air.asm"
airc_end:
        SAVEBIN "../build/dat/airc.bin",airc,airc_end-airc
        ASSERT airc_end <= spr_buf+4*70

; ---------------------------------------------------------------------
;  subc: in-game overlay in SEG_VB above view buffer B (page 3 address
;  WIN+0x2800, up to the LPT at 0x3000), DAT entry subc, run via zc_hl
; ---------------------------------------------------------------------
        ORG WIN+0x2800
subc:
        INCLUDE "subc.asm"
subc_end:
        SAVEBIN "../build/dat/subc.bin",subc,subc_end-subc
        ASSERT subc_end <= WIN+(NICK_LPTB&0x3FFF)

; ---------------------------------------------------------------------
;  subd: second in-game overlay in SEG_VB, above LPT B (0x3960-0x3FFF):
;  torpedo salvo, oil decoy, repair at sea, Italian submarine (2026-12-16)
; ---------------------------------------------------------------------
        ORG WIN+0x3960
subd:
        INCLUDE "subd.asm"
subd_end:
        SAVEBIN "../build/dat/subd.bin",subd,subd_end-subd
        ASSERT subd_end <= WIN+0x4000
        ASSERT WIN+(NICK_LPTB&0x3FFF)+LPT_SIZE <= subd

; ---------------------------------------------------------------------
;  subp: in-game overlay in SEG_PN under the panel (0x3EC0-0x3FFF, kept by
;  clear_seg): the plane spawning (2026-12-17), run via air.asm fc_hl
; ---------------------------------------------------------------------
        ORG WIN+0x3EC0
subp:
        INCLUDE "subp.asm"
subp_end:
        SAVEBIN "../build/dat/subp.bin",subp,subp_end-subp
        ASSERT subp_end <= WIN+0x4000
        ASSERT ml_dirty+64 < subp     ; index 1..64 (64 hit the first byte of subp until BUILD 297: crash)

; ---------------------------------------------------------------------
;  subq: in-game overlay in SEG_VA after LPT A (0x3950-0x39FF, video_init
;  keeps it): the Lewis gun burst (2026-12-17), run via air.asm fq_hl
; ---------------------------------------------------------------------
        ORG WIN+0x3950
subq:
        INCLUDE "subq.asm"
subq_end:
        SAVEBIN "../build/dat/subq.bin",subq,subq_end-subq
        ASSERT subq_end <= WIN+(NICK_PLPT&0x3FFF)
        ASSERT WIN+(NICK_LPT&0x3FFF)+LPT_SIZE <= subq

; ---------------------------------------------------------------------
;  subr: in-game overlay in SEG_VA after the message row (0x2F20-0x2FFF,
;  video_init keeps it): plane target pick (2026-12-17), run via air.asm fq_hl
; ---------------------------------------------------------------------
        ORG WIN+0x2F20
subr:
        INCLUDE "subr.asm"
subr_end:
        SAVEBIN "../build/dat/subr.bin",subr,subr_end-subr
        ASSERT subr_end <= WIN+(NICK_LPT&0x3FFF)
        ASSERT WIN+(NICK_MSG&0x3FFF)+10*ROWB <= subr

; ---------------------------------------------------------------------
;  subt: patrol-view overlay in SEG_VA where the pages have their LPT (0x3A00-
;  0x3BFF), loaded by panel_init: the wakes of the torpedoes
; ---------------------------------------------------------------------
        ORG WIN+(NICK_PLPT&0x3FFF)
subt:
        INCLUDE "subt.asm"
subt_end:
        SAVEBIN "../build/dat/subt.bin",subt,subt_end-subt
        DISPLAY "subt left ",/D,WIN+(NICK_PROW&0x3FFF)-subt_end
        ASSERT subt_end <= WIN+(NICK_PROW&0x3FFF)
; ---------------------------------------------------------------------
;  twa, twb: fast page 0/1 code: twa from the free part of page zero up over
;  the start code, twb over key_load and
;  alloc_segments (both done with when they are loaded)
; ---------------------------------------------------------------------
        ORG 0x005C                      ; (EXOS keeps 0x30-0x5B of page 0)
twa:
        INCLUDE "twfa.asm"
twa_end:
        SAVEBIN "../build/dat/twa.bin",twa,twa_end-twa
        DISPLAY "twa left ",/D,isr-twa_end
        ASSERT twa_end <= isr
        ORG key_load
twb:
        INCLUDE "twfb.asm"
twb_end:
        SAVEBIN "../build/dat/twb.bin",twb,twb_end-twb
        DISPLAY "twb left ",/D,seg_x-twb_end
        ASSERT twb_end <= seg_x
        ORG WIN+0x2B20                  ; its other half, after the status line
subu:
        INCLUDE "subu.asm"
subu_end:
        SAVEBIN "../build/dat/subu.bin",subu,subu_end-subu
        DISPLAY "subu left ",/D,WIN+(NICK_MSG&0x3FFF)-subu_end
        ASSERT subu_end <= WIN+(NICK_MSG&0x3FFF)
        ASSERT WIN+(NICK_STAT&0x3FFF)+10*ROWB <= subu

; ---------------------------------------------------------------------
;  extp: patrol-view overlay in SEG_PN behind the panel bitmap, loaded by
;  panel_init (screw noise scan, hull + damage of the outside view)
; ---------------------------------------------------------------------
        ORG PN_COPY_END
extp:
        INCLUDE "extp.asm"
extp_end:
        SAVEBIN "../build/dat/extp.bin",extp,extp_end-extp
        ASSERT extp_end <= subp         ; (over ml_dirty: the chart is closed whenever this is loaded)
        DISPLAY "extp left ",/D,subp-extp_end

        ORG mis_tab             ; read by brfl.asm al_go at the start of a mission
        INCLUDE "alin.asm"
alin_end:
        SAVEBIN "../build/dat/alin.bin",alin,alin_end-alin

        ORG tx_block
trm:
        INCLUDE "trainm.asm"
trm_end:
TXM_BASE:                               ; texts follow (tools/mkdat.py joins txmt_hu/en)
        SAVEBIN "../build/dat/trm.bin",trm,trm_end-trm
        ASSERT trm_end-trm+TXM_LEN <= TX_LEN

        ORG gm_area
tutc:
        INCLUDE "tut.asm"
tutc_end:
        SAVEBIN "../build/dat/tutc.bin",tutc,tutc_end-tutc
        ASSERT tutc_end-tutc <= GM_SZ

; lessons 11..18 in the same place (lescom.asm): each a module, code + its texts
        ORG gm_area
        MODULE tl_esc
code:   INCLUDE "tl_esc.asm"
code_end:
        SAVEBIN "../build/dat/tlesc.bin",code,code_end-code
        DISPLAY "tl_esc left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLESC == D_TUTC+1
        ENDMODULE
        ORG gm_area
        MODULE tl_dir
code:   INCLUDE "tl_dir.asm"
code_end:
        SAVEBIN "../build/dat/tldir.bin",code,code_end-code
        DISPLAY "tl_dir left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLDIR == D_TUTC+2
        ENDMODULE
        ORG gm_area
        MODULE tl_rec
code:   INCLUDE "tl_rec.asm"
code_end:
        SAVEBIN "../build/dat/tlrec.bin",code,code_end-code
        DISPLAY "tl_rec left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLREC == D_TUTC+3
        ENDMODULE
        ORG gm_area
        MODULE tl_cst
code:   INCLUDE "tl_cst.asm"
code_end:
        SAVEBIN "../build/dat/tlcst.bin",code,code_end-code
        DISPLAY "tl_cst left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLCST == D_TUTC+4
        ENDMODULE
        ORG gm_area
        MODULE tl_map
code:   INCLUDE "tl_map.asm"
code_end:
        SAVEBIN "../build/dat/tlmap.bin",code,code_end-code
        DISPLAY "tl_map left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLMAP == D_TUTC+5
        ENDMODULE
        ORG gm_area
        MODULE tl_bow
code:   INCLUDE "tl_bow.asm"
code_end:
        SAVEBIN "../build/dat/tlbow.bin",code,code_end-code
        DISPLAY "tl_bow left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLBOW == D_TUTC+6
        ENDMODULE
        ORG gm_area
        MODULE tl_oil
code:   INCLUDE "tl_oil.asm"
code_end:
        SAVEBIN "../build/dat/tloil.bin",code,code_end-code
        DISPLAY "tl_oil left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLOIL == D_TUTC+7
        ENDMODULE
        ORG gm_area
        MODULE tl_tft
code:   INCLUDE "tl_tft.asm"
code_end:
        SAVEBIN "../build/dat/tltft.bin",code,code_end-code
        DISPLAY "tl_tft left ",/D,GM_SZ-(code_end-code)
        ASSERT code_end-code <= GM_SZ && D_TLTFT == D_TUTC+8
        ENDMODULE

        ORG gm_area
gamc:
        INCLUDE "gamc.asm"
gamc_end:
GAM_BASE:                               ; texts follow (tools/mkdat.py: gamt_hu/en)
        SAVEBIN "../build/dat/gamc.bin",gamc,gamc_end-gamc
        ASSERT gamc_end-gamc+GAM_TLEN <= GM_SZ
        ASSERT D_GAM_EN == D_GAM_HU+1 && D_SPPHOTH_EN == D_GAM_HU+11

; the special operations in the same place (spcom.asm), each a module
        ORG gm_area
        MODULE sp_mine
code:   INCLUDE "spmine.asm"
        SAVEBIN "../build/dat/spc_mine.bin",code,txb-code
        DISPLAY "sp_mine left ",/D,GM_SZ-(txb-code)-TLEN
        ASSERT txb-code+TLEN <= GM_SZ
        ENDMODULE
        ORG gm_area
        MODULE sp_photo
code:   INCLUDE "spfoto.asm"
        SAVEBIN "../build/dat/spc_photo.bin",code,txb-code
        DISPLAY "sp_photo left ",/D,GM_SZ-(txb-code)-TLEN
        ASSERT txb-code+TLEN <= GM_SZ
        ENDMODULE
        ORG gm_area
        MODULE sp_char
code:   INCLUDE "spchar.asm"
        SAVEBIN "../build/dat/spc_char.bin",code,txb-code
        DISPLAY "sp_char left ",/D,GM_SZ-(txb-code)-TLEN
        ASSERT txb-code+TLEN <= GM_SZ
        ENDMODULE
        ORG gm_area
        MODULE sp_raid
code:   INCLUDE "spraid.asm"
        SAVEBIN "../build/dat/spc_raid.bin",code,txb-code
        DISPLAY "sp_raid left ",/D,GM_SZ-(txb-code)-TLEN
        ASSERT txb-code+TLEN <= GM_SZ
        ENDMODULE
        ORG gm_area
        DEFINE SP_HARBOUR
        MODULE sp_photh
code:   INCLUDE "spfoto.asm"
        SAVEBIN "../build/dat/spc_photh.bin",code,txb-code
        DISPLAY "sp_photh left ",/D,GM_SZ-(txb-code)-TLEN
        ASSERT txb-code+TLEN <= GM_SZ
        ENDMODULE

        ORG tx_block
mex:
        INCLUDE "mex.asm"
mex_end:
MEX_BASE:                               ; texts follow (tools/mkdat.py: mext_hu/en, then
        SAVEBIN "../build/dat/mex.bin",mex,mex_end-mex ; the y_* texts at y_radar)
        ASSERT mex_end-mex+MEX_TLEN <= MEX_ROOM

        ORG tx_block
echoc:
        INCLUDE "echo.asm"
echoc_end:
ECH_TXT:                                ; e_N texts (DAT ech_hu / ech_en) loaded here
        SAVEBIN "../build/dat/echoc.bin",echoc,echoc_end-echoc
        ASSERT echoc_end-echoc+ECH_LEN+2*ECHO_N <= TX_LEN ; (echo.asm ECT behind the texts)
        ASSERT D_ECH_EN == D_ECH_HU+1

; ---------------------------------------------------------------------
;  in-mission tunes: DAT entries tune0.., each assembled at tune_buf
; ---------------------------------------------------------------------
        INCLUDE "gen/gtunes.inc"
        INCLUDE "gen/ztunes.inc"        ; tunes of the history scenes
        ASSERT D_TUNE5 == D_TUNE0+5 && NGT == 6
