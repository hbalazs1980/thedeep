; =====================================================================
;  music: 2 tone channels (melody, bass), played from the ISR on the tone
;  channels whenever no sound effect uses them.  (page 2 extension)
; =====================================================================
; channel struct
MC_PTR  equ 0
MC_START equ 2
MC_LEFT equ 4
MC_FRQ  equ 5
MC_VOL  equ 7
MC_BASE equ 8
MC_SIZE equ 9

music_title:    ld hl,tune_title
                jr music_play
music_game:     ld hl,tune_game        ; SETTINGS / F3: music during the mission
                call music_play        ; (also when off: mus_tune = game context)
                ld a,(mus_game)
                or a
                ret nz
                jr music_stop
music_victory:  ld hl,tune_victory
                jr music_play
music_funeral:  ld hl,tune_funeral
                jr music_play
music_brief:    ld hl,tune_brief
                jr music_play
music_finale:   ld hl,tune_finale
                jr music_play
music_sad:      ld hl,tune_sad
; HL = tune: db vol1, vol2 : dw melody, bass
music_play:
        ld a,l
        ld (mus_tune),a         ; F3 (kbd_edges) checks for tune_game
        di
        ld a,(hl)
        ld (mus_ch+MC_BASE),a
        inc hl
        ld a,(hl)
        ld (mus_ch+MC_SIZE+MC_BASE),a
        inc hl
        ld de,mus_ch
        call .ch
        ld de,mus_ch+MC_SIZE
        call .ch
        ld a,1
        ld (mus_act),a
        ei
        ret
.ch:    push de
        pop ix
        ld a,(hl)
        ld (ix+MC_PTR),a
        ld (ix+MC_START),a
        inc hl
        ld a,(hl)
        ld (ix+MC_PTR+1),a
        ld (ix+MC_START+1),a
        inc hl
        ld (ix+MC_LEFT),0
        ld (ix+MC_VOL),0
        ret

music_stop:
        xor a
        ld (mus_act),a
        ld (mus_ch+MC_VOL),a
        ld (mus_ch+MC_SIZE+MC_VOL),a
        ret

; per frame, from the ISR
music_frame:
        ld a,(mus_act)
        or a
        ret z
        ld ix,mus_ch
        call .one
        ld ix,mus_ch+MC_SIZE
.one:   ld a,(ix+MC_LEFT)
        or a
        jr z,.next
        dec (ix+MC_LEFT)
        ; decay to 3/4 of the base volume
        ld a,(ix+MC_VOL)
        or a
        ret z
        ld b,a
        ld a,(ix+MC_BASE)
        srl a
        srl a
        ld c,a
        ld a,(ix+MC_BASE)
        sub c
        cp b
        ret nc
        dec (ix+MC_VOL)
        ret
.next:  ld l,(ix+MC_PTR)
        ld h,(ix+MC_PTR+1)
        ld a,h
        or l
        ret z
        ld a,(hl)
        cp 0xFE
        jr nz,.nf
        xor a
        ld (ix+MC_VOL),a
        ld (ix+MC_PTR),a
        ld (ix+MC_PTR+1),a
        ret
.nf:    cp 0xFF
        jr nz,.nl
        ld a,(mus_lp)           ; convrep.asm gt_tick: change the tune
        inc a
        ld (mus_lp),a
        ld l,(ix+MC_START)
        ld h,(ix+MC_START+1)
        ld a,(hl)
.nl:    inc hl
        ld b,(hl)               ; length
        inc hl
        ld (ix+MC_PTR),l
        ld (ix+MC_PTR+1),h
        dec b
        ld (ix+MC_LEFT),b
        or a
        jr nz,.tone
        ld (ix+MC_VOL),a
        ret
.tone:  dec a
        add a,a
        ld l,a
        ld h,0
        ld de,mus_notes
        add hl,de
        ld a,(hl)
        ld (ix+MC_FRQ),a
        inc hl
        ld a,(hl)
        ld (ix+MC_FRQ+1),a
        ld a,(music_on)
        or a
        ld a,(ix+MC_BASE)
        jr nz,.v
        xor a
.v:     ld (ix+MC_VOL),a
        ret

; music_tick: kept for the callers in the main loops (nothing to do)
music_tick:
        ret

; gt_tick / gt_next: see convrep.asm tune_buf
mus_gi:     db NGT-1            ; tune now in tune_buf (the first mission: tune0)
mus_lp:     db 0                ; loops played (both channels count)
gt_tick:
        ld a,(dc_seg)
        or a
        ret z
        ld a,(mus_lp)
        cp 4
        ret c
        ld a,(mus_tune)
        cp low tune_game
        ret nz
        call gt_next
        jp music_game
gt_next:
        call music_stop
        ld a,(mus_gi)
        inc a
        cp NGT
        jr c,.k
        xor a
.k:     ld (mus_gi),a
        add a,D_TUNE0
        ld b,0
        ld hl,tune_buf
        call dat_load
        xor a
        ld (mus_lp),a
        ret

mus_act:    db 0
mus_tune:   db 0                ; low byte of the last tune started
        ASSERT low tune_game != low tune_title && low tune_game != low tune_brief && low tune_game != low tune_victory
        ASSERT low tune_game != low tune_funeral && low tune_game != low tune_finale && low tune_game != low tune_sad
mus_ch:     ds MC_SIZE*2

        INCLUDE "gen/music.inc"
