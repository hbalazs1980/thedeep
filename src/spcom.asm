; =====================================================================
;  Special operations (BUILD 303, Balázs 2026-12-25 "Mind a 4-et, de ezekhez
;  uj kuldetesek is kellenenek"): what every overlay at gm_area begins with.
;  gam_load (mission.asm) loads one of them in the place of gamc.asm by the
;  type of the mission: MT_MINE spmine.asm, MT_PHOTO spfoto.asm, MT_CHAR
;  spchar.asm, MT_HARB spharb.asm; each is a MODULE, code + texts of the
;  language.  They run in page 2 (code3): code2 only through xc_hl.
;  The jumps gm_* are at the same places in gamc.asm and here.
; =====================================================================
gm:     jp sec                  ; gm_sec: every game second (mex.asm mx_tick)
        xor a                   ; gm_pr: no hunting in pairs
        ret
        ds 1
        xor a                   ; gm_sc: no schooners
        ret
        ds 1
        jp obj                  ; gm_obj: NZ = the task is done (mex.asm)
        jp key                  ; gm_key: every loop (gun.asm)
        jp draw                 ; gm_draw: the picture (coast.asm)
        jp map                  ; gm_map: TAB chart (view2.asm)
        dw sx_task              ; gm_task: H page (helpo.asm)
        jp now                  ; gm_now: -> DE = what to do now
        db SP_GOAL              ; gm_goal

; the saved state of an operation (sp_st, vars.asm: ship slots 14 and 15, always
; empty in these missions)
S_HIT   equ 1                   ; ships hit / photographed / sunk
S_CD    equ 2                   ; seconds to the next mine
S_M     equ 3                   ; minute
S_K     equ 4
S_MI    equ 5                   ; 8 mines x 6: x, y, minutes to live / 0xFF gone;
                                ; the spare byte of the fifth is the type of slot 15
S_N     equ 53                  ; mines laid
S_IN    equ 54                  ; we are behind the net
S_MSK   equ 55                  ; ships photographed
S_PH    equ 56                  ; divers: 0 on board .. 4 back, 5 lost
S_T     equ 57                  ; minutes
S_LX    equ 58                  ; where they left
S_LY    equ 60
S_W     equ 62                  ; seconds of waiting for them
; DE = message, A = colour
say:    push af
        xor a
        ld (time_scale),a
        pop af
        jp post_msg
; ... and " n/goal" after it
sayn:   call say
        ld hl,(sp_st+S_HIT)
        ld h,0
        call dpnum
        ld a,'/'
        call pchar
        ld a,'0'+SP_GOAL
        jp pchar
; ENTER pressed in the patrol view?  NZ
enter:  ld a,(pic_on)
        or a
        jr z,.k
        xor a                   ; chart or page open: Z (until BUILD 359 it was NZ:
        ret                     ; opening the chart laid a mine, took a photograph)
.k:     KEYHIT K_ENTER
        ret
; carry: HL and DE closer than BC
near:   or a
        sbc hl,de
        jr nc,.p
        call neg_hl
.p:     or a
        sbc hl,bc
        ret
; IX = ship -> carry: her place within BC of x HL, y DE
snear:  push de
        ld e,(ix+3)
        ld d,(ix+4)
        call near
        pop hl
        ret nc
        ld e,(ix+6)
        ld d,(ix+7)
        jr near
; a new minute: NZ (once)
minute: ld a,(clk_min)
        ld hl,sp_st+S_M
        cp (hl)
        ld (hl),a
        ret
; IX = ship: a charge or a mine goes off under her.  Z: she sinks
blow:   push ix
        pop iy
        ld hl,tut_buf           ; a torpedo for torp_hit, set deep
        ld bc,12*256
.z:     ld (hl),c
        inc hl
        djnz .z
        push ix
        pop hl
        inc hl
        inc hl
        ld de,tut_buf+2
        ld bc,6
        ldir
        ld a,(ix+SH_HEAD)
        add a,64
        ld (tut_buf+8),a
        ld a,4
        ld (tut_buf+11),a
        ld ix,tut_buf
        ld hl,torp_hit
        push iy
        call xc_hl
        pop ix
        ld a,(ix+SH_STATE)
        cp ST_SINK
        ret nz
        ld hl,sp_st+S_HIT
        inc (hl)
        xor a
        ret
; a dot on the TAB chart: BC = x, DE = y, A = colour
dot:    ld hl,mt_pt             ; convrep.asm
        jp xc_hl
