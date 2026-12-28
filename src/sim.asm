; =====================================================================
;  player input and submarine physics
; =====================================================================

; telegraph speeds (kn 8.8): back, stop, slow, half, full
tel_elec:   dw -0x200, 0, 0x200, 0x500, 0x900     ; U class: 9 kn submerged
tel_dies:   dw -0x300, 0, 0x500, 0x800, 0xB40     ; 11.25 kn surfaced
; Real U-class figures (battery 65535 units, fuel 65535 units, 1 tick = 1 s):
;   battery: 9 kn ~2.5 h, 5 kn ~12 h, 2 kn ~60 h, hotel load alone ~70 h
;   charge:  ~4.5-9 h for a full charge, slower the faster the diesels drive us
;   fuel:    3800 nmi at 10 kn -> ~11 days at full speed, weeks at cruise
bat_drain:  db 5, 4, 5, 23, 116         ; 1/16 unit per second
bat_chg:    db 48, 64, 64, 48, 32       ; 1/16 unit per second (diesel)
fuel_drain: db 6, 4, 6, 9, 18           ; 1/256 unit per second
bat_frac:   db 0
REP_SEC     equ 240                     ; dockyard: 1% per section per 4 game minutes
rep_t:      dw 0
fuel_frac:  db 0

; ---------------------------------------------------------------------
bl_flood:   db 0
bl_blow:    db 0
sp_down:    db 1
sp_used:    db 1
; time warp / small chart scale on the panel at once (the panel is redrawn
; piece by piece, under strong time warp only every ~8 s)
ts_show:
        ld a,(map_on)
        or a
        ret nz                  ; the TAB chart uses the panel segment
        ld a,SEG_PN
        ld (cur_p3),a
        out (0xB3),a
        ld a,C_CREAM
        ld (txt_fg),a
        ld a,C_BLACK
        ld (txt_bg),a
        ld hl,ps_ts             ; code3 (gun.asm)
        jp yc_hl
; call when (re)entering the game loop: a SPACE still held does not fire
input_reset:
        ld a,1
        ld (sp_down),a
        ld (sp_used),a
        ret
; turn towards the ordered course: rud_want = still to go (signed),
; rud_bud = what is left of this second's turn
helm:   ld hl,0                 ; rud_want
rud_want equ $-2
        ld a,h
        push af
        call abs_hl
        ld de,0                 ; rud_bud
rud_bud equ $-2
        or a
        sbc hl,de
        jr nc,.m
        add hl,de
        ex de,hl
.m:     ld hl,(rud_bud)         ; DE = the smaller of the two
        or a
        sbc hl,de
        ld (rud_bud),hl
        pop af
        ex de,hl
        rla
        call c,neg_hl
        ex de,hl
        ld hl,(rud_want)
        or a
        sbc hl,de
        ld (rud_want),hl
        ld hl,(sub_head)
        add hl,de
        ld (sub_head),hl
        ret

; every loop, after the ticks: this picture's share of the second's turn
; (BUILD 302: she turned in one jump a game second, 11..22 pixels twice a
; second, however fast the pictures came).  rud_pool = not yet handed out,
; the rest of it goes over the 24 - tick_acc frames until the next tick.
rud_step:
        ld hl,0                 ; rud_pool
rud_pool equ $-2
        ld a,h
        or l
        ret z
        ld a,(tick_acc)
        cpl
        add a,25                ; 24 - tick_acc
        ld e,a
        ld d,0
        ld a,0                  ; frames since the last loop
rud_df  equ $-1
        cp e
        jr nc,.all
        ld l,a
        ld h,d
        call div_frac
        ld hl,(rud_pool)
        call mulfrac
.all:   ex de,hl                ; DE = the share
        ld hl,(rud_pool)
        or a
        sbc hl,de
        ld (rud_pool),hl
        ld hl,(rud_bud)         ; kept from before: one tap
        ld bc,182
        sbc hl,bc
        jr c,.s
        ld hl,0
.s:     add hl,bc
        add hl,de
        ld (rud_bud),hl
        jr helm

