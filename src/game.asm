; =====================================================================
;  title, game flow, save / load
; =====================================================================
K_F2    equ 0x26

; ---------------------------------------------------------------------
; special mission point (MR_GOAL indexes sp_tab) -> HL = x, DE = y (m), IY -> record
sp_point:
        ld a,(mis_rec+MR_GOAL)
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld iy,sp_tab
        add iy,de
        ld h,(iy+0)
        ld l,0
        ld d,(iy+1)
        ld e,l
        ret
; x, y (256 m; 64 km area), minutes (+0x80: only at night), radius (16 m)
sp_tab: db 58,22,0x80|10,50     ; 0: beach on the Sicilian coast (COPP party, Husky)
        db 162,106,3,25         ; 1: the airmen's dinghy

; the overlay at tx_block of the current language: code3 texts and, before
; them, the training texts (GM_TUT) or the mission extension (src/mex.asm)
tx_load:
        call tx_sw              ; NZ: with the mission extension
        ld a,(seg_y)
        ld b,a
        ld a,(lang)
        jr nz,.m
        add a,D_TX_HU-D_MEX_HU
.m:     add a,D_MEX_HU
        ld hl,WIN+(tx_block-0x8000)
        jp dat_load
lang:   db 0

; HL = a routine of the mission extension, called from code2; training and
; the title picture: nothing, A = 0, Z, NC, HL = the range of the gun sight
mx_go:  ld a,(mx_on)
        or a
        jr z,.no
        ld a,(title_mode)
        or a
        jp z,yc_hl
        xor a
.no:    ld hl,(gs_rng)
        ret

; ---------------------------------------------------------------------
new_game_state:
        ld hl,GS_START
        ld bc,GS_END-GS_START
.z:     ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.z
        call rl_new             ; real.asm
        ld a,0xFF
        ld (pal_idx),a
        ld (view_mode),a
        ld (uw_level),a
        ld a,1
        ld (need_pal),a
        ld hl,0xFFFF
        ld (battery),hl
        ld (fuel),hl
        ld (oxygen),hl
        xor a
        ld (warn_flags),a
        ld hl,sec_cond
        ld b,6
.sc:    ld (hl),100
        inc hl
        djnz .sc
        ld a,255
        ld (air),a
        ld a,100
        ld (ballast),a
        ld hl,tubes
        ld b,4
.t:     ld (hl),255
        inc hl
        djnz .t
        ld a,8
        ld (reserve),a
        ld a,1
        ld (engine),a
        ld (map_scale),a
        ld a,3
        ld (telegraph),a
        ld hl,0x2000
        ld (sub_head),hl
        ld hl,0x800
        ld (sub_spd),hl
        ld hl,9000
        ld (sub_x),hl
        ld hl,56000
        ld (sub_y),hl
        ld a,5
        ld (clk_hour),a
        ld a,20
        ld (clk_min),a
        call clock_tod
        ld hl,40
        ld (conv_wait),hl
        ld hl,11000
        ld (cur_vis),hl
        ld a,(frame_cnt)
        ld (last_frame),a
        jp clock_tod

new_game:
        call new_game_state
        ld hl,ships
        ld bc,MAX_SHIPS*SH_SIZE
.c:     ld (hl),0
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.c
        call rt_init
        call rn_set             ; random mission: from its code
        ld hl,wx_init           ; code3 stub -> brfc overlay
        call yc_hl
        call panel_init
        call status_bar
        ld de,m_start
        ld a,1
        jp post_msg

; ---------------------------------------------------------------------
in_reset:   db 1
game_loop:
        ld a,1
        ld (kmap_on),a          ; redefined keys apply in the game
        ld hl,(loop_cnt)
        inc hl
        ld (loop_cnt),hl
        ld a,l
        and 15
        call z,fl_tick          ; ships.asm: flashes nobody sees
        call kbd_edges
        KEYHIT K_STOP
        jp nz,.pause
        ld a,(map_on)
        or a
        jr nz,.nesc
        KEYHIT K_ESC
        jp nz,.pause
.nesc:  call page_keys           ; D L H K pages (help.asm, code2)
        jr z,.nkey
.hres:  ld a,(frame_cnt)
        ld (last_frame),a
        ld a,1
        ld (in_reset),a
        jr game_loop
.nkey:
        KEYHIT K_F1                 ; save / load: choose a slot first
        jr z,.nf1
        xor a
        jr .slot
.nf1:   KEYHIT K_F2
        jr z,.nf2
        ld a,1
