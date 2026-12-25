;  random mission generator: DAT overlay over tx_block (rndc), called
;  through the stub random_mission in src/logst.asm
; random mission: type 0..4 weighted to tonnage, difficulty 0..3
; BUILD 295: first the page of the mission code (Balázs 2026-12-24): 4
; characters = 20 bits, the 16-bit seed and a check digit above it (the
; seed's hex digits XORed, XOR 5).  The seed gives the mission, the start
; weather and the convoy (trail.asm rn_set).  NZ = ESC: back.
rm_entry:
        ld a,(sp_rq)            ; SPECIAL OPERATIONS (menu.asm)
        or a
        jp nz,so_page
.code:  call rnd                ; a fresh code
        ld h,a
        ld a,r
        ld l,a
        call rnd
        xor l
        ld l,a
        or h
        jr z,.code
        call rc_enc
        call rc_page
        ret nz
        ld (rn_seed),hl
        ld (rnd_state),hl
        ld hl,rn_rec
        ld de,mis_rec
        ld bc,16
        ldir
        call rnd
        and 3
        ld (mis_rec+MR_SKILL),a
        ld c,a                  ; difficulty
        call rnd
        and 7
        cp 5
        jr c,.t
        xor a
.t:     ld (mis_rec+MR_TYPE),a
        ld b,a
        ; merchants 2 + d .. 5, escorts 1 + d
        ld a,c
        add a,2
        ld (mis_rec+MR_NM),a
        ld a,c
        inc a
        ld (mis_rec+MR_NE),a
        ld a,b
        or a
        jr nz,.n0
        ld a,c                  ; tonnage goal 6 + 4d (thousand)
        add a,a
        add a,a
        add a,6
        jr .g
.n0:    cp MT_RECON
        jr nc,.g0
        ld a,c                  ; 1 + d/2 ships
        srl a
        inc a
        jr .g
.g0:    xor a
.g:     ld (mis_rec+MR_GOAL),a
        ld a,1
        ld (mis_rec+MR_FLAGS),a
        ld a,b
        cp MT_RUN
        jr nz,.nrun
        xor a
        ld (mis_rec+MR_NM),a
        ld (mis_rec+MR_FLAGS),a
        ld a,c
        add a,2
        ld (mis_rec+MR_NE),a
        ld a,234
        ld (mis_rec+MR_SX),a
        ld a,24
        ld (mis_rec+MR_SY),a
        ld a,160
        ld (mis_rec+MR_HEAD),a
        ld a,3
        ld (mis_rec+MR_CDIR),a
        ld a,14
        ld (mis_rec+MR_CSPD),a
.nrun:  call rnd
        and 15
        add a,2
        ld (mis_rec+MR_HOUR),a  ; 2..17 h
        ld a,21                 ; 64 km area: 14 h -> 21 h
        ld (mis_rec+MR_LIMIT),a
        ld a,30
        ld (mis_rec+MR_CWAIT),a
        xor a
        ret

; HL = seed -> A = its check digit (0..15).  Keeps HL
rc_chk: ld a,h
        xor l
        ld c,a
        rrca
        rrca
        rrca
        rrca
        xor c
        and 15
        xor 5
        ret
; HL = seed -> rn_code
rc_enc: call rc_chk
        ld c,a                  ; C.H.L = 20 bits
        ld ix,rn_code+3
        ld b,4
        ld (ix+1),0
.l:     ld a,l
        and 31
        ld e,a
        ld d,0
        push hl
        ld hl,rc_abc
        add hl,de
        ld a,(hl)
        pop hl
        ld (ix+0),a
        dec ix
        ld a,5
.s:     srl c
        rr h
        rr l
        dec a
        jr nz,.s
        djnz .l
        ret
; rn_code -> HL = seed; NZ = no such code
rc_dec: ld hl,0
        ld c,l
        ld de,rn_code
        ld b,4
.l:     push bc
        ld a,5
.s:     add hl,hl
        rl c
        dec a
        jr nz,.s
        ld a,c
        pop bc
        ld c,a
        ld a,(de)
        push hl
        push bc
        ld hl,rc_abc
        ld bc,32
        cpir
        ld a,31
        sub c
        pop bc
        pop hl
        add a,l                 ; the low 5 bits are 0
        ld l,a
        inc de
        djnz .l
        call .c2
        ret nz
        ld a,h                  ; seed 0 is never given out
        or l
        sub 1
        sbc a,a
        ret                     ; Z = good
.c2:    push bc
        call rc_chk
        pop bc
        cp c
        ret

; the page -> HL = seed, Z; ESC: NZ
rc_page:
        xor a
        ld (rc_pos),a
        call scr_open
        MAPSEG SEG_PN
        ld de,s_mrand
        ld b,1
        ld a,2
        call scr_ctext
        ld ix,rc_txt
        ld b,5
.t:     push bc
        ld b,(ix+0)
        ld e,(ix+1)
        ld d,(ix+2)
        call ov_lang
        ld a,(ix+3)
        call scr_ctext
        ld de,4
        add ix,de
        pop bc
        djnz .t
.draw:  ld bc,56*256+20         ; the code in double size
        ld de,120
        ld hl,204
        xor a
        call fill_box
        xor a
        ld (txt_bg),a
        ld b,0
.ch:    push bc
        ld hl,rc_one
        ld e,b
        ld d,0
        push hl
        ld hl,rn_code
        add hl,de
        ld a,(hl)
        pop hl
        ld (hl),a
        ld a,(rc_pos)
        cp b
        ld a,2
        jr nz,.c1
        ld a,3                  ; the one to type next is red
.c1:    ld (txt_fg),a
        ld a,b
        add a,a
        add a,b
        add a,a
        add a,30                ; byte column: 6 a character
        ld c,a
        ld b,56
        ld de,rc_one
        call pbig
        pop bc
        inc b
        ld a,b
        cp 4
        jr c,.ch
.lp:    call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_ESC
        ret nz
        KEYHIT K_SPACE
        jr nz,.go
        KEYHIT K_ENTER
        jr nz,.go
        KEYHIT K_LEFT
        jr nz,.back
        KEYHIT K_ERASE
        jr nz,.back
        KEYHIT K_RIGHT
        jr nz,.fwd
        ld hl,rc_keys
        ld b,32
.k:     ld a,(hl)
        call .hit
        jr nz,.type
        inc hl
        djnz .k
        jp .lp
.type:  ld a,32
        sub b
        ld e,a
        ld d,0
        ld hl,rc_abc
        add hl,de
        ld c,(hl)
        ld a,(rc_pos)
        ld e,a
        ld hl,rn_code
        add hl,de
        ld (hl),c
        ld b,14                 ; the error message goes
        ld de,rc_bl
        call scr_ctext
.fwd:   ld a,(rc_pos)
        inc a
        and 3
        jr .set
.back:  ld a,(rc_pos)
        dec a
        and 3
.set:   ld (rc_pos),a
        call xc_beep
        jp .draw
.go:    call rc_dec
        ret z
        ld de,rn_bad_hu
        call ov_lang
        ld b,14
        ld a,3
        call scr_ctext
        jp .lp
.hit:   push hl                 ; NZ: key A newly pressed
        push bc
        ld c,a
        rrca
        rrca
        rrca
        and 15
        ld e,a
        ld d,0
        ld hl,kpress
        add hl,de
        ld a,c
        and 7
        ld b,a
        inc b
        ld a,0x80
.sh:    rlca
        djnz .sh
        and (hl)
        pop bc
        pop hl
        ret
rc_pos: db 0
rc_one: db 0,0
rc_bl:  db "                ",0
rc_abc: db "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
rc_keys: db 0x0E,0x02,0x03,0x0B,0x15,0x0C,0x0A,0x08,0x30,0x32,0x34,0x40 ; A-H J-M
         db 0x00,0x4C,0x11,0x13,0x0D,0x14,0x10,0x04,0x16,0x05,0x12,0x06 ; N P-Z
         db K_2,K_3,K_4,K_5,K_6,K_7,0x28,0x2A
rc_txt: db 4 : dw rn_t_hu : db 1
        db 17 : dw rn_1_hu : db 1
        db 18 : dw rn_2_hu : db 1
        db 20 : dw rn_3_hu : db 1
        db 23 : dw rn_4_hu : db 2


rn_rec:   db MT_TONS,0,0, 0,0,0, 5,0, 35,219,32, 1,0xFF,0, 8,0   ; free patrol / random base record

; ---------------------------------------------------------------------
; the six special operations (BUILD 303): titles, a medal to win, what is done
; already -> Z: mis_rec set; NZ: back
SO_ROW  equ 5                   ; first title, two rows each
so_page:
        ld hl,car_cap           ; the patrol log: bit 12 of the tons of
        ld de,log_name          ; entries 29..34 = operation 0..5 done
        ld bc,LOG_LEN
        call file_read
        ret nz
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,y_spec
        ld b,1
        ld a,2
        call scr_ctext
        ld de,so_1_hu
        ld b,2
        ld a,1
        call .ct
        ld de,so_2_hu
        ld b,3
        ld a,1
        call .ct
        ld hl,so_sel            ; on the last one chosen, or the next still open
        dec (hl)
        ld d,1
        call so_step
        ld de,so_k_hu
        jr nz,.hint
        ld de,so_ka_hu          ; all six done: nothing to start
.hint:  ld b,23
        ld a,2
        call .ct
.draw:  ld bc,SO_ROW*256        ; B = row, C = operation
        ld de,sp_tit
        ld a,(lang)
        or a
        jr z,.it
        ld de,sp_tit_en
.it:    push bc
        push de
        ld a,c                  ; done: its title is yellow too and the cursor
        call so_done            ; passes it (Balázs 2026-12-25)
        pop de
        push de
        ld a,2
        jr nz,.n
        ld a,(so_sel)
        cp c
        ld a,1
        jr nz,.n
        ld a,3
.n:     push bc
        ld c,4
        call scr_text
        pop bc
        push bc
        ld a,(so_sel)           ; the cursor
        cp c
        ld de,so_cur
        jr z,.c
        ld de,so_nc
.c:     ld c,2
        ld a,3
        call scr_text
        pop bc
        push bc
        ld a,c                  ; its kind, or "done"
        call so_done
        ld de,so_dn_hu
        ld a,2
        jr nz,.d
        ld hl,so_kind
        ld b,0
        add hl,bc
        ld a,(hl)
        ld de,so_k0_hu
        or a
        jr z,.k
        ld de,so_k1_hu
        dec a
        jr z,.k
        ld de,so_k2_hu
.k:     ld a,1
.d:     pop bc
        inc b
        ld c,6
        call ov_lang
        call scr_text
        pop de
        pop bc
.sk:    ld a,(de)               ; the next title
        inc de
        or a
        jr nz,.sk
        inc b
        inc b
        inc b
        inc c
        ld a,c
        cp SP_N
        jr c,.it
.lp:    call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_ESC
        ret nz
        KEYHIT K_SPACE
        jr nz,.go
        KEYHIT K_ENTER
        jr nz,.go
        ld d,-1
        KEYHIT K_UP
        jr nz,.mv
        ld d,1
        KEYHIT K_DOWN
        jr z,.lp
.mv:    call so_step
        jr z,.lp
        call xc_beep
        jp .draw
.go:    ld a,(so_sel)
        cp SP_N
        jr nc,.lp
        add a,a
        add a,a
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld hl,sp_recs
        add hl,de
        ld de,mis_rec
        ld bc,16
        ldir
        ld h,b
        ld l,c
        ld (rn_seed),hl         ; no code, the weather and the convoy by chance
        xor a
        ld (rn_code),a
        ret
.ct:    call ov_lang
        jp scr_ctext
; so_sel to the next operation not done yet, D = 1 / -1; Z: there is none (0x80)
so_step:
        ld hl,so_sel
        ld c,(hl)
        ld b,SP_N
.l:     ld a,c
        add a,d
        cp SP_N
        jr c,.i
        inc d                   ; past the end: round
        ld a,SP_N-1             ; up
        jr z,.u
        xor a                   ; down
.u:     dec d
.i:     ld c,a
        push de
        push hl
        call so_done
        pop hl
        pop de
        jr z,.f
        djnz .l
        ld (hl),0x80
        xor a
        ret
.f:     ld (hl),c
        or 1
        ret
; A = operation -> NZ: done.  Keeps BC
so_done:
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld hl,car_log+29*4+1
        add hl,de
        bit 4,(hl)
        ret
so_sel: db 0
so_cur: db ">",0
so_nc:  db " ",0
so_kind: db 0,1,0,2,1,2
sp_tit:
        INCLUDE "gen/sptit.inc"
        INCLUDE "gen/sprec.inc"