handle_input:
        call sh_tick            ; shell.asm
        ; --- held keys ---
        ; rudder: a tap = 0.1 degree, held for RUD_HOLD
        ; frames = hard rudder (turn rate by speed)
        xor a
        ld (rudder),a
        ld a,(map_on)                   ; full chart: arrows scroll the chart
        or a
        jr nz,.vt
        ld hl,rud_hold
        ld c,-1
        KEYDN K_LEFT
        jr nz,.rk
        ld c,1
        KEYDN K_RIGHT
        jr nz,.rk
        ld a,(hl)                       ; no arrow: next press is a new tap
        ld (hl),-1
        cp RUD_HOLD
        jr nz,.vt
        ld hl,0                         ; let go after a hold: rudder amidships
        ld (rud_want),hl
        jr .vt
.rk:    ld a,(hl)
        inc a
        jr z,.st                        ; first loop of a press
        ld a,(rud_df)
        add a,(hl)
        ld (hl),a
        cp RUD_HOLD
        jr c,.vt
        ld (hl),RUD_HOLD                ; stay at the limit
        ld a,c
        add a,a
        ld (rudder),a
        add a,a
        add a,a
        ld h,a                          ; always more than a second's turn to go
        ld l,0
        ld (rud_want),hl
        jr .vt
.st:    ld (hl),a                       ; 0; the tap
        ld de,18                ; 0.1 degree, the last figure shown (Balázs
        ld hl,(rud_want)        ; 2026-12-28; before: 0.5, X4 0.25)
        dec c
        jr z,.rs
        or a
        sbc hl,de
        jr .rw
.rs:    add hl,de
.rw:    ld (rud_want),hl
        call helm               ; at once, if the boat can turn that much
.vt:    ld a,(rud_df)           ; Z / X (turn.asm, code3)
        ld hl,view_turn
        call yc_hl
        xor a
        ld (planes),a
        ld (bl_flood),a
        ld (bl_blow),a
        ; planes, or (SPACE / fire held) + up/down = ballast blow/flood
        ld a,(map_on)
        ld hl,gs_on             ; gun sight: up/down set the range (gun.asm)
        or (hl)
        jr nz,.nd
.nmap:
        KEYTEST K_SPACE
        jr z,.pl
        KEYTEST K_UP
        jr z,.cu
        ld a,1
        ld (bl_blow),a
        ld (sp_used),a
.cu:    KEYTEST K_DOWN
        jr z,.nd
        ld a,1
        ld (bl_flood),a
        ld (sp_used),a
        jr .nd
.pl:    KEYTEST K_UP
        jr z,.nu
        ld a,-2
        ld (planes),a
.nu:    KEYTEST K_DOWN
        jr z,.nd
        ld a,2
        ld (planes),a
.nd:    ; ballast flood: held +2 a loop; a tap +4 even if it fell between two
        ; loops (Balázs 2026-12-22: "30x megnyomom, mire ... elmozdul")
        ld c,4
        KEYHIT K_W
        jr nz,.fl
        ld c,2
        KEYTEST K_W
        jr nz,.fl
        ld a,(bl_flood)
        or a
        jr z,.nw
.fl:
        ld a,(ballast)
        cp 243                  ; <= 247: the depth code takes ballast-120 signed
        jr nc,.nw
        add a,c
        ld (ballast),a
.nw:    ; blow
        KEYTEST K_S
        jr nz,.bw
        ld a,(bl_blow)
        or a
        jr z,.ns
.bw:
        ld a,(air)
        or a
        jr nz,.blow
        ld a,(warn_flags)
        bit 2,a
        jr nz,.ns
        set 2,a
        ld (warn_flags),a
        ld de,m_airlow
        ld a,3
        call post_msg
        jr .ns
.blow:  ld a,(ballast)
        cp 3
        jr c,.ns
        sub 3
        ld (ballast),a
        ld a,(frame_cnt)
        and 3
        jr nz,.ns
        ld hl,air
        dec (hl)
.ns:
        ; --- edges ---
        KEYHIT K_Q
        jr z,.nq
        ld a,(telegraph)
        cp 4
        jr nc,.nq
        inc a
        ld (telegraph),a
        call beep
