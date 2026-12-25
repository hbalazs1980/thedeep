; ---- the enemy harbour of operations 3, 4 and 6: four ships at anchor, a
; net with a gate, two torpedo boats outside it
HB_X    equ 10400               ; middle of the patrol line of the guards
HB_Y    equ 9700
NET_Y   equ 9000                ; the net: this line from NET_W to NET_X,
NET_W   equ 6100                ; then north along NET_X
NET_X   equ 13300
GATE_W  equ 9600
GATE_E  equ 10200
; every game second
harb:   ld hl,0xFFFF            ; no other convoy
        ld (conv_wait),hl
        ld b,4
        ld a,(conv_num)
        or a
        call z,.new
        ld ix,ships             ; the ships stay where they are
        ld hl,anch
.a:     ld a,(ix+SH_STATE)
        cp ST_SINK
        call nz,.put
        ld de,SH_SIZE
        add ix,de
        inc hl
        inc hl
        inc hl
        inc hl
        djnz .a
        ; the guards: to and fro, always on opposite sides
        ld ix,ships+4*SH_SIZE
        ld a,(mis_elapsed)
        and 16
        ld hl,2200
        call nz,neg_hl
        call .off
        call neg_hl
        call .off
        ; the net
        call inside
        ld hl,sp_st+S_IN
        cp (hl)
        jr z,.ok
  IF SP_GATE                    ; (the other operations: the gate is shut)
        ld b,a
        ld de,(sub_y)           ; through the gate?
        ld a,d
        cp (NET_Y-400)/256
        jr c,.net
        push hl
        ld hl,(sub_x)
        ld de,GATE_W
        or a
        sbc hl,de
        jr c,.g
        ld de,GATE_E-GATE_W
        sbc hl,de
        ccf
.g:     pop hl
        jr c,.net
        ld (hl),b
  ELSE
        jr .net
  ENDIF
.ok:    ld hl,(sub_x)           ; the last good place
        ld (ox),hl
        ld hl,(sub_y)
        ld (oy),hl
  IF SP_GATE
        ld ix,torps             ; torpedoes stop in it too
        ld b,MAX_TORP
.t:     push bc
        ld a,(ix+0)
        or a
        call nz,.tp
        ld de,TP_SIZE
        add ix,de
        pop bc
        djnz .t
  ENDIF
        ret
.net:   ld hl,(ox)
        ld (sub_x),hl
        ld hl,(oy)
        ld (sub_y),hl
        ld hl,0
        ld (sub_spd),hl
        ld a,1
        ld (telegraph),a
        ld ix,ships+4*SH_SIZE   ; the bells of the net call the guards
        call .al
        ld ix,ships+5*SH_SIZE
        call .al
        ld de,sx_net
        ld a,2
        jp say
.al:    ld a,(ix+SH_TYPE)
        or a
        ret z
        ld a,(ix+SH_STATE)
        or a
        ld hl,contact           ; ships.asm
        jp z,xc_hl
        ret
.off:   ld (ix+SH_OFFX),l
        ld (ix+SH_OFFX+1),h
        xor a
        ld (ix+SH_OFFY),a
        ld (ix+SH_OFFY+1),a
        ld a,(conv_alert)       ; they notice nothing over a kilometre away,
        or (ix+SH_STATE)        ; until something happens
        jr nz,.h
        ld a,(ix+SH_DIST+1)
        cp 4
        jr c,.h
        ld (ix+SH_LOST),101     ; (ships.asm destroyer_tick: deaf)
.h:
        ld de,SH_SIZE
        add ix,de
        ret
  IF SP_GATE
; torpedo IX in the line of the net (23 m a second: one look in 25 m)
.tp:    ld l,(ix+6)
        ld h,(ix+7)
        ld de,NET_Y
        ld bc,13
        call near
        jr nc,.e
        ld h,(ix+4)
        ld l,(ix+3)
        ld de,GATE_W
        or a
        sbc hl,de
        ld de,GATE_E-GATE_W
        sbc hl,de
        ret c
        ld a,(ix+4)
        cp NET_X/256+1
        ret nc