.slot:  ld (slot_mode),a
        ld a,(map_on)
        or a
        call nz,map_close
        ld a,(slot_mode)
        call yc_slot_pick           ; A = '1'..'5', 0 = cancelled
        push af
        call scr_close
        pop af
        or a
        jr z,.hres
        ld (SAVE_SLOT),a
        ld a,(slot_mode)
        or a
        call z,save_game
        ld a,(slot_mode)
        or a
        call nz,load_game
        jr .hres
.nf2:
        KEYHIT K_TAB
        jr z,.ntab
        ld a,(map_on)
        or a
        jr nz,.mcl
        call map_open
        jr .ntab
.mcl:   call map_close
.ntab:  ld a,(map_on)
        or a
        jr z,.nmesc
        call map_keys
        KEYHIT K_ESC
        jr nz,.mcl
        ld hl,(kpress+(K_G>>3)) ; Y, G, J, V, B close it and do their job: the radar
        ld a,h                  ; and the outside view went on behind the chart,
        or l                    ; lesson 2 waited for an echo for ever
        and 1<<(K_Y&7)
        ASSERT K_Y == K_G+8
        jr nz,.mcl
        KEYHIT K_J
        jr nz,.mcl
        ld a,(kpress+(K_V>>3))  ; (so did B's binoculars)
        and 1<<(K_V&7)|1<<(K_B&7)
        ASSERT K_V>>3 == K_B>>3
        jr nz,.mcl
        call input_reset        ; no torpedo from SPACE on the chart (BUILD 360)
.nmesc:                         ; F3 (music on/off): kbd_edges, everywhere
        ld a,(in_reset)
        or a
        jr z,.nir
        xor a
        ld (in_reset),a
        call input_reset
.nir0:
.nir:   call handle_input
        ; simulation ticks
        ld a,(frame_cnt)
        ld b,a
        ld a,(last_frame)
        ld c,a
        ld a,b
        ld (last_frame),a
        sub c
        ld c,12
        ld b,a
        ld a,(time_scale)
        cp 3
        ld a,b
        jr c,.cap
        ld c,60         ; strong warp: allow catching up after a drawn frame
.cap:   cp c
        jr c,.ok
        ld a,c
.ok:    ld (rud_df),a
        ld hl,tick_acc
        add a,(hl)
        ld (hl),a
.tl:    ld a,(tick_acc)
        cp 24                   ; one game second per 24 frames: X1 = ~2x real time (was 12, then 6)
        jr c,.rend
        sub 24
        ld (tick_acc),a
        ld a,(time_scale)
        ld e,a
        ld d,0
        ld hl,ts_ticks
        add hl,de
        ld b,(hl)
.tk:    push bc
        call sim_tick
        pop bc
        ld a,(game_over)
        or a
        jr nz,.rend
        ld a,(time_scale)
        or a
        jr z,.tk1
        djnz .tk
.tk1:   jr .tl
.rend:  call rud_step           ; the helm (sim.asm)
        ld a,(map_on)
        or a
        jr z,.rv
        call map_step
        jr .rd
.rv:    ld a,(time_scale)
        cp 3
        jr c,.rv1
        ; strong time warp: draw only every ~0.5 s, the rest goes to the simulation
        ld a,(last_rend)
        ld b,a
        ld a,(frame_cnt)
        sub b
        cp 25
        jr nc,.rv0
        call engine_sound
        jr .rd
.rv0:   ld a,(frame_cnt)
        ld (last_rend),a
.rv1:   call render_view
        call panel_step
.rd:
        ld a,(damage)
        cp 100
        jr c,.alive
        ld a,1
        ld (game_over),a
.alive: ld a,(game_over)
        or a
        jr z,.notlost
        ld a,3
        ld (mis_result),a
        jp yj_mission_end
.notlost:
        call alarm_tick
        call mission_tick
        ld a,(mis_result)
        or a
        jp nz,yj_mission_end
        jp game_loop
.pause: ld de,s_pause
        ld a,3
        call post_msg
.pw:    call wait_frame
        call kbd_edges
        KEYHIT K_M
        jr nz,.tomenu
        ld hl,kpress
        ld b,10
        xor a
.pk:    or (hl)
        inc hl
        djnz .pk
        or a
        jr z,.pw
        ld hl,0
        ld (msg_timer),hl
        ld a,(frame_cnt)
        ld (last_frame),a
        ld de,s_blank9
        ld a,1
        call post_msg
        ld a,1
        ld (in_reset),a
        jp game_loop
.tomenu:                        ; leave the mission, back to the main menu
        ld de,s_blank9
        ld a,1
        call post_msg
        ld hl,0
        ld (msg_timer),hl
        ld a,(map_on)
        or a
        call nz,map_close
        call music_stop
        jp title_screen
ts_ticks:   db 1,4,8,16,32

; =====================================================================
;  EXOS interface (save / load) - the game runs with EXOS switched off,
;  for file access we give the machine back to EXOS for a moment.
; =====================================================================
CHAN    equ 0x55

        MACRO EXOS fn
            rst 0x30
            db fn
        ENDM

; ---------------------------------------------------------------------
; leave the game: hand the machine back to EXOS and start IS-BASIC
; (the program was loaded from BASIC); a cold reset if that fails
game_exit:                      ; from menu.asm (code3) after the sound is off
        call exos_enter
        di
        ld a,low (0xF900>>4)    ; EXOS' own line parameter table
        out (0x82),a
        ld a,0xF900>>12
        out (0x83),a
        or 0x40
        out (0x83),a
        or 0x80
        out (0x83),a
        ei
        ld de,s_basicx
        EXOS 26
        ld c,0x80               ; no BASIC: cold start
        EXOS 0
        jr $
s_basicx:   db 5,'BASIC'

exos_enter:
        di
        ld a,0xFF
        out (0xB2),a            ; EXOS system segment back to page 2
        ld hl,exos_irq
        ld de,0x0038
        ld bc,3
        ldir
        ld a,0x34
        out (0xB4),a
        ei
        ret

exos_leave:
        di
        ld a,(cur_p2)
        out (0xB2),a
        ld a,0xC3
        ld (0x0038),a
        ld hl,isr
        ld (0x0039),hl
        call lpt_soft
        call snd_init
        ld a,0x30
        out (0xB4),a
        ld a,(cur_p3)
        out (0xB3),a
        ld a,(cur_p2)
        out (0xB2),a
        ld a,1
        ld (need_pal),a
        ei
        ret

save_game:                      ; (file_write: create, or overwrite in place)
        ld hl,save_magic
        ld de,save_name
        ld bc,SAVE_END-save_magic
        call file_write
        call z,car_files        ; a career save: the career files follow it
        ld de,m_saved
        ld a,3
        jr z,.p
        ld de,m_saveerr
        dec a
.p:     jp post_msg

; career mode: write THEDEEP.CAR (mis_no..car_ships) and THEDEEP.LOG
; (car_cap..car_log) from memory (after F1 save / F2 load; Balázs 2026-12-18)
; -> Z: written (or not a career)
car_files:
        ld a,(game_mode)
        sub GM_CAREER
        jr nz,.no
        ld hl,mis_no
        ld de,car_name
        ld bc,CAR_LEN
        call file_write
        ret nz
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        jp file_write
.no:    xor a
        ret

load_game:
        call exos_enter
        ld a,CHAN
        ld de,save_name
        EXOS 1                  ; open
        or a
        jr nz,.err
        ld a,CHAN
        ld de,load_buf
        ld bc,4
        EXOS 6                  ; read magic
        or a
        jr nz,.err
        ld hl,load_buf
        ld de,save_magic
        ld b,4
.cmp:   ld a,(de)
        cp (hl)
        jr nz,.err
        inc hl
        inc de
        djnz .cmp
        ld a,b
        ld (rl_n),a
        ld (rn_code),a
        call rt_init
        ld a,CHAN
        ld de,save_magic+4
        ld bc,SAVE_END-save_magic-4
        EXOS 6
        or a
        jr z,.rd
        cp 0xE4                 ; .EOF: an older, shorter save (no radio log,
        jr nz,.err              ; no route: emptied above)
.rd:
        call .cl
        ; refresh everything
        ld a,0xFF
        ld (pal_idx),a
        ld (view_mode),a
        ld (uw_level),a
        ld a,(frame_cnt)
        ld (last_frame),a
        xor a
        ld (tick_acc),a
        ld (game_over),a
        call clock_tod
        call tx_load            ; the other mode's overlay (mex / training)
        ld hl,gam_load
        call yc_hl
        call panel_init
        call status_bar
        ; a career save carries its captain, career and patrol log (Balázs:
        ; jump between two captains): they become the current career files
        call car_files
        ld de,m_loaded
        ld a,3
.msg:   jp post_msg
.err:   call .cl
        ld de,m_loaderr
        ld a,2
        jr .msg
.cl:    ld a,CHAN
        EXOS 3
        call exos_leave
        jp rl_new               ; our place on the chart is exact again (real.asm)

save_name:  db SVN_LEN
            db SAVE_NAME
SVN_LEN equ $-save_name-1
SAVE_SLOT equ save_name+8           ; the digit of THEDEEPn.SAV
load_buf    equ dat_buf+600 ; 4 bytes: the save magic (dat_buf is free then)
slot_mode:  db 0            ; 0 save, 1 load (F1 / F2)

; ask EXOS for the video segments we draw into (so EXOS never puts
; channel buffers there); give back everything else
key_reset:
        ld hl,key_def
        ld de,key_bind
        ld bc,N_ACT
        ldir
        ld hl,'K'+'4'*256
        ld (key_magic),hl
        jp key_prepare

; the wakes of the torpedoes (twfa.asm): the other buffer's wakes into this one, over the old ones too
tw_cpy: ld hl,(tw_bo)
        ld de,(tw_bp)
        push hl
        push de
        call tw_un
        call tw_nx
        jr c,.n
        ld (.w+1),a
        neg                     ; into 8 LDIs at the right one
        and 7
        add a,a
        ld (.j+1),a
        ld a,(cur_p3)
        xor SEG_VA^SEG_VB
        call sc_p2
        ld a,c
.r:     push de
        ld h,d
        ld l,e
        res 6,h
.w:     ld bc,0
.j:     jr .l
.l:     DUP 8
        ldi
        EDUP
        jp pe,.l
        pop hl
        ld c,ROWB
        add hl,bc
        ex de,hl
        dec a
        jr nz,.r
        call map_x
.n:     pop de
        pop hl
        ld bc,4
        ldir
        ret
key_load:
        call sw_def
        ld hl,key_magic
        ld de,key_fname
        ld bc,N_ACT+2
        call file_read
        jp nz,key_reset
        ld hl,(key_magic)
        ld a,l
        sub 'K'
        jp nz,key_reset
        ld a,h                  ; '4'..'7' = 0x34..: bit 2 set, '8'..: clear
        and 4
        ld (sw_tf),a
        ld a,h
        and 3
        xor 1
        ld (difficulty),a
        bit 6,h                 ; '@'..: since BUILD 323 the three switches too
        jr z,.old
        ld a,h
        and 8
        ld (sw_oil),a
        ld a,h
        and 16
        ld (sw_dr),a
        ld a,h
        and 32
        ld (sw_bow),a
        jp key_prepare
.old:   call sw_def
        jp key_prepare
alloc_segments:
        ld hl,seg_free
        ld (seg_fp),hl
        ld b,16
.lp:    push bc
        EXOS 24
        ld (exos_st+1),a
        ld a,c
        ld (exos_st+2),a
        ld a,(exos_st+1)
        pop bc
        or a
        jr nz,.done
        ld a,(exos_st+2)
        ld c,a
        cp SEG_VA
        jr z,.keep
        cp SEG_PN
        jr z,.keep
        cp SEG_VB
        jr z,.keep
        ld a,(seg_x)
        or a
        jr nz,.y
        ld a,c
        ld (seg_x),a            ; in-game code (code2, page 2)
        jr .nx
.y:     ld a,(seg_y)
        or a
        jr nz,.free1
        ld a,c
        ld (seg_y),a            ; menus and mission screens (code3, page 2)
        jr .done
.free1: ld hl,(seg_fp)
        ld (hl),c
        inc hl
        ld (seg_fp),hl
        jr .nx
.keep:  ld hl,seg_got
        inc (hl)
.nx:    ld a,(seg_got)
        cp 3
        jr z,.done
        djnz .lp
.done:  ; if we got the shared segment, keep only a token part of it so that
        ; EXOS has room for channel buffers (save / load)
        ld a,(exos_st+1)
        cp 0x7F
        jr nz,.nosh
        ld (exos_st+4),de
        ld de,0x0100
        EXOS 23
        ld (exos_st),a
.nosh:  ; free the rest
        ld hl,(seg_fp)
        ld de,seg_free
        or a
        sbc hl,de
        ret z
        ld b,l
        ld hl,seg_free
.fr:    push bc
        push hl
        ld c,(hl)
        EXOS 25
        pop hl
        pop bc
        inc hl
        djnz .fr
        ret

seg_x:      db 0
seg_y:      db 0
cur_p2:     db 0
seg_got:    db 0
seg_fp:     dw 0
seg_free    equ dat_buf     ; 16 bytes, only at start-up (before any dat_load)
exos_irq:   ds 3
exos_st:    ds 8
loop_cnt:   dw 0
last_rend:  db 0
; alarm bell and the flashing alarm lamp in the status line
alarm_tick:
        ld a,(alarm_t)
        or a
        jr nz,.on
        ld a,(alarm_shown)
        or a
        ret z
        xor a
        ld (alarm_shown),a
        jp status_bar
.on:    ld hl,bell_t
        ld a,(hl)
        or a
        jr z,.ring
        dec (hl)
        jr .lamp
.ring:  ld (hl),12
        ld a,FX_BELL
        ld b,PAN_C
        call snd_play
.lamp:  ld a,(frame_cnt)
        and 16
        ld b,a
        ld a,(alarm_shown)
        cp b
        ret z
        ld a,b
        ld (alarm_shown),a
        or a
        jp z,status_bar
        MAPSEG SEG_VA
        ld c,0
        call status_bar_c.at
        ld a,2
        ld (txt_fg),a
        ld a,1
        ld (txt_bg),a
        ld de,m_alarm8
        call pstr
        xor a
        ld (txt_bg),a
        ld b,8                  ; the lamp covers the name: redraw it later
        jp stat_inv_b
alarm_shown: db 0
bell_t:     db 0

; ---------------------------------------------------------------------
; generic small files: DE = name (length-prefixed), HL = data, BC = length
; Z = ok
file_write:
        ld (fw_hl),hl
        ld (fw_bc),bc
        ld (fw_de),de
        call exos_enter
        ld a,CHAN
        ld de,(fw_de)
        EXOS 2
        or a
        jr z,.ok
        ld a,CHAN
        EXOS 3
        ld a,CHAN
        ld de,(fw_de)
        EXOS 1
        or a
        jr nz,fw_close
.ok:    ld a,CHAN
        ld de,(fw_hl)
        ld bc,(fw_bc)
        EXOS 8
fw_close:
        push af
        ld a,CHAN
        EXOS 3
        pop hl                  ; EXDOS keeps the last sectors until the close:
        ld l,a                  ; a full or write-protected disk may only show
        push hl                 ; there, so its status counts too
        call exos_leave
        pop hl
        ld a,h
        or l
        ret
file_read:
        ld (fw_hl),hl
        ld (fw_bc),bc
        ld (fw_de),de
        call exos_enter
        ld a,CHAN
        ld de,(fw_de)
        EXOS 1
        or a
        jr nz,fw_close
        ld a,CHAN
        ld de,(fw_hl)
        ld bc,(fw_bc)
        EXOS 6
        jr fw_close
car_name:   db 11,"THEDEEP.CAR"
fw_hl:  dw 0
fw_bc:  dw 0
fw_de:  dw 0

; ---------------------------------------------------------------------
; page-2 overlays: seg_x = in-game code (code2), seg_y = menus and mission
; screens (code3). AF is kept.
map_x:  push af
        ld a,(seg_x)
        jr map_p2
; one colour of B bands black (binoculars, view2.asm)
pal_blk:ld (hl),0
        inc hl
        inc hl
        inc hl
        inc hl
        djnz pal_blk
        ret
map_y:  push af
        ld a,(seg_y)
map_p2: ld (cur_p2),a
        out (0xB2),a
        pop af
        ret
; into code3
yj_main_menu:   call map_y
                call men_load
                jp main_menu
yj_mission_end: call map_y
                jp mission_end
; HL is not kept
yc_tut_tick:    ld hl,tut_tick
                jr yc_hl
yc_help_keys:   ld hl,help_keys
                jr yc_hl
yc_dmg_show:    ld hl,dmg_show
                jr yc_hl
yc_slot_pick:   ld hl,slot_pick
                jr yc_hl
yc_echo_show:   ld hl,echo_show
yc_hl:          call map_y
                call .j
                jr map_x
.j:             jp (hl)
; from code3 into in-game code (code2, or page-0/1 code that uses it)
; SPACE released: torpedo; in the radar view the transmitter on / off
sp_fire:        ld a,(ext_view)
                and 2
                jp z,fire_torpedo
                ld hl,rad_txt
                jr yc_hl
xc_rad_dial:    call map_x
                call rad_dial
                jr map_y
xc_beep:        call map_x
                call beep
                jr map_y
xc_render_view: call map_x
                call render_view
                jr map_y
xc_new_game:    call map_x
                call new_game
                call rn_set             ; submarines, friends (am_entry)
                jr map_y
xc_load_game:   call map_x
                call load_game
                jr map_y
xc_clock_tod:   call map_x
                call clock_tod
                jp map_y
xj_title_screen: call map_x
                jp title_screen
xc_rv_panel:    call map_x            ; mission_end: the panel's chart calls code2
                call render_view
                call panel_step
                jp map_y
; from an overlay in code3: HL = a routine of code2 (no registers in)
xc_hl:          call map_x
                call yc_hl.j
                jp map_y
xj_game_loop:   call map_x
                jp game_loop