.nq:    KEYHIT K_A
        jr z,.na
        ld a,(telegraph)
        or a
        jr z,.na
        dec a
        ld (telegraph),a
        call beep
.na:    KEYHIT K_E
        jr z,.ne
        ld a,(engine)
        or a
        jr nz,.toel
        ld a,(sub_depth+1)
        cp 6
        jr c,.todi
        ld de,m_nodiesel
        ld a,3
        call post_msg
        jr .ne
.todi:  ld a,1
        ld (engine),a
        call beep
        jr .ne
.toel:  xor a
        ld (engine),a
        call beep
.ne:    KEYHIT K_C
        jr z,.nc
        ld a,(compressor)
        xor 1
        ld (compressor),a
        call beep
.nc:    KEYHIT K_P
        jr z,.np
        ld a,(peri_up)
        or a
        jr nz,.pdn
        ld de,m_pdeep           ; below periscope depth (14 m) it stays
        ld a,(sub_depth+1)      ; down (Balazs 2026-12-17)
        cp 15
        jr nc,.pms
        ld a,(sec_cond+1)       ; tower below 25%: periscope wrecked
        cp 25
        jr nc,.pdn
        ld de,m_perid
.pms:   ld a,2
        call post_msg
        jr .np
.pdn:   ld a,(peri_up)
        xor 1
        ld (peri_up),a
        call beep
.np:    ld a,(sub_depth+1)      ; deeper than periscope depth: the crew
        cp 15                   ; lowers it
        jr c,.pk
        xor a
        ld (peri_up),a
.pk:    KEYHIT K_F
        jr z,.nf
        ld a,(tdepth)
        xor 1
        ld (tdepth),a
        ld de,m_tds
        jr z,.tdm
        ld de,m_tdd
.tdm:   ld a,1
        call post_msg
        call beep
.nf:    KEYHIT K_R
        jr z,.nrk
        ld hl,0
        ld (peri_rel),hl
.nrk:   KEYHIT K_N
        jr z,.nn
        ld a,(map_on)
        or a
        jr nz,.nn               ; on the chart N zooms the chart
        ld a,(zoom)
        xor 1
        ld (zoom),a
