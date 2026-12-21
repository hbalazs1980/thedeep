;  random mission generator: DAT overlay over tx_block (rndc), called
;  through the stub random_mission in src/logst.asm
; random mission: type 0..4 weighted to tonnage, difficulty 0..3
rm_entry:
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
        ret


rn_rec:   db MT_TONS,0,0, 0,0,0, 5,0, 35,219,32, 1,0xFF,0, 8,0   ; free patrol / random base record
