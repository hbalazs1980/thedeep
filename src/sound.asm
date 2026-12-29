; =====================================================================
;  Dave sound: 3 effect voices + engine rumble, stereo panning
;  voice 0 -> tone ch0, voice 1 -> tone ch1, voice 2 -> noise (clocked by ch2)
; =====================================================================
FX_PING     equ 0
FX_TORP     equ 1
FX_BOOM     equ 2
FX_KLAXON   equ 3
FX_BEEP     equ 4
FX_DCHG     equ 5
FX_CREAK    equ 6
FX_SPLASH   equ 7
FX_FAR      equ 8
FX_BELL     equ 9
FX_GUN      equ 10
FX_MG       equ 11
FX_PLANE    equ 12
FX_BOMB     equ 13
FX_WAVE     equ 14
FX_WIND     equ 15
FX_RASP     equ 16
FX_SQUEAL   equ 17
FX_SONAR    equ 18
FX_THUMP    equ 19              ; the body of a bang: with FX_GUN, FX_BOOM (fx_table)
FX_PLUNGE   equ 20              ; the body of a splash

PAN_C       equ 0
PAN_L       equ 1
PAN_R       equ 2

; voice struct
V_PTR   equ 0   ; 2
V_LEFT  equ 2   ; frames left in step
V_FRQ   equ 3   ; 2
V_VOL   equ 5
V_DEC   equ 6
V_SLD   equ 7   ; signed slide
V_PAN   equ 8
V_SIZE  equ 9

snd_init:
        xor a
        ld b,8
        ld c,0xA8
.v:     out (c),a
        inc c
        djnz .v
        ld a,0x03               ; noise clocked by ch2, 17-bit
        out (0xA6),a
        xor a
        out (0xA7),a
        ld hl,voices
        ld b,V_SIZE*3
.c:     ld (hl),a
        inc hl
        djnz .c
        ld (engine_vol),a
        ret

; A = effect, B = pan
snd_play:
        push hl
        push de
        push ix
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl               ; *4
        ld de,fx_table
        add hl,de
        ld a,(hl)               ; voice
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)               ; script
        ld ix,voices
        or a
        jr z,.v
        push de
        ld de,V_SIZE
.vl:    add ix,de
        dec a
        jr nz,.vl
        pop de
.v:     di
        ld (ix+V_PTR),e
        ld (ix+V_PTR+1),d
        ld (ix+V_LEFT),0
        ld (ix+V_PAN),b
        ld (ix+V_VOL),0
        ei
        inc hl
        ld a,(hl)               ; its companion on a tone voice, if that is free:
        pop ix                  ; a low body under the noise (Balázs 2026-12-26)
        pop de
        pop hl
        or a
        ret z

; ambient sound: like snd_play, but only if the effect's voice is free
snd_amb:
        push hl
        push de
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld de,fx_table
        add hl,de
        ld e,a
        ld a,(hl)               ; voice
        ld l,a
        add a,a
        add a,a
        add a,a
        add a,l                 ; *V_SIZE (9)
        ld l,a
        ld h,0
        ld a,e
        ld de,voices
        add hl,de
        ld e,a
        ld a,(hl)
        inc hl
        or (hl)
        ld a,e
        pop de
        pop hl
        ret nz                  ; busy: skip it
        jr snd_play

; called from ISR each frame
snd_frame:
        call music_frame
        ld ix,voices
        ld c,0                  ; voice index
.vl:    push bc
        call snd_voice
        pop bc
        ld de,V_SIZE
        add ix,de
        inc c
        ld a,c
        cp 3
        jr c,.vl
        ret

; IX = voice, C = index
snd_voice:
        ld a,(ix+V_PTR)
        or (ix+V_PTR+1)
        jr nz,.act
        ; idle
        ld a,c
        cp 2
        jr nz,.mute
        call prop_beat          ; noise idle: the engine and a near ship's screws
        jp .noise
.mute:  ld hl,mus_ch+MC_FRQ   ; tone channel free: music
        or a
        jr z,.m0
        ld hl,mus_ch+MC_SIZE+MC_FRQ
.m0:    ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)
        ex de,hl
        ld b,PAN_C
        jr .out
.act:   ld a,(ix+V_LEFT)
        or a
        jr nz,.run
        ; load next step
        ld l,(ix+V_PTR)
        ld h,(ix+V_PTR+1)
        ld a,(hl)
        or a
        jr nz,.step
        ld (ix+V_PTR),0
        ld (ix+V_PTR+1),0
        jr snd_voice
