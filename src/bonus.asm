; =====================================================================
;  Bonus tasks (Balázs 2026-12-21): optional task after the objective of
;  10 career missions, bonus-only medals (career.asm).  Included as a
;  MODULE in several tx_block overlays (dmgc: announce + H page, logc:
;  final check, endc: debriefing line); texts gen/bonus.inc (gen.py BONUS).
;  bn_st (vars.asm): 0 none, bits 0-3 task 1..10, bit 4 time up,
;  bit 5 reported done, bit 6 announced, bit 7 done.
; =====================================================================
; task kinds (high nibble of ktab) and how many (low nibble)
K_ESC   equ 0           ; escorts sunk in the whole mission (since 2026-12-23)
K_AIR   equ 1           ; aircraft shot down since then
K_SHIP  equ 2           ; ships sunk since then
K_MERCH equ 3           ; every merchant of the mission sunk (whole mission)
K_ESUB  equ 4           ; Italian submarines sunk (whole mission)
K_HULL  equ 5           ; docked with every section at HULL_MIN % or more
HULL_MIN equ 50
K_TIME  equ 6           ; docked within 6 game hours of the announcement
ktab:   db K_ESC<<4|1, K_MERCH<<4, K_ESUB<<4|1, K_ESC<<4|1, K_AIR<<4|1
        db K_SHIP<<4|2, K_HULL<<4, K_ESC<<4|2, K_TIME<<4, K_ESC<<4|1

; career missions (0-based) with a task: 5, 7, 9, 12, 17, 20, 23, 27, 30, 33
bmis:   db 4, 6, 8, 11, 16, 19, 22, 26, 29, 32
; A = task 1..10 of this career mission, Z = none (brfl.asm: bn_st at the start)
id:     ld a,(game_mode)
        cp GM_CAREER
        jr nz,.no
        ld a,(mis_no)
        ld hl,bmis
        ld bc,10*256+1
.l:     cp (hl)
        jr z,.y
        inc hl
        inc c
        djnz .l
.no:    xor a
        ret
.y:     ld a,c
        or a
        ret

; -> B = kind, C = count (bn_st must hold a task)
kn:     ld a,(bn_st)
        and 15
        ld e,a
        ld d,0
        ld hl,ktab-1
        add hl,de
        ld a,(hl)
        ld c,a
        rrca
        rrca
        rrca
        rrca
        and 15
        ld b,a
        ld a,c
        and 15
        ld c,a
        ret

; B = kind -> A = its counter now (escorts, aircraft, ships)
cnt:    ld a,b
        or a
        jr nz,.c1
        ld a,(kills+T_DESTROYER)
        ld hl,kills+T_TORPBOAT
        add a,(hl)
        ret
.c1:    dec a
        ld a,(air_k)
        ret z
        ld a,(score_n)
        ret

; NZ = the task is fulfilled now (only after the announcement)
test:   ld a,(bn_st)
        and 0x5F
        sub 0x41
        cp 10
        jr nc,.no               ; not announced (or no task), or the time is up
        call kn
        ld a,b
        cp K_MERCH
        jr nc,.abs
        call cnt
        ld hl,bn_k
        sub (hl)
.ge:    cp c                    ; A >= C: done
.ge2:   sbc a,a
        inc a
        ret
.no:    xor a
        ret
.abs:   jr nz,.n3
        ld a,(kills+T_FREIGHTER)
        ld hl,kills+T_TANKER
        add a,(hl)
        ld hl,mis_rec+MR_NM
        cp (hl)
        jr .ge2
.n3:    cp K_ESUB
        jr nz,.n4
        ld a,(kills+T_ESUB)
        jr .ge
.n4:    ld a,(docked)
        or a
        ret z
        ld a,b
        cp K_HULL
        jr nz,time
        ld hl,sec_cond          ; every section at least HULL_MIN % (D page)
        ld b,6                  ; (Balázs 2026-12-27: "25% damage" was not clear)
.hl:    ld a,(hl)
        cp HULL_MIN
        jr c,.no
        inc hl
        djnz .hl
        inc b
        ret
; K_TIME: NC = still within 6 game hours of the announcement
time:   ld hl,(mis_elapsed)
        ld de,(bn_t0)
        or a
        sbc hl,de
        ex de,hl
        ld hl,360
        or a
        sbc hl,de
        jr test.ge2             ; C over the time: Z, else NZ

; Z if the task can no longer be done (K_TIME over the time)
lost:   ld a,(bn_st)
        cpl
        and 16                  ; the time limit of the mission ran out (evt.asm ev_lt)
        ret z
        call kn
        ld a,b
        cp K_TIME
        jr z,time
.ok:    or 1
        ret

; DE = HU text -> DE = the text of (lang) (the EN text follows the HU one)
lg:     ld a,(lang)
        or a
        ret z
.s:     ld a,(de)
        inc de
        or a
        jr nz,.s
        ret
; DE = the task text of bn_st
task:   ld a,(bn_st)
        and 15
        add a,a
        ld l,a
        ld h,0
        ld de,bt_tab-2
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jr lg

; the first game minute after the objective (logst.asm bn_tick): note the
; counter and the time, tell the task on the message line
ann:    call kn
        ld a,b                  ; escorts: those sunk before count too (Balázs
        or a                    ; 2026-12-23: "először elsüllyesztettem 1 db
        call nz,cnt             ; rombolót, utána 2 tankert"): bn_k = 0
        ld (bn_k),a
        ld hl,(mis_elapsed)
        ld (bn_t0),hl
        ld hl,bn_st
        set 6,(hl)
        ld de,b_rad_hu
        call lg
        ld hl,tut_buf
        call cpy
        push hl
        call task
        pop hl
        call cpy
        xor a                   ; time warp off: a new order
        ld (time_scale),a
        ld de,tut_buf
        ld a,3
        jp post_msg
cpy:    ld a,(de)
        ld (hl),a
        or a
        ret z
        inc de
        inc hl
        jr cpy

; H page rows 17-18 (15 weather, 19.. radio log): state, then the task once it is known
hrow:   ld a,(bn_st)
        or a
        ret z
        ld de,b_lbl_hu
        call lg
        ld bc,17*256+1
        ld a,2
        call scr_text
        ld a,(bn_st)
        bit 6,a
        ld de,b_wait_hu
        jr z,.p
        call test
        ld de,b_done_hu
        jr nz,.p
        call lost
        ld de,b_fail_hu
        jr z,.p
        ld de,b_run_hu
.p:     call lg
        ld a,3
        ld (txt_fg),a
        call pstr
        ld a,(bn_st)
        bit 6,a
        ret z
        call task
        ld bc,18*256+1
        ld a,1
        jp scr_text

; debriefing rows 14-15 (bn_st bit 7 was set by log.asm)
drow:   ld a,(bn_st)
        bit 6,a
        ret z
        ld de,b_lbl_hu
        call lg
        ld bc,14*256+4
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld a,(bn_st)
        rla
        ld de,b_done_hu
        jr c,.d
        ld de,b_notd_hu
.d:     call lg
        call pstr
        call task
        ld bc,15*256+4
        ld a,1
        jp scr_text

; briefing row 15 (brfl.asm), for a mission that has a task
brow:   ld de,b_brf_hu
        call lg
        ld bc,15*256+2
        ld a,2
        jp scr_text
        INCLUDE "gen/bonus.inc"