.st:    ld (ix+9),0             ; runs out: "missed"
        ld (ix+10),0
        ret
.e:     ld a,(ix+7)
        cp NET_Y/256
        ret nc
        ld l,(ix+3)
        ld h,(ix+4)
        ld de,NET_X
        ld bc,13
        call near
        jr c,.st
        ret
  ENDIF
; ---- the first second of the mission; B = 6: the guards get their place too
.new:   call convoy_spawn
        ld hl,HB_X
        ld (conv_obj+3),hl
        ld hl,HB_Y
        ld (conv_obj+6),hl
        ld hl,0
        ld (conv_spd),hl
        dec hl
        ld (conv_zig),hl
        ld a,64                 ; their sides to the sea
        ld (conv_head),a
        ld (cs_base),a
        ld b,6
        ret
; IX = ship: to the place at HL (kept), stopped, broadside to the sea
.put:   push hl
        ld a,(hl)
        ld (ix+3),a
        inc hl
        ld a,(hl)
        ld (ix+4),a
        inc hl
        ld a,(hl)
        ld (ix+6),a
        inc hl
        ld a,(hl)
        ld (ix+7),a
        pop hl
        ld (ix+SH_HEAD),64
        xor a
        ld (ix+SH_SPD),a
        ld (ix+SH_SPD+1),a
        ret
anch:   dw 9200,7700, 10300,7300, 11400,7000, 12400,6800, 8200,9700, 12600,9750

; A = 1: our boat is behind the net
inside: ld hl,(sub_x)
        ld de,NET_X
        or a
        sbc hl,de
        jr nc,.o
        ld hl,(sub_y)
        ld de,NET_Y
        or a
        sbc hl,de
.o:     sbc a,a
        and 1
        ret
ox:     dw 0
oy:     dw 0

; the town's skyline and the buoys of the net, two tall ones at the gate
hdraw:  ld hl,10300
        ld de,6300
        call cd_hb              ; coast.asm
        ld hl,buoys
.l:     ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,d
        or e
        ret z
        push hl
        ld h,d
        ld l,e
        ld de,(sub_x)
        call dsub
        ex de,hl
        push de
        ld hl,NET_Y
        ld de,(sub_y)
        call dsub
        pop de
        ld bc,3000
        call cd_at
        jr c,.n
        pop hl
        push hl
        dec hl
        ld a,(hl)
        sub high GATE_W         ; the gate: 10 m, the others 3 m
        cp 3
        ld hl,400
        jr c,.h
        ld hl,120
.h:     call div16
        call cd_zm
        ld a,l
        cp 30
        jr c,.k
        ld a,30
.k:     inc a
        ld c,a
        ld a,HORIZON+2
        sub c
        ld b,a
        ld hl,(cd_xc)
        push hl
        ld a,(zoom)
        inc a
        ld e,a
        ld d,0
        add hl,de
        pop de
        ld a,1
        call fill_box
.n:     pop hl
        jr .l
buoys:  dw GATE_W, GATE_E, 7200, 8400, 11400, 12600, 0

; TAB chart: the net
hmap:   ld hl,NET_W+300
.x:     push hl
        ld de,NET_Y
        call .d
        pop hl
        ld de,600
        add hl,de
        ld a,h
        cp NET_X/256+1
        jr c,.x
        ld hl,NET_W+300
.y:     push hl
        ex de,hl
        ld hl,NET_X
        call .d
        pop hl
        ld de,600
        add hl,de
        ld a,h
        cp NET_Y/256
        jr c,.y
        ret
.d:     ld a,h                  ; not in the gate
        cp GATE_W/256+1
        jr z,.g
.p:     ld b,h
        ld c,l
        ld a,3
        jp dot
.g:     ld a,d
        cp NET_Y/256
        jr c,.p
        ret