.step:  ld (ix+V_LEFT),a
        inc hl
        ld a,(hl)
        ld (ix+V_FRQ),a
        inc hl
        ld a,(hl)
        ld (ix+V_FRQ+1),a
        inc hl
        ld a,(hl)
        ld (ix+V_VOL),a
        inc hl
        ld a,(hl)
        ld (ix+V_DEC),a
        inc hl
        ld a,(hl)
        ld (ix+V_SLD),a
        inc hl
        ld (ix+V_PTR),l
        ld (ix+V_PTR+1),h
        jr .emit
.run:   ; envelope
        ld a,(ix+V_VOL)
        sub (ix+V_DEC)
        jr nc,.vok
        xor a
.vok:   ld (ix+V_VOL),a
        ld a,(ix+V_SLD)
        ld e,a
        rla
        sbc a,a
        ld d,a
        ld l,(ix+V_FRQ)
        ld h,(ix+V_FRQ+1)
        add hl,de
        ld (ix+V_FRQ),l
        ld (ix+V_FRQ+1),h
.emit:  dec (ix+V_LEFT)
        ld l,(ix+V_FRQ)
        ld h,(ix+V_FRQ+1)
        ld a,(ix+V_VOL)
        ld b,(ix+V_PAN)
.out:   ; HL = freq code, A = volume, B = pan, C = voice
        ld e,a                  ; left
        ld d,a                  ; right
        ld a,b
        cp PAN_L
        jr nz,.nl
        srl d
        srl d
        jr .pv
.nl:    cp PAN_R
        jr nz,.pv
        srl e
        srl e
.pv:    ld a,c
        cp 2
        jr z,.noise
        ; tone channel c: freq at A0+2c
        add a,a
        add a,0xA0
        ld b,c
        ld c,a
        out (c),l
        inc c
        ld a,h
        and 0x0F
        out (c),a
        ld a,b
        add a,0xA8
        ld c,a
        out (c),e
        add a,4
        ld c,a
        out (c),d
        ret
.noise: ; the engine runs under the effects: the louder of the two is heard, so a
        ; breaking sea or a distant bang never cuts holes into it. D,E = effect volume
        push hl
        ld hl,engine_pulse
        ld a,(hl)
        inc hl                  ; engine_ph
        ld b,a
        or a
        ld a,(engine_vol)
        jr z,.ev                ; electric: steady
        ; diesel: one thump per engine_pulse frames, dying away in 3 frames
        ld c,a
        inc (hl)
        ld a,(hl)
        cp b
        jr c,.et
        xor a
        ld (hl),a
.et:    add a,a
        add a,a
        sub 12
        jr c,.eu
        xor a
.eu:    neg
        srl c
        add a,c
        srl c
        add a,c                 ; 3/4 between thumps
.ev:    pop hl
        cp e
        jr c,.fx
        cp d
        jr c,.fx
        ld e,a
        ld d,a
        ld hl,(engine_frq)
.fx:    ld a,l
        out (0xA4),a
        ld a,h
        and 0x0F
        out (0xA5),a
        ld a,e
        out (0xAB),a
        ld a,d
        out (0xAF),a
        ld a,0                  ; ch2 itself silent (the intro: the hum of the motors)
hum_vol equ $-1
        out (0xAA),a
        out (0xAE),a
        ret

engine_pulse: db 0
engine_ph:  db 0

fx_table:
        db 0 : dw sc_ping : db 0
        db 2 : dw sc_torp : db 0
        db 2 : dw sc_boom : db FX_THUMP
        db 1 : dw sc_klaxon : db 0
        db 1 : dw sc_beep : db 0
        db 2 : dw sc_dchg : db 0
        db 1 : dw sc_creak : db 0
        db 2 : dw sc_splash : db FX_PLUNGE
        db 2 : dw sc_far : db 0
        db 1 : dw sc_bell : db 0
        db 2 : dw sc_gun : db FX_THUMP
        db 2 : dw sc_mg : db 0
        db 1 : dw sc_plane : db 0          ; a tone voice: not lost in the diesel noise
        db 2 : dw sc_boom : db 0
        db 2 : dw sc_wave : db 0
        db 1 : dw sc_wind : db 0
        db 2 : dw sc_rasp : db 0
        db 1 : dw sc_squeal : db 0
        db 0 : dw sc_sonar : db 0
        db 1 : dw sc_thump : db 0
        db 1 : dw sc_plunge : db 0