.nn:    ld a,(map_on)           ; (a code2 variable: passed in A)
        ld hl,gs_keys           ; G sight, range (gun.asm), then Y / U / ; (radar.asm)
        call yc_hl
        KEYHIT K_V
        jr z,.nv
        ld a,(ext_view)
        xor 1
        ld (ext_view),a
        ld a,1
        ld (need_pal),a
        inc a                   ; both buffers (was 1: the other one kept the
        ld (force_full),a       ; outside view's hull and lost the labels)
        ld a,0xFE
        ld (ext_ys_old),a
        ld a,(tut_step)
        cp TUT_EXT              ; training step: outside view
        jr nz,.nv
        ld a,1
        ld (tut_flag),a
.nv:    KEYHIT K_B
        jr z,.nb
        ld a,(sub_depth+1)
        cp 6
        jr nc,.nb
        ld a,(bino)             ; 0 -> 1, anything else -> 0 (a BUILD 243-245
        sub 1                   ; save, loaded one byte off, left bino = 40:
        sbc a,a                 ; xor 1 never closed the binoculars)
        and 1
        ld (bino),a
        ld (zoom),a
        ld a,1
        ld (need_pal),a
.nb:
.nn2:   KEYHIT K_M
        jr z,.nm
        ld a,(map_scale)
        inc a
        cp 3
        jr c,.ms
        xor a
.ms:    ld (map_scale),a
        xor a
        ld (map_frame),a
        call ts_show
.nm:    ld hl,ts_keys           ; T faster, ERASE slower (train.asm, code3)
        call yc_hl
        call c,ts_show
.nt:    ; fixed keys 4 salvo, 5 decoy, 6 repair (subd.asm)
        ld hl,nf_keys
        call zc_hl
        ; radio: 1 contact report, 2 attack signal, 3 status
        KEYHIT K_1
        ld a,1
        call nz,radio_key
        KEYHIT K_2
        ld a,2
        call nz,radio_key
        KEYHIT K_3
        ld a,3
        call nz,radio_key
        KEYHIT K_7              ; 7: answer the last radio message (Balazs)
        ld a,4
        call nz,radio_key
        ; gun sight: every SPACE press fires (latched, so quick taps count);
        ; Lewis sight: fires while SPACE is held (Balazs 2026-12-17), a short
        ; burst each time the muzzle flash has died down (mg_fl)
        ld a,(gs_on)
        or a
        jr z,.ngs
        dec a
        jr nz,.lw
        KEYHIT K_SPACE
        call nz,fire_gun
        jr .nsp
.lw:    KEYTEST K_SPACE
        jr nz,.lh
        KEYHIT K_SPACE
        jr z,.nsp
.lh:    ld a,(mg_fl)
        or a
        call z,fire_mg
        jr .nsp
.ngs:   ; torpedo: on release of SPACE / fire, unless it was used for ballast
        KEYTEST K_SPACE
        ld a,0
        jr z,.su
        inc a
.su:    ld hl,sp_down
        ld b,(hl)               ; previous
        ld (hl),a
        cp b
        jr z,.nsp               ; no change
        or a
        jr z,.rel
        ; pressed now: arm, unless combined with up/down
        ld a,(bl_flood)
        ld hl,bl_blow
        or (hl)
        ld (sp_used),a
        jr .nsp
.rel:   ld a,(sp_used)
        or a
        ld a,1
        ld (sp_used),a
        call z,sv_fire          ; torpedo salvo, or radar transmitter in its view
.nsp:   KEYHIT K_W
        jr z,.nwk
        ld a,(sub_depth+1)
        cp 6
        jr nc,.nwk
        ld a,FX_KLAXON
        ld b,PAN_C
        call snd_play
.nwk:   ret

beep:
        ld a,FX_BEEP
        ld b,PAN_C
        jp snd_play

; ---------------------------------------------------------------------
; one simulation tick = 1 game second
sim_tick:
        call clock_tick
        call sub_tick
        call ships_tick
        call radio_tick
        call night_tick
        call mine_tick
        call wx_heave
        call son_tick
        call rl_tick            ; real.asm
        ld hl,cr_set            ; subc.asm: the crew
        call zc_hl
        ld hl,mx_tick           ; mex.asm: bottom, crew, coast targets
        call mx_go
        ld hl,nf_tick           ; decoy, repair, (subd.asm)
        call zc_hl
        ld hl,air3              ; enemy aircraft (air.asm overlay)
        jp yc_hl

clock_tick:
        ld hl,clk_sec
        inc (hl)
        ld a,(hl)
        cp 60
        ret c
        ld (hl),0
        inc hl
        inc (hl)
        ld a,(hl)
        cp 60
        jr c,.tod
        ld (hl),0
        inc hl
        inc (hl)
        ld a,(hl)
        cp 24
        jr c,.tod
        ld (hl),0
        inc hl
        inc (hl)
.tod:
clock_tod:      ; time-of-day dependent visibility
        ld a,(clk_hour)
        add a,a
        ld b,a
        ld a,(clk_min)
        cp 30
        ld a,b
        jr c,.h
        inc a
.h:     ld (tod_idx),a
        add a,a
        ld l,a
        ld h,0
        ld de,tbl_visrange
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,mo_tod            ; moonlight (moon.asm)
        call yc_hl
        ld (mo_f),de
        jp fl_vis

; ---------------------------------------------------------------------
sub_tick:
        ; --- engine / speed ---
        ld a,(sub_depth+1)
        cp 6
        jr c,.surf
        ld a,(engine)
        or a
        jr z,.surf
        xor a
        ld (engine),a
        ld de,m_nodiesel
        ld a,3
        call post_msg
.surf:  ld a,(telegraph)
        add a,a
        ld l,a
        ld h,0
        ld a,(engine)
        or a
        ld de,tel_elec
        jr z,.te
        ld de,tel_dies
.te:    add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ; no power -> 0
        ld a,(engine)
        or a
        jr nz,.cdf
        ld a,(battery+1)
        or a
        jr nz,.pw
        ld hl,0
        jr .pw
.cdf:   ld de,(fuel)
        ld a,d
        or e
        jr nz,.pw
        ld hl,0
.pw:    ld a,(sea_state)        ; gale: on the surface three quarters
        cp 3
        jr nz,.pg
        ld a,(sub_depth+1)
        cp 6
        jr nc,.pg
        ld d,h
        ld e,l
        sra d
        rr e
        sra d
        rr e
        or a
        sbc hl,de
.pg:    ; damage limits speed
        ld a,(sec_cond+3)       ; engine room below 50%
        cp 50
        jr nc,.dl
        sra h
        rr l
.dl:    ; approach
        ld de,(sub_spd)
        or a
        sbc hl,de               ; diff
        jr z,.spok
        bit 7,h
        jr nz,.sdec
        ld bc,0x30
        or a
        sbc hl,bc
        jr nc,.sinc
        add hl,bc
        add hl,de
        jr .sset
.sinc:  ex de,hl
        add hl,bc
        jr .sset
.sdec:  ld bc,0x30
        add hl,bc
        bit 7,h
        jr nz,.sdec2
        or a
        sbc hl,bc
        add hl,de
        jr .sset
.sdec2: ex de,hl
        or a
        sbc hl,bc
.sset:  ld (sub_spd),hl
.spok:
        ; --- turning: at most 2 degrees + |spd|/8 a game second, taps and
        ; holding alike (Balázs 2026-12-23: tapping turned her much faster) ---
        ld hl,(sub_spd)
        call abs_hl
        ld b,3
.ts:    srl h
        rr l
        djnz .ts
        ld de,364
        add hl,de
        ld a,(sec_cond+4)       ; stern below 50%: half turn rate
        cp 50
        jr nc,.rf
        srl h
        rr l
.rf:    ld a,(time_scale)       ; up to X8 the second's turn is spread over the
        cp 3                    ; pictures (rud_step), else all of it now
        jr nc,.rn
        ld de,(rud_pool)
        add hl,de
        ld (rud_pool),hl
        jr .rd
.rn:    ld (rud_bud),hl
        call helm
.rd:
        ; --- move ---
        ld hl,(sub_spd)         ; (0.5 m a tick and knot, 3 pixels a metre: x 1.5)
        ld d,h
        ld e,l
        sra d
        rr e
        add hl,de
        ld de,(ext_odo)
        add hl,de
        ld (ext_odo),hl
        ld hl,(sub_spd)
        ld a,(sub_head+1)
        bit 7,h
        jr z,.fw
        call neg_hl
        add a,128
.fw:    push af
        ld a,132
        call mulfrac
        pop af
        ld ix,sub_obj
        push hl
        ld hl,(sub_obj+2)
        ld (sv_pos),hl
        ld hl,(sub_obj+4)
        ld (sv_pos+2),hl
        ld hl,(sub_obj+6)
        ld (sv_pos+4),hl
        push af
        call land_obj           ; already on land before the move? (Balázs got stuck:
        ld (gr_old),a           ; every move was undone, so she never came off)
        pop af
        pop hl
        call move_obj
        call land_obj
        or a
        jr z,.dry
        ld a,(gr_old)
        or a
        jr nz,.free
        call aground            ; ran onto land from the sea: back, stop
        jr .dry
.free:  ld a,10                 ; H page: aground hint
        ld (gr_hint),a
        ld hl,(sub_spd)         ; stuck on land: she may work off at up to 2 kn
        ld a,h
        bit 7,a
        jr z,.fp
        cp 0xFE
        jr nc,.dry
        ld hl,0xFE00
        jr .fs
.fp:    cp 2
        jr c,.dry
        ld hl,0x0200
.fs:    ld (sub_spd),hl
.dry:
        ; clamp to the patrol area; at its edge the boat turns back
        xor a
        ld (edge_f),a
        ld hl,(sub_x)
        call clamp_map
        ld (sub_x),hl
        ld hl,(sub_y)
        call clamp_map
        ld (sub_y),hl
        ld a,(edge_f)
        or a
        jr z,.nedge
        ld a,(sub_head+1)       ; about turn
        xor 0x80
        ld (sub_head+1),a
        ld de,m_edge
        ld a,2
        call post_msg
.nedge:
        ; --- depth ---
        ; target vz = (ballast-128)/2 + planes*|spd|/32  (a quarter of the
        ; old rates: 50 m in about 20 s real time at X1, Balazs 2026-12-15);
        ; the ballast term in steps of 32: 112..143 (the bar within 2.5 px of
        ; the red mark) is neutral (Balazs 2026-12-21: at the mark it still
        ; sank; 2026-12-22 "még így is merülünk": 120..135 was too narrow
        ; for +4 taps).  (b-116) is 9 bit (borrow = sign), so RRA, then
        ; AND 0xF0 = floor((b-116)/32)*16
        ; 2026-12-23 ("igy süllyedünk", bar end inside the 3 px red mark =
        ; ballast 128..147 sank at 144..147): band 116..147, i.e. px 18..22
        ld a,(ballast)          ; <= 247 (flood, leak caps)
        sub 116
        rra
        and 0xF0
        ld l,a
        rla
        sbc a,a
        ld h,a
        push hl
        ld hl,(sub_spd)
        call abs_hl             ; < 32 kn
        add hl,hl
        add hl,hl
        add hl,hl
        ld l,h
        ld h,0                  ; |spd|/32
        ld a,(planes)
        or a
        jr nz,.pn
        ld h,a
        ld l,a
.pn:    bit 7,a
        call nz,neg_hl
        pop de
        add hl,de               ; target vz
        call rl_vz              ; the bow is light after a shot (real.asm)
        ; at the surface the sub cannot rise
        ; vz += (target - vz)/8
        ld de,(sub_vz)
        or a
        sbc hl,de
        jp m,.vneg              ; rising towards the target: round up, or
        ld bc,7                 ; vz stuck at target-7 (slow rise at neutral;
        add hl,bc               ; found by the Amiga port 2026-12-22)
.vneg:  ld b,3
.vs:    sra h
        rr l
        djnz .vs
        add hl,de
        ld (sub_vz),hl
        call floor_tick         ; seabed under the boat (land.asm)
        ld hl,(sub_vz)
        ; depth += vz  (depth unsigned 8.8, vz signed)
        ld de,(sub_depth)
        bit 7,h
        add hl,de
        jr z,.vpos
        jr c,.dpos              ; negative vz, no underflow
        jr .surf0
.vpos:  jr nc,.dpos
        ld hl,0xFFFF            ; overflow -> seabed clamp below
        jr .dpos
.surf0: ; surfaced: the keel stays 4 m deep (U-class draught 4.3 m)
        ld hl,0
        ld (sub_vz),hl
        ld h,SURF_D
        ld a,(sub_depth+1)
        cp SURF_D+1
        jr c,.dset
        push hl
        ld de,m_surface
        ld a,1
        call post_msg
        pop hl
        jr .dset
.dpos:  ld a,h
        cp SURF_D
        jr c,.surf0
        ld a,(floor_d)
        ld c,a
        ld a,h
        cp c
        jr c,.dset
        ; seabed: hard if sinking >= 1 m/s or run into a rising bottom
        sub c
        cp 2
        jr nc,.hard
        ld a,(sub_vz+1)
        or a
        jr z,.soft
.hard:  push bc
        ld a,5
        ld c,5
        call add_damage_z
        ld de,m_seabed
        ld a,2
        call post_msg
        pop bc
.soft:  ld hl,0
        ld (sub_vz),hl
        ld h,c
.dset:  ld (sub_depth),hl
        ; --- resources ---
        call resources
        call crush_check
        call tubes_tick
        jp dock_check

; HL -> clamped to 600..63400 (64 km area; 64000.. = wrapped below 0)
clamp_map:
        ld a,h
        cp 0xFA
        jr nc,.lo
        ld de,600
        or a
        sbc hl,de
        jr c,.lo
        add hl,de
        ld de,63400
        or a
        sbc hl,de
        jr nc,.hi
        add hl,de
        ret
.lo:    ld hl,600
        jr .e
.hi:    ld hl,63400
.e:     ld a,1
        ld (edge_f),a
        ret

resources:
        ld a,(sub_depth+1)
        cp 6
        jr nc,.under
        ; surface: fresh air
        ld hl,(oxygen)
        ld de,300
        add hl,de
        jr nc,.ox
        ld hl,0xFFFF
.ox:    ld (oxygen),hl
        ld a,(warn_flags)
        and 0xF7
        ld (warn_flags),a
        ; compressor
        ld a,(compressor)
        or a
        jr z,.eng
        ld a,(clk_sec)
        and 1
        jr nz,.eng
        ld a,(air)
        cp 255
        jr z,.eng
        inc a
        ld (air),a
        ld a,(warn_flags)
        and 0xFB
        ld (warn_flags),a
        jr .eng
.under: ld hl,(oxygen)
        ld a,h
        or l
        jr z,.dead
        dec hl
        ld (oxygen),hl
        ld de,7000
        or a
        sbc hl,de
        jr nc,.eng
        ld a,(warn_flags)
        bit 3,a
        jr nz,.eng
        set 3,a
        ld (warn_flags),a
        ld de,m_oxylow
        ld a,2
        call post_msg
        jr .eng
.dead:  ld a,2
        ld (game_over),a
        ret
.eng:   ld a,(engine)
        or a
        jr nz,.diesel
        ; electric drain
        ld hl,bat_drain
        call tel_rate
        ld b,a
        ld a,(sec_cond+2)       ; battery room below 50%: twice the drain
        cp 50
        ld a,b
        jr nc,.bd
        add a,a
.bd:    call bat_frac16
        ld hl,(battery)
        or a
        sbc hl,de
        jr nc,.bs
        ld hl,0
        ld a,(warn_flags)
        bit 0,a
        jr nz,.bs
        set 0,a
        ld (warn_flags),a
        push hl
        ld de,m_battlow
        ld a,3
        call post_msg
        pop hl
.bs:    ld (battery),hl
        ; 20% warning (once, re-armed when charged above 25%)
        ld a,h
        cp 51
        ret nc
        ld a,(warn_flags)
        bit 4,a
        ret nz
        set 4,a
        ld (warn_flags),a
        ld de,m_bat20
        ld a,3
        jp post_msg
.diesel:
        ld hl,fuel_drain
        call tel_rate
        ld hl,fuel_frac
        add a,(hl)
        ld (hl),a
        ld de,0
        jr nc,.f0
        inc e
.f0:    ld hl,(fuel)
        or a
        sbc hl,de
        jr nc,.fs
        ld hl,0
.fs:    ld (fuel),hl
        ld a,h
        or l
        jr nz,.chg
        ld a,(warn_flags)
        bit 5,a
        ret nz
        set 5,a
        ld (warn_flags),a
        ld de,m_fuel
        ld a,3
        jp post_msg
.chg:   ; charge battery
        ld hl,bat_chg
        call tel_rate
        call bat_frac16
        ld hl,(battery)
        add hl,de
        jr nc,.bc
        ld hl,0xFFFF
.bc:    ld (battery),hl
        ld a,(warn_flags)
        and 0xFE
        ld b,a
        ld a,h
        cp 64
        ld a,b
        jr c,.b2
        and 0xEF
.b2:    ld (warn_flags),a
        ret

; hl = table indexed by telegraph -> a = entry
tel_rate:
        ld a,(telegraph)
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ret

; a = amount in 1/16 units -> de = whole units, remainder kept in bat_frac
bat_frac16:
        ld hl,bat_frac
        add a,(hl)
        ld e,a
        and 15
        ld (hl),a
        ld a,e
        rrca
        rrca
        rrca
        rrca
        and 15
        ld e,a
        ld d,0
        ret

CRUSH_D equ 150                 ; collapse depth (m), about 2.5x the test depth
crush_check:
        ; leak: pressure hull below 50% -> slowly floods
        ld a,(sec_cond+5)
        cp 50
        jr nc,.nl
        ld a,(clk_sec)
        and 3
        jr nz,.nl
        ld a,(ballast)
        cp 247
        jr nc,.nl
        inc a
        ld (ballast),a
.nl:    ld a,(sub_depth+1)
        cp 100                  ; U class: test depth 60 m, hull fails from ~100 m
        ret c
        cp CRUSH_D              ; collapse depth: the hull implodes at once
        jr nc,.lost
        ld a,(sec_cond+5)       ; pressure hull gone below 100 m: lost as well
        or a
        jr z,.lost
        ld a,ALARM_T
        ld (alarm_t),a
        ld a,(clk_sec)
        and 3
        ret nz
        ld a,(sub_depth+1)
        sub 100
        srl a
        srl a
        srl a
        srl a
        inc a
        ld c,5
        call add_damage_z
        ld a,(creak_t)
        or a
        jr z,.cr
        dec a
        ld (creak_t),a
        ret
.cr:    ld a,4
        ld (creak_t),a
        ld a,FX_CREAK
        ld b,PAN_C
        call snd_play
        ld de,m_crush
        ld a,2
        jp post_msg
.lost:  ld a,1
        ld (game_over),a
        ret

tubes_tick:
        ld a,(sec_cond)         ; bow below 50%: reload at half speed
        cp 50
        jr nc,.full
        ld a,(clk_sec)
        rrca
        ret c
.full:  ld hl,tubes
        ld b,4
.lp:    ld a,(hl)
        or a
        jr z,.nx
        cp 255
        jr z,.nx
        dec a
        jr nz,.st
        ld a,255
        ld (hl),a
        push hl
        push bc
        ld de,m_reload
        ld a,1
        call post_msg
        pop bc
        pop hl
        jr .nx
.st:    ld (hl),a
.nx:    inc hl
        djnz .lp
        ret

dock_check:
        ld a,(sub_depth+1)
        cp SURF_D+1
        jp nc,.no
        ld hl,(sub_spd)
        call abs_hl
        ld a,h
        or a
        jp nz,.no
        ld hl,(sub_x)
        ld de,PORT_X
        call dsub
        push hl
        ld hl,(sub_y)
        ld de,PORT_Y
        call dsub
        pop de
        call approx_dist
        ld de,900
        or a
        sbc hl,de
        jp nc,.no
        ; docked: resupply
        ld a,(docked)
        or a
        jr nz,.sup
        ld a,1
        ld (docked),a
        ld de,m_dock
        call dock_msg           ; convrep.asm: also ends the mission at once
.sup:   ld hl,(fuel)
        ld de,500
        add hl,de
        jr nc,.f
        ld hl,0xFFFF
.f:     ld (fuel),hl
        ld hl,(battery)
        ld de,500
        add hl,de
        jr nc,.b
        ld hl,0xFFFF
.b:     ld (battery),hl
        ld a,(air)
        add a,4
        jr nc,.a
        ld a,255
.a:     ld (air),a
        ; repairs: every section +1% per REP_SEC game seconds, all at once
        ld a,(damage)
        or a
        jr z,.d
        ld hl,(rep_t)
        inc hl
        ld (rep_t),hl
        ld de,REP_SEC
        or a
        sbc hl,de
        jr c,.d
        ld (rep_t),hl
        ld hl,sec_cond
        ld b,6
.r:     ld a,(hl)
        cp 100
        jr nc,.rn
        inc (hl)
.rn:    inc hl
        djnz .r
        call dmg_recalc
.d:     ld a,8
        ld (reserve),a
        ld hl,tubes
        ld b,4
.t:     ld (hl),255
        inc hl
        djnz .t
        ; finished?
        ld a,(docked)
        cp 2
        ret z
        ld a,(fuel+1)
        cp 255
        ret nz
        ld a,(battery+1)
        cp 255
        ret nz
        ld a,(damage)
        or a
        ret nz
        ld a,2
        ld (docked),a
        ld de,m_docked
        ld a,1
        jp post_msg
.no:    xor a
        ld (docked),a
        ret

