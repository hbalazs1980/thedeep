; =====================================================================
;  radio messages from the allies on the message line (code3, called from
;  allies.asm radio_tick through yc_hl; IX = (radio_ix))
; =====================================================================
radio_show:
        ld ix,(radio_ix)
        ld de,s_radio
        ld a,(radio_q)
        cp RM_SORTIE
        ld a,1
        jr z,.malta
        ld a,(radio_q)
        cp RM_LOST
        ld a,2
        jr z,.lost
        ld a,1
        call game_msg
        call al_name
        ld a,(radio_q)
        dec a
        jr z,.cont
        dec a
        ld de,r_att
        jr z,.p
        dec a
        ld de,r_hit
        jr z,.p
        dec a
        ld de,r_miss
        jr z,.p
        dec a
        dec a
        dec a
        ld de,r_eng
        jr z,.p
        dec a
        ld de,r_dmg
        jr z,.p
        ; status: bearing / distance from us and what it is doing
        call .brgdist
        ld a,(ix+SH_STATE)
        ld e,a
        ld d,0
        ld hl,r_st
        add hl,de
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
.p:     jp pstr
.cont:  ld de,r_cont
        call pstr
        ld hl,(rep_x)
        ld de,(rep_y)
        jr .bd
.malta: call game_msg
        ld de,r_sortie
        jp pstr
.lost:  call game_msg
        call al_name
        ld de,r_lost
        jp pstr
.brgdist:
        ld l,(ix+3)
        ld h,(ix+4)
        ld e,(ix+6)
        ld d,(ix+7)
.bd:    ; HL, DE = position -> " bbb° dd KM " relative to us
        push hl
        push de
        ld a,' '
        call pchar
        pop de
        pop hl
        push de
        ld de,(sub_x)
        call dsub
        ex (sp),hl
        ld de,(sub_y)
        call dsub
        pop de
        push de
        push hl
        call approx_dist
        ld (rs_d),hl
        pop hl
        pop de
        call atan2
        ld a,h
        call deg_from_byte
        ld b,3
        call pnum0
        ld a,CH_DEG
        call pchar
        ld a,' '
        call pchar
        ld hl,(rs_d)
        ld de,1000
        call div16
        ld b,2
        call pnum
        ld de,s_km
        jp pstr

; print the name of the unit at IX
al_name:
        ld a,(ix+SH_TONS)
        ld e,a
        ld a,(mis_no)
        cp 14                   ; names change in 1942 (mission 15 on)
        ld d,0
        jr c,.e
        ld d,5
        cp 24
        jr c,.e
        ld d,10
.e:     ld a,e
        add a,d
        add a,a
        ld l,a
        ld h,0
        ld de,al_names
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr

; names by period (1940-41, 1942, 1943-44): 3 submarines, cruiser, destroyer
al_names:
        dw n_uph, n_urg, n_unb, n_aur, n_liv
        dw n_ubr, n_uni, n_unr, n_pen, n_liv
        dw n_unr, n_uns, n_ult, n_cle, n_jer
r_st:   dw r_s0, r_s1, r_s0, r_s3, r_s4
rs_d:       dw 0
