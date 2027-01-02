; =====================================================================
;  mex: in-mission extension (BUILD 298, Balázs 2026-12-25 "Mindet csináld
;  meg"): own torpedo director, lying on the bottom, the crew's experience,
;  targets on the coast.  It takes the place of the training texts t_N / u_N
;  at the start of tx_block in every mode but the training: DAT entries
;  mex_hu / mex_en = this code + its texts + the y_* texts of tx_hu / tx_en
;  at their usual offset (tools/mkdat.py), loaded by tx_load.
;  It is loaded again after every page: what must last is in vars.asm.
;  Called only through mx_go (page 0/1), which checks the mode.
; =====================================================================
K_8     equ 0x28
K_9     equ 0x2A
K_0     equ 0x2C

; ---------------------------------------------------------------------
; once a game second (sim_tick)
mx_tick:
        call gm_sec             ; gamc.asm: the schooners, or spcom.asm
        ld hl,bt_tick           ; mtick.asm
        call xc_hl
        call c,post_msg
        ld a,(cr_lv)            ; a better crew than at the last mission
        ld hl,cr_ol
        cp (hl)
        ld (hl),a
        jr z,.c
        ld de,mx_crew
        call nc,mx_say2
.c:     ld a,(rn_txt)           ; a new or loaded game: what the radio calls them
        or a
        call z,ev_kind
        ld a,(mis_rec+MR_TYPE)
                                ; breakthrough: the destroyers go up and down
        cp MT_RUN               ; before Malta (conspawn.asm)
        jr nz,.nr
        ld a,(conv_obj+7)
        sub RB_AY
        cp RB_BY-RB_AY+1
        call nc,convoy_spawn
.nr:
        jp tg_tick

; ---------------------------------------------------------------------
; ---------------------------------------------------------------------
mx_say2: ld a,2
mx_say: jp post_msg

; ---------------------------------------------------------------------
;  Own torpedo director.  8: type, angle, range, speed, ready, off; 9 / 0
;  change the value.  td_an: 10 degrees, 0 = coming at us, 9 = square,
;  18 = going away, all to the right; 19..35 the same to the left.
td_keys:
        KEYHIT K_8
        jr z,.k
        ld hl,td_f
        ld a,(hl)
        inc a
        cp 6
        jr c,.f
        xor a
.f:     ld (hl),a
        ld a,(td_rg)            ; first use: a freighter at 2.4 km
        or a
        jr nz,.bp
        ld a,24
        ld (td_rg),a
        ld a,9
        ld (td_an),a
        dec a
        ld (td_sp),a
.bp:    ld hl,beep
        jp xc_hl
.k:     ld a,(td_f)
        dec a
        cp 4
        ret nc
        ld c,-1
        ld a,(kbd+(K_9>>3))
        cpl
        and 1<<(K_9&7)
        jr nz,.d
        ld c,1
        ld a,(kbd+(K_0>>3))
        cpl
        and 1<<(K_0&7)
        jr nz,.d
        ld (td_rp),a
        KEYHIT K_9              ; a tap between two loops
        ld c,-1
        jr nz,.go
        KEYHIT K_0
        ld c,1
        ret z
        jr .go
.d:     ld hl,td_rp             ; held: at once, then again and again
        inc (hl)
        ld a,(hl)
        dec a
        jr z,.go
        cp 6
        ret c
        ld (hl),4
.go:    ld a,(td_f)
        ld hl,td_ty
        dec a
        jr z,.ty
        ld hl,td_an
        dec a
        jr z,.an
        ld hl,td_rg
        dec a
        jr z,.rg
        ld a,(td_sp)            ; 0 .. 35 knots
        add a,c
        cp 36
        ret nc
        ld (td_sp),a
        ret
.rg:    ld a,c                  ; 400 .. 6000 m
        add a,a
        add a,(hl)
        cp 4
        ret c
        cp 61
        ret nc
        ld (hl),a
        ret
.an:    ld a,(hl)
        add a,c
        cp 0xFF
        jr nz,.a1
        ld a,35
.a1:    cp 36
        jr c,.a2
        xor a
.a2:    ld (hl),a
        ret
.ty:    ld a,(hl)
        add a,c
        cp 0xFF
        jr nz,.t1
        ld a,4
.t1:    cp 5
        jr c,.t2
        xor a
.t2:    ld (hl),a
        ld e,a
        ld d,0
        ld hl,td_vt
        add hl,de
        ld a,(hl)
        ld (td_sp),a
        ret
td_rp:  db 0

; A = byte angle of td_an (10 degrees = 64/9)
td_ang: ld a,(td_an)
td_a1:  ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,9
        call div16
        ld a,l
        ret
; HL = lead, 1/65536 turns, + = to the right: Vt * sin * 117 / 64 (aim.asm)
td_lead:
        call td_ang
        call sin_a
        push af
        or a
        jp p,.p
        neg
.p:     ld e,a
        ld d,0
        ld a,(td_sp)
        call mul16x8
        ld a,117
        ex de,hl
        call mul16x8            ; C:HL
        ld b,6
.s:     srl c
        rr h
        rr l
        djnz .s
        pop af
        or a
        ret p
        jp neg_hl

; every drawn frame, over the picture.  Carry: a torpedo left while the
; director was set, C = bearing of its gate (view2.asm calls td_rec3)
mx_draw:
        call mx_dr
        ld a,(th_n)
        ld hl,td_ln
        cp (hl)
        ret z
        ld (hl),a
        ld a,(td_f)
        cp 4
        ccf
        ret nc
        call td_lead
        ex de,hl
        ld hl,(sub_head)
        or a
        sbc hl,de
        ld c,h
        scf
        ret
mx_dr:
        ld a,(sub_depth+1)
        cp 15
        ret nc
        ld a,(ext_view)
        or a
        ret nz
        call tg_draw
        ld a,(cur_shape)
        cp VS_BINO              ; binoculars, gun sights: no torpedo from there
        ret z
        ld a,(gs_on)
        or a
        ret nz
        call td_keys
        ld a,(td_f)
        or a
        ret z
        cp 4
        jp nc,.gate
        ; the measuring marks: the length such a ship would have
        ld a,(td_ty)
        ld e,a
        ld d,0
        ld hl,td_sz
        add hl,de
        ld a,(hl)
        ld de,812
        call mul16x8            ; as view.asm render_ship
        ld a,(zoom)
        or a
        jr z,.z
        add hl,hl
        add hl,hl
.z:     push hl
        ld a,(td_rg)
        ld l,a
        ld h,0
        ld de,100
        call mul_hl_de
        ex de,hl
        pop hl
        call div16              ; L = height
        push hl
        call td_ang
        call sin_a
        or a
        jp p,.p
        neg
.p:     cp 36
        jr nc,.q
        ld a,36
.q:     pop de
        ld d,0
        call mul16x8
        ld b,6                  ; half the length
.s6:    srl h
        rr l
        djnz .s6
        ld a,l
        or a
        jr nz,.w
        inc l
.w:     ld a,l
        cp 150
        jr c,.wk
        ld l,150
.wk:    ld h,0
        ex de,hl                ; DE = half
        ld hl,160
        push hl
        or a
        sbc hl,de
        call .bar
        pop hl
        add hl,de
        call .bar
        jr .txt
.bar:   push de                 ; a bar 2 px wide, 9 rows, down from the horizon
        ld bc,HORIZON*256+9     ; (below it: above it a flame would colour it)
        ld a,3
        call .b2
        pop de
        ret
.b1:    call aim_pen            ; dark while something burns
.b2:    ex de,hl
        ld hl,2
        add hl,de
        jp fill_box
.gate:  ; the gate: fire when the middle of the ship is between its posts
        call td_lead
        ex de,hl
        ld hl,(sub_head)
        or a
        sbc hl,de
        ld de,(view_brg)
        or a
        sbc hl,de
        ld b,5
        ld a,(zoom)
        or a
        jr z,.g
        ld b,3
.g:     sra h
        rr l
        djnz .g
        ld de,160
        add hl,de
        ld a,h
        or a
        jr z,.in
        dec a
        jr nz,.txt
        ld a,l
        cp 54
        jr nc,.txt
        jr .i2
.in:    ld a,l
        cp 10
        jr c,.txt
.i2:    push hl
        ld de,-8
        add hl,de
        ld bc,(HORIZON-20)*256+11
        call .b1
        pop hl
        ld de,6
        add hl,de
        ld bc,(HORIZON-20)*256+11
        call .b1
.txt:   ; the text low on the dark sea
        ld de,0
        ld hl,2
        ld bc,108*256+8
        xor a
        call fill_box           ; marks the rows as drawn (as gs_gbx)
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld bc,108*256+7
        call at_rowcol
        ld a,(td_f)
        ld de,mx_tty
        dec a
        jp z,.ty
        ld de,mx_tan
        dec a
        jp z,.an
        ld de,mx_trg
        dec a
        jr z,.rg
        ld de,mx_tsp
        dec a
        jr z,.sp
        ; ready: lead and running time
        ld a,(td_rg)
        cp 46
        ld de,mx_tfar
        jp nc,pstr
        ld de,mx_trdy
        call pstr
        call td_lead
        call abs_hl
        call deg_str
        inc de                  ; two digits before the point
        call pstr
        ld de,mx_trun
        call pstr
        ld a,(td_rg)            ; 100 m = 4.32 s at 45 knots
        ld l,a
        ld h,0
        ld de,69
        call mul_hl_de
        ld b,4
.r4:    srl h
        rr l
        djnz .r4
        ld b,3
        call pnum
        ld de,mx_ts
        jp pstr
.ty:    call pstr
        ld a,(td_ty)
        ld hl,td_tn
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr
.rg:    call pstr
        ld a,(td_rg)
        ld l,a
        ld h,0
        ld de,100
        call mul_hl_de
        ld b,4
        call pnum
        ld de,mx_tm
        jp pstr
.sp:    call pstr
        ld a,(td_sp)
        ld l,a
        ld h,0
        ld b,2
        call pnum
        ld de,mx_tkn
        jp pstr
.an:    call pstr
        ld a,(td_an)
        cp 19
        jr c,.a1
        neg
        add a,36
.a1:    ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ld b,3
        call pnum
        ld a,(td_an)            ; 0 and 180 degrees: no side
        cp 19
        ccf
        rr h
        or a
        jr z,.dg
        cp 18
        jr nz,.side
.dg:    ld de,mx_d0             ; ",0°": it goes by whole tens
        jp pstr
.side:  push hl                 ; degrees, then right / left by the sign of H
        call .dg
        pop hl
        ld de,mx_tr
        bit 7,h
        jp z,pstr
        ld de,mx_tl
        jp pstr
td_tn:  dw mx_n0, mx_n1, mx_n2, mx_n3, mx_n4

; ---------------------------------------------------------------------
;  Targets on the coast (cg_tab, page 0/1): 0..2 railway viaducts in Sicily,
;  3 the fuel depot of Lampedusa.  tg_h: hits, bit 7 destroyed.
TG_VIS  equ 7000
; A = target -> DE = dx, HL = dy (m)
tg_rel: ld e,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        ld hl,cg_tab
        add hl,de
        ld b,(hl)
        inc hl
        ld h,(hl)
        ld l,d
        push bc
        ld de,(sub_y)
        call dsub
        pop bc
        push hl
        ld h,b
        ld l,0
        ld de,(sub_x)
        call dsub
        ex de,hl
        pop hl
        ret
; HL -> tg_h of the target near
tg_ptr: ld a,(tg_n)
        ld e,a
        ld d,0
        ld hl,tg_h
        add hl,de
        ret
; carry: tg_d is out of sight.  A dark coast shows a half farther than a ship
tg_see: push de
        call tg_vis
        ld de,(tg_d)
        or a
        sbc hl,de
        pop de
        ret
; HL = how far they are seen; keeps DE
tg_vis: ld hl,(cur_vis)
        ld b,h
        ld c,l
        srl b
        rr c
        add hl,bc
        ld a,h
        cp high TG_VIS
        ret c
        ld hl,TG_VIS
        ret
; carry: night
mx_ngt: ld hl,is_night
        jp xc_hl

tg_tick:
        ld a,(clk_sec)
        ld hl,tg_al
        or a
        jr nz,.a
        ld a,(hl)
        or a
        jr z,.al
        dec (hl)
.al:    call tg_trn
        jr c,.a
        jr nz,.a
        ld a,(tg_n)
        call tg_bit
        ld de,mx_gtr
        ld a,(tg_ms)            ; only of a bridge seen before
        and c
        call nz,mx_say2
.a:     ld a,(clk_sec)
        and 3
        jr nz,.bat
        ; the nearest within 7 km
        ld hl,TG_VIS
        ld (tg_d),hl
        ld a,0xFF
        ld (tg_n),a
        ld b,TG_N
.s:     push bc
        ld a,b
        dec a
        call tg_rel
        call approx_dist
        ld de,(tg_d)
        or a
        sbc hl,de
        pop bc
        jr nc,.sn
        add hl,de
        ld (tg_d),hl
        ld a,b
        dec a
        ld (tg_n),a
.sn:    djnz .s
        ld a,(tg_n)
        inc a
        ret z
        ; first sight: tell it once
        call can_see
        jr z,.bat
        call tg_see
        jr c,.bat
        ld a,(tg_n)
        call tg_bit
        ld hl,tg_ms
        and (hl)
        jr nz,.bat
        ld a,c
        or (hl)
        ld (hl),a
        ld a,(tg_n)
        cp 3
        ld de,mx_gbr
        jr c,.m
        ld de,mx_gde
.m:     push de
        ld a,(tg_n)
        call tg_rel
        call atan2
        pop de
        jp msg_brg              ; ships.asm: normal time, a beep
.bat:   ; the coast battery: every 8 seconds, at a surfaced boat
        ld a,(tg_n)
        inc a
        ret z
        ld a,(clk_sec)
        and 7
        cp 5
        ret nz
        ld a,(sub_depth+1)
        cp 7
        ret nc
        ld hl,(tg_d)
        ld de,5000
        or a
        sbc hl,de
        ret nc
        call mx_ngt
        ld c,14                 ; hits of 256 at night
        ld a,(tg_al)            ; alarmed by our gun
        jr c,.ng
        ld c,26
        or a
        jr nz,.fi
        ld hl,(tg_d)            ; by day it sees us at 4 km
        ld de,4000
        or a
        sbc hl,de
        ret nc
        ld a,30
        ld (tg_al),a
        jr .fi
.ng:    or a
        ret z
.fi:    push bc
        ld a,6
        ld (tg_mf),a
        ld a,FX_FAR
        ld b,PAN_C
        call snd_play
        xor a
        ld (time_scale),a
        ld a,(tg_ms)            ; first round: say what it is
        bit 7,a
        set 7,a
        ld (tg_ms),a
        pop bc
        ld de,mx_gbat
        jp z,mx_say2
        call rnd
        cp c
        ld de,m_splash
        ld a,3
        jp nc,post_msg
        ld a,6
        ld c,1
        call add_damage_z
        ld a,COL_ORANGE
        ld (flash_col),a
        ld a,4
        ld (flash_t),a
        ld de,m_shelled
        ld a,2
        jp post_msg
; A = 0..3 -> A = C = its bit
tg_bit: ld b,a
        inc b
        ld a,0x80
.l:     rlca
        djnz .l
        ld c,a
        ret

; a night train every 16 minutes, two minutes on the viaduct: carry, A = its
; engine's place, 4 m units from the left end; else Z: it comes in a minute
tg_trn: ld a,(tg_n)             ; (3, 0xFF: no bridge)
        cp 3
        jr nc,.no
        ld c,a
        call tg_ptr
        ld a,(hl)
        cp 0x40                 ; bit 6: this train was hit; bit 7: no bridge
        jr nc,.no
        call mx_ngt
        jr c,.nt
.no:    or 1
        ret
.nt:
        ld a,c
        add a,a
        add a,a
        ld hl,clk_min
        add a,(hl)
        and 15
        cp 2
        jr c,.on
        xor 15                  ; NC (cp 15 set the carry until BUILD 335: a train
        ret                     ; stood on every bridge all night)
.on:    or a
        ld a,(clk_sec)
        jr z,.f
        add a,60
.f:     scf
        ret

; the gun: no ship on the hair (weapons.asm).  HL = set range -> tg_sh:
; 0 nothing, 1 near miss, 2 hit; HL = where the shell falls
mx_fire:
        xor a
        ld (tg_sh),a
        ld a,(tg_n)
        inc a
        ret z
        ld a,30
        ld (tg_al),a
        call tg_ptr
        bit 7,(hl)
        jr nz,.no
        ld a,(tg_n)
        call tg_rel
        push de
        push hl
        call approx_dist
        ld (tg_d),hl
        call tg_see
        pop hl
        pop de
        jr c,.no
        call atan2
        ld de,(view_brg)
        or a
        sbc hl,de
        call abs_hl
        ld de,0x02D8
        or a
        sbc hl,de
        jr nc,.no
        ld hl,(tg_d)            ; the set range against hers, as gs_chk
        ld b,4
.d:     srl h
        rr l
        djnz .d
        ld de,60
        add hl,de
        push hl
        ld hl,(gs_rng)
        ld de,(tg_d)
        or a
        sbc hl,de
        ld c,2
        jr nc,.p
        call neg_hl
        dec c
.p:     pop de
        or a
        sbc hl,de
        jr nc,.st
        ld c,0
.st:    ld a,c
        ld (gs_res),a
        ld a,1
        ld (tg_sh),a
        inc c
        dec c
        jr nz,.no
        ld hl,(tg_d)            ; hit chance as at a ship
        ld de,24
        call div16
        ld a,l
        neg
        add a,230
        ld b,a
        call rnd
        cp b
        jr nc,.th
        ld a,2
        ld (tg_sh),a
.th:    ld hl,(tg_d)
        ret
.no:    ld hl,(gs_rng)
        ret

; the shell lands: carry = it hit the target (no splash)
mx_land:
        ld a,(tg_sh)
        cp 2
        jr z,.h
        or a
        ret
.h:     xor a
        ld (tg_sh),a
        ld a,(tg_n)
        inc a
        ret z
        ld a,8
        ld (tg_fl),a
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        call tg_trn
        jr nc,.br
        call tg_ptr
        set 6,(hl)              ; the ammunition train blows up
        inc (hl)
        inc (hl)
        call tg_win
        ld de,mx_gtrn
        jr .m2
.br:    call tg_ptr
        inc (hl)
        ld a,(hl)
        and 0x3F
        ld c,a
        ld a,(tg_n)
        cp 3
        ld a,6                  ; a viaduct stands six hits, the depot four
        ld de,mx_gho
        jr c,.n
        ld a,4
        ld de,mx_ghd
.n:     cp c
        jr z,.x
        jr c,.x
        ld a,1
        call mx_say
        scf
        ret
.x:     set 7,(hl)
        call tg_win
        ld de,mx_gxb
        ld a,(tg_n)
        cp 3
        jr c,.m2
        ld de,mx_gxd
.m2:    call mx_say2
        ld a,30
        ld (tg_fl),a
        ld a,FX_BOOM
        ld b,PAN_C
        call snd_play
        scf
        ret
; destroyed: the career's 7-bit counter, bit 12 of the tons of the log
; entries 22..28 (as subd.asm th_car)
tg_win: ld hl,tg_cnt
        inc (hl)
        ld a,(game_mode)
        cp GM_CAREER
        ret nz
        ld hl,car_log+1+22*4
        ld de,4
        ld b,7
.l:     ld a,(hl)
        xor 0x10
        ld (hl),a
        and 0x10
        ret nz
        add hl,de
        djnz .l
        ret

; ---------------------------------------------------------------------
; NZ when the objective of mis_rec is fulfilled
objective_done:
        ld a,(mis_rec+MR_TYPE)
        cp MT_MINE
        jp nc,gm_obj
        or a
        jr nz,.n0
        ld de,0                 ; own tonnage >= goal * 10 (hundreds)
.tons:  ld hl,(score_t)
        add hl,de
        push hl
        ld a,(mis_rec+MR_GOAL)
        ld l,a
        ld h,0
        ld de,10
        call mul_hl_de
        ex de,hl
        pop hl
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
.nd:    ld hl,kills+T_ESUB
        cp MT_SUB
        jr z,.cnt
        cp MT_FLEET
        jr z,.fleet
        cp MT_RECON
        jr z,.recon
        cp MT_LAND
        jr nc,.spec
        ; run: reach the harbour
        ld a,(docked)
        or a
        ret
.cnt:   ld a,(hl)
.cnt1:  ld hl,mis_rec+MR_GOAL
        cp (hl)
        jr nc,.yes
.no:    xor a
        ret
.yes:   or 1
        ret
.fleet: ld de,(team_t)          ; own + friendly tonnage
        jr .tons
.recon: ; a merchant within 6 km for 15 game minutes
        ld ix,ships
        ld b,MAX_SHIPS
.rl:    ld a,(ix+SH_TYPE)
        or a
        jr z,.rn
        cp T_DESTROYER
        jr nc,.rn
        ld a,(ix+SH_DIST+1)
        cp 6000/256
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
.spec:  ; special: lie stopped on the surface at the point (at night if asked)
        call sp_point
        push de
        ld de,(sub_x)
        call dsub
        pop de
        push hl
        ld hl,(sub_y)
        ex de,hl
        call dsub
        ex de,hl
        pop hl
        call approx_dist
        push hl
        call sp_point
        pop hl
        ld e,(iy+3)
        ld d,0
        ex de,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        or a
        sbc hl,de
        jp nc,.no               ; not at the point yet
        ld de,t_spsurf
        ld a,(sub_depth+1)
        cp 6
        jr nc,.sph
        ld a,(sub_spd+1)
        or a
        jr z,.sst
        inc a
        jr nz,.sph
.sst:   bit 7,(iy+2)
        jr z,.snt
        call mx_ngt
        ld de,t_spdark
        jr nc,.sph
.snt:   ld a,(mis_rcn)
        or a
        jr nz,.sp1
        ld de,m_landgo
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr z,.sg
        ld de,m_rescgo
.sg:    ld a,1
        call post_msg
.sp1:   ld hl,mis_rcn
        inc (hl)
        ld b,(hl)
        push bc
        call sp_point
        pop bc
        ld a,(iy+2)
        and 0x7F
        dec a
        cp b
        jp nc,.no
        ld de,m_landok
        ld a,(mis_rec+MR_TYPE)
        cp MT_LAND
        jr z,.so
        ld de,m_rescok
.so:    ld a,3
        call post_msg
        jp .yes
.sph:   ld a,2
        call post_msg
        jp .no

; ---- the picture ----
tg_draw:
        ld a,(tg_n)
        inc a
        ret z
        dec a
        call tg_rel
        push hl
        call tg_vis
        ld b,h
        ld c,l
        pop hl
        call cd_at
        ret c
        ld hl,2664              ; pixels per 64 m
        ld a,(zoom)
        or a
        jr z,.z
        ld hl,10656
.z:     call div16
        ld (tg_u),hl
        call tg_ptr
        ld a,(hl)
        ld (tg_st),a
        ld a,(tg_n)
        cp 3
        ld hl,tg_sb
        jr c,.l
        ld hl,tg_sd
.l:     ld e,1
        call tg_li
.e:     call tg_trn             ; the train: engine and five wagons
        jr nc,.nt
        sub 32
        ld d,a
        ld b,6
.tw:    push bc
        push de
        ld a,b                  ; first the engine, higher
        cp 6
        ld a,11
        jr z,.t1
        dec a
.t1:    ld c,a
        ld a,d
        ld (tg_x1),a
        sub 5
        ld (tg_x0),a
        add a,32                ; only what is on the viaduct
        cp 68                   ; (the hillsides hide the rest)
        jr nc,.t2
        ld a,c
        sub 8
        ld b,a
        ld a,c
        ld c,b
        ld e,1
        call tg_box
.t2:    pop de
        ld a,d
        sub 6
        ld d,a
        pop bc
        djnz .tw
        ld a,d                  ; its lamp
        add a,36
        ld (tg_x0),a
        inc a
        ld (tg_x1),a
        add a,32
        cp 64
        jr nc,.nt
        ld a,10
        ld c,1
        ld e,3
        call tg_box
.nt:    ld a,(tg_st)
        rlca
        jr nc,.nf
        ; destroyed: broken ends hang into the gap, rubble below, and the
        ; flames and smoke of a burning ship (fire.asm); higher while it
        ; blows up (Balázs 2026-12-26: "ezt nem tudom értelmezni")
        ld a,(tg_n)
        cp 3
        ld hl,tg_br
        ld e,1
        call c,tg_li
.nf:    ld hl,tg_fl             ; a shell bursts, or it blows up
        ld a,(hl)
        or a
        ld a,12
        jr nz,.b
        ld a,(tg_st)
        rlca
        jr nc,.nb
        ld a,7
        jr .h
.b:     dec (hl)
.h:     call tg_px
        ld a,l
        srl a
        srl a
        ld d,a                  ; rs_off: the flames rise from the ground
        ld e,HORIZON+1
        ld (rs_wl),de
        ld (rs_h),hl            ; (a byte; rs_l follows)
        ld a,46
        call tg_px
        ld (rs_l),hl
        ld a,-20
        call tg_pc
        ld (rs_left),hl
        push ix
        ld ix,tg_sb+2           ; (bytes that read as a sinking warship)
        call sf_one 
        pop ix
.nb:    ld hl,tg_mf             ; the battery's muzzle flash
        ld a,(hl)
        or a
        jr z,.ns
        dec (hl)
        ld hl,256*80+74         ; a jet at the end of her barrel
        ld (tg_x0),hl
        ld a,10
        ld c,1
        ld e,3
        call tg_box
.ns:    ; the gun sight: its range, as of a ship (AIMING AID)
        ld a,(gs_on)
        dec a
        ret nz
        ld a,(aid_aim)
        or a
        ret z
        ld a,(aim_best)         ; a ship is on the hair
        inc a
        ret nz
        ld a,(tg_st)
        rlca
        ret c
        ld hl,(cd_xc)
        ld de,-140
        add hl,de
        ld a,h
        or a
        ret nz
        ld a,l
        cp 40
        ret nc
        ld a,3
        ld (txt_fg),a
        xor a
        ld (txt_bg),a
        ld hl,(cd_d)
        jp gs_draw.pd

; box tg_x0 .. tg_x1, A = top above the water, C = height (4 m units), E = colour
tg_box: ld hl,.c+1
        ld (hl),e
        push bc
        call tg_px              ; top row
        ld a,l
        cp HORIZON-20           ; the label row stays free
        jr c,.y
        ld a,HORIZON-20
.y:     ld b,a
        ld a,HORIZON
        sub b
        ex (sp),hl              ; L = height
        push af
        ld a,l
        call tg_px
        pop af
        ld b,a
        ld c,l
        inc c                   ; not below the horizon
        add a,c
        cp HORIZON+2
        jr c,.h
        ld a,HORIZON+1
        sub b
        ld c,a
.h:     pop hl
        push bc
        ld a,(tg_x1)
        call tg_pc
        push hl
        ld a,(tg_x0)
        call tg_pc
        ex de,hl
        pop hl
        or a
        sbc hl,de
        add hl,de
        jr nz,.w
        inc hl
.w:     pop bc
.c:     ld a,1
        jp fill_box
; A (signed, 4 m units) -> HL = its column
tg_pc:  call tg_px
        ld de,(cd_xc)
        add hl,de
        ret
; A (signed, 4 m units) -> HL = pixels
tg_px:  or a
        jp p,.p
        neg
        call .p
        jp neg_hl
.p:     ld de,(tg_u)
        call mul16x8
        ld b,4
.s:     srl h
        rr l
        djnz .s
        ret
; the boxes of a list (tg_sb), E = colour
tg_li:  ld a,(hl)
        cp 0x7F
        ret z
        inc hl
        ld (tg_x0),a
        ld a,(hl)
        inc hl
        ld (tg_x1),a
        ld a,(hl)
        inc hl
        ld b,a
        or a
        jp p,.k
        ld a,(tg_st)
        rlca
        jr c,tg_li
.k:     push hl
        push de
        push bc
        ld a,b
        and 15
        ld l,a
        xor b
        rrca
        rrca
        rrca
        rrca
        and 7
        jr nz,.g
        ld a,l
.g:     ld c,a
        ld a,l
        call tg_box
        pop bc
        pop de
        ld hl,(tg_x0)           ; a box left of the middle: its mirror image too
        xor a
        sub l
        ld l,h
        ld h,a                  ; H = -x0
        xor a
        sub l                   ; A = -x1
        bit 7,l
        ld l,a
        ld (tg_x0),hl
        pop hl
        jr nz,.k
        jr tg_li
; the viaduct: 240 m of arches 32 m high.  At each end the line runs through a
; portal straight into a hillside that slopes gently away (Balázs 2026-12-26:
; "itt miért ér véget a híd?", "a domb túl meredek, hogy jön le ott a vonat?");
; the two guns of the battery stand on the terrace of the right hill.  The depot (vars.asm): three tanks.
; x0, x1, then bit 7: falls, bits 4-6: height (0: down to the water), bits 0-3:
; top; a box left of the middle (x1 < 0) is drawn on the right too
tg_sb:
        db -34,-9,0x18,  -9,9,0x98,  -31,-29,0x07,  -21,-19,0x07
        db -11,-9,0x07,  -1,1,0x87
        db -33,-27,0x17,  -23,-17,0x17,  -13,-7,0x17,  -3,3,0x97
        db -38,-34,0x0C,  -50,-38,0x0B,  -76,-50,0x08,  -88,-76,0x07
        db -100,-88,0x06,  -112,-100,0x04,  -127,-112,0x02
        db 53,57,0x2A,  57,62,0x1A,  65,69,0x2A,  69,74,0x1A      ; two guns
        db 0x7F
tg_br:  db -9,-7,0x17,  -7,-5,0x16,  -4,-1,0x02,  0x7F      ; the ruins