; effect table: voice, script, companion (0: none)
; step: frames, freq(2), vol, decay, slide
; distant sonar through the hull (SETTINGS: SONAR PING): the ping dies away
; after 14 frames, then its faint echo
sc_sonar:   db 22 : dw 124 : db 28,2,0
            db 20 : dw 124 : db 9,1,0
            db 0
son_on:     db 1
sc_ping:    db 3 : dw 104 : db 44,0,0
            db 30 : dw 104 : db 44,1,0
            db 20 : dw 104 : db 0,0,0
            db 20 : dw 104 : db 10,0,0
            db 0
sc_torp:    db 8 : dw 30 : db 50,0,0
            db 40 : dw 40 : db 40,1,0
            db 0
sc_boom:    db 6 : dw 120 : db 63,0,0
            db 60 : dw 250 : db 63,1,6
            db 0
sc_klaxon:  db 10 : dw 300 : db 40,0,0
            db 10 : dw 380 : db 40,0,0
            db 10 : dw 300 : db 40,0,0
            db 10 : dw 380 : db 40,0,0
            db 10 : dw 300 : db 40,0,0
            db 10 : dw 380 : db 40,4,0
            db 0
sc_beep:    db 6 : dw 90 : db 30,5,0
            db 0
; depth charge: pistol click, a hard crack, then the long roar of the water
sc_dchg:    db 2 : dw 20 : db 40,0,0
            db 6 : dw 20 : db 0,0,0
            db 3 : dw 300 : db 63,0,0
            db 8 : dw 700 : db 63,0,20
            db 60 : dw 1500 : db 63,1,12
            db 50 : dw 2200 : db 30,0,4
            db 0
; alarm bell: fast alternating strikes
sc_bell:
        REPT 9
            db 2 : dw 40 : db 50,4,0
            db 2 : dw 43 : db 50,4,0
        ENDR
            db 0
; the 12-pounder: a hard crack, the bang, then thunder rolling away
sc_gun:     db 2 : dw 40 : db 63,0,0
            db 4 : dw 420 : db 63,0,40
            db 14 : dw 800 : db 63,1,30
            db 45 : dw 1300 : db 48,1,10
            db 0
sc_thump:   db 13 : dw 900 : db 63,4,110
            db 0
sc_plunge:  db 14 : dw 560 : db 60,4,75
            db 0
sc_mg:
        REPT 8
            db 4 : dw 60 : db 45,15,0
        ENDR
            db 0
sc_plane:   db 100 : dw 900 : db 46,0,0     ; aero engines: a low drone (~140 Hz) on a tone voice
            db 0
sc_creak:   db 40 : dw 2500 : db 30,0,-20
            db 30 : dw 1800 : db 30,1,20
            db 0
; a shell falls into the sea: a dull plunge (sc_plunge on a tone voice), the
; water is torn open, slaps back and washes out.  No hiss: the noise clock stays
; below 2.5 kHz (Balázs 2026-12-27: "hülye susogó hangja van")
sc_splash:  db 4 : dw 260 : db 60,0,-30
            db 12 : dw 60 : db 58,1,5
            db 5 : dw 170 : db 56,2,-10
            db 34 : dw 110 : db 42,1,5
            db 0
sc_far:     db 4 : dw 400 : db 30,0,0
            db 60 : dw 700 : db 30,0,6
            db 0
; storm: a breaking sea swells up and washes over the boat
sc_wave:    db 8 : dw 64 : db 8,0,0          ; hiss: below ~1 kHz the noise breaks up into clicks
            db 8 : dw 52 : db 14,0,0
            db 10 : dw 42 : db 20,0,0
            db 26 : dw 34 : db 25,0,1
            db 25 : dw 60 : db 25,1,1
            db 0
; gale: the wind howls in the bridge rails and the periscope standards
sc_wind:    db 25 : dw 150 : db 8,0,-1
            db 30 : dw 125 : db 12,0,1
            db 20 : dw 155 : db 10,0,-1
            db 30 : dw 135 : db 6,0,1
            db 0
; a mine mooring cable grinds along the hull
sc_rasp:
        REPT 18
            db 2 : dw 18 : db 38,4,0
            db 1 : dw 18 : db 6,0,0
        ENDR
            db 0
sc_squeal:  db 20 : dw 90 : db 16,0,1
            db 18 : dw 110 : db 20,0,-2
            db 16 : dw 80 : db 12,0,1
            db 0
