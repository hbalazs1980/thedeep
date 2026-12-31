; =====================================================================
;  patrol log (THEDEEP.LOG) and hall of fame (THEDEEP.HOF)  (code3)
;  car_cap (name), car_id, car_log and hof live in page 0/1 (vars.asm):
;  EXOS maps its own segment into page 2 while it reads or writes.
; =====================================================================
LOG_LEN     equ car_log+NMIS*4-car_cap
HE_SIZE     equ 16                  ; name 10, id 2, tons 2 (x100 GRT), rank 1, missions 1
HOF_LEN     equ 5*HE_SIZE

log_clear:
        ld hl,car_cap
        ld b,10
.s:     ld (hl),' '
        inc hl
        djnz .s
        ld (hl),0
        ld d,h
        ld e,l
        inc de
        ld bc,LOG_LEN-11
        ldir
        ret

lo_load:
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        call file_read
        ret z
        jp log_clear

log_save:
        ld hl,car_cap
        ld de,log_name
        ld bc,LOG_LEN
        jp file_write

; HL -> log entry of the current mission
log_ent:
        ld a,(mis_no)
        cp NMIS
        jr c,.ok
        ld a,NMIS-1
.ok:    add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,car_log
        add hl,de
        ret

; end of a career mission (before career_award): count the try, keep the result
lo_mission:
        ld a,(seg_x)            ; the chart may have been open at the end:
        out (0xB3),a            ; map_on (code2) seen through page 3
        xor a
        ld (map_on+0x4000),a
        ld a,(cur_p3)
        out (0xB3),a
        ld a,(game_mode)
        cp GM_CAREER
        ret nz
        call log_ent
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        cp 99
        jr nc,.t
        inc (hl)
.t:     ld a,(mis_result)
        dec a
        jr nz,.sv
        call bl.test            ; bonus task done (src/bonus.asm): bn_st bit 7
        jr z,.nb                ; and bit 7 of the tries byte (tries <= 99)
        ld hl,bn_st
        set 7,(hl)
        call log_ent
        inc hl
        inc hl
        inc hl
        set 7,(hl)
.nb:    ld a,(kills+T_DESTROYER) ; warships sunk: bits 13-15 of the tons (at
        ld hl,kills+T_TORPBOAT  ; most 3100), for MY JOLLY ROGER (flag.asm)
        add a,(hl)
        ld hl,kills+T_ESUB
        add a,(hl)
        call .p7
        ld hl,score_t+1
        or (hl)
        ld b,a
        call log_ent
        ld a,(score_t)
        ld (hl),a
        inc hl
        ld a,(hl)               ; (bit 12: career torpedo totals, subd.asm)
        and 0x10
        or b
        ld (hl),a
        inc hl
        ld a,(air_k)            ; planes shot down: bits 5-7 of the ships
        call .p7                ; byte (ships < 32 a patrol); old logs: 0
        ld b,a
        ld a,(score_n)
        and 31
        or b
        ld (hl),a
.sv:    jp log_save
.p7:    cp 8                    ; A, 7 at most, to bits 5-7
        jr c,.a7
        ld a,7
.a7:    rrca
        rrca
        rrca
        ret

; new career: ask the name, new id, empty log
lo_new:
        call log_clear
        call name_entry
        ld a,(ne_cancel)        ; cancelled: the saved log comes back,
        or a                    ; the menu picture too
        jr z,.ok
        call scr_close
        jp lo_load
.ok:
        call rnd
        ld (car_id),a
        call rnd
        or 1
        ld (car_id+1),a
        xor a                   ; a new career is saved at once (THEDEEP.CAR:
        ld (mis_no),a           ; Balázs found none before mission 1 ended)
        ld (car_rank),a
        ld (car_medals),a
        ld h,a
        ld l,a
        ld (car_tons),hl
        ld (car_ships),hl
        call career_save
        jp log_save

; ---------------------------------------------------------------------
hof_load:
        ld hl,hof
        ld de,hof_name
        ld bc,HOF_LEN
        call file_read
        ret z
        ld hl,hof
        ld (hl),0
        ld de,hof+1
        ld bc,HOF_LEN-1
        ldir
        ret

hof_save:
        ld hl,hof
        ld de,hof_name
        ld bc,HOF_LEN
        jp file_write

; after a successful career mission (after career_award)
lo_hofupdate:
        call hof_load
        ld ix,hof
        ld b,5
.f:     ld a,(ix+15)
        or a
        jr z,.fn
        ld l,(ix+10)
        ld h,(ix+11)
        ld de,(car_id)
        or a
        sbc hl,de
        jr z,.put
.fn:    ld de,HE_SIZE
        add ix,de
        djnz .f
        ; not listed yet: take the last place if we beat it
        ld ix,hof+4*HE_SIZE
        call hof_key
        ex de,hl
        ld hl,(car_tons)
        inc hl
        or a
        sbc hl,de
        ret c
        ret z
.put:   push ix
        pop de
        ld hl,car_cap
        ld bc,12
        ldir
        ld hl,(car_tons)
        ld (ix+12),l
        ld (ix+13),h
        ld a,(car_rank)
        ld (ix+14),a
        ld a,(mis_no)
        ld (ix+15),a
        ; sort: bubble, highest key first
        ld c,4
.so:    ld ix,hof
        ld b,4
.si:    push bc
        call hof_key
        push hl
        ld de,HE_SIZE
        add ix,de
        call hof_key
        pop de                  ; DE = key(i), HL = key(i+1)
        or a
        sbc hl,de
        jr c,.ns
        jr z,.ns
        ; swap entries i and i+1
        push ix
        pop hl
        ld de,-HE_SIZE
        add hl,de
        push ix
        pop de
        ld b,HE_SIZE
.sw:    ld a,(de)
        ld c,(hl)
        ld (hl),a
        ld a,c
        ld (de),a
        inc hl
        inc de
        djnz .sw
.ns:    pop bc
        djnz .si
        dec c
        jr nz,.so
        jp hof_save

; IX -> entry: HL = sort key (0 = empty, else tons + 1)
hof_key:
        ld hl,0
        ld a,(ix+15)
        or a
        ret z
        ld l,(ix+12)
        ld h,(ix+13)
        inc hl
        ret

; ---------------------------------------------------------------------
; name entry: arrow keys / joystick choose letters, or type them
name_entry:
        xor a
        ld (ne_cancel),a
        call scr_open
        MAPSEG SEG_PN
        ld de,n_title
        ld b,2
        ld a,2
        call scr_ctext
        ld de,n_ask
        ld b,8
        call lo_c1
        ld de,n_h1
        ld b,16
        call lo_c1
        ld de,n_h2
        ld b,17
        call lo_c1
        ld de,n_h3
        ld b,18
        call lo_c1
        ld de,o_ndel_hu
        call ov_lang
    ld b,19
        call lo_c1
        xor a
        ld (ne_pos),a
        ld (txt_bg),a
        ld a,'A'
        ld (car_cap),a
.draw:  ld b,11
        ld c,15
        call at_panel
        ld hl,car_cap
        ld c,0
.dl:    ld a,(ne_pos)
        cp c
        ld a,1
        jr nz,.c1
        ld a,3
.c1:    ld (txt_fg),a
        ld a,(hl)
        cp ' '
        jr nz,.pc
        ld a,(ne_pos)
        cp c
        ld a,' '
        jr nz,.pc
        ld a,CH_US
.pc:    push hl
        push bc
        call pchar
        pop bc
        pop hl
        inc hl
        inc c
        ld a,c
        cp 10
        jr c,.dl
.lp:    call wait_frame
        call kbd_edges
        call music_tick
        KEYHIT K_UP
        ld c,1
        jr nz,.cyc
        KEYHIT K_DOWN
        ld c,NE_N-1
        jr nz,.cyc
        KEYHIT K_LEFT
        jr nz,.left
        KEYHIT K_RIGHT
        jp nz,.right
        KEYHIT K_SPACE
        jp nz,.right
        KEYHIT K_ENTER
        jp nz,.done
        KEYHIT K_ESC            ; cancel (Balazs: "nem tudok visszamenni")
        jp nz,.esc
        ld a,0x2E               ; ERASE or DEL: rub out the letter before
        call khit               ; the cursor (Balazs: "nem tudok visszatörölni")
        jp nz,.del
        ld a,0x41
        call khit
        jp nz,.del
        ; typed letters
        ld hl,ne_keys
        ld b,26
.tk:    ld a,(hl)
        call khit
        jr nz,.typed
        inc hl
        djnz .tk
        jr .lp
.typed: ld a,26+'A'
        sub b
        push af
        call ne_ptr
        pop af
        ld (hl),a
        jr .right
.cyc:   call ne_ptr
        ld a,(hl)
        push hl
        ld hl,ne_abc
        ld b,NE_N
        ld e,0
.fi:    cp (hl)
        jr z,.fd
        inc hl
        inc e
        djnz .fi
        ld e,0
.fd:    ld a,e
        add a,c
        cp NE_N
        jr c,.m
        sub NE_N
.m:     ld e,a
        ld d,0
        ld hl,ne_abc
        add hl,de
        ld a,(hl)
        pop hl
        ld (hl),a
        call xc_beep
        jp .draw
.left:  ld a,(ne_pos)
        or a
        jp z,.lp
        dec a
        ld (ne_pos),a
        jp .draw
.del:   ld a,(ne_pos)
        or a
        jr z,.d0
        dec a
        ld (ne_pos),a
.d0:    call ne_ptr
        ld (hl),' '
        call xc_beep
        jp .draw
.right: call xc_beep
        ld a,(ne_pos)
        inc a
        cp 10
        jr nc,.done
        ld (ne_pos),a
        jp .draw
.esc:   ld a,1
        ld (ne_cancel),a
.done:  call xc_beep
        ret

lo_space:                       ; the footer
        ld de,s_space
        ld b,23
        ld a,2
        jp scr_ctext
lo_c1:  ld a,1
        jp scr_ctext

ne_ptr: ld a,(ne_pos)
        ld e,a
        ld d,0
        ld hl,car_cap
        add hl,de
        ret

; A = key code -> NZ if newly pressed
khit:   push hl
        push bc
        ld c,a
        rrca
        rrca
        rrca
        and 0x1F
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

ne_pos: db 0
ne_abc: db " ABCDEFGHIJKLMNOPQRSTUVWXYZ",91,92,93,94,95,96,97,98,99,"0123456789.-"
NE_N    equ $-ne_abc
ne_keys: db 0x0E,0x02,0x03,0x0B,0x15,0x0C,0x0A,0x08,0x48,0x30,0x32,0x34,0x40
         db 0x00,0x4A,0x4C,0x11,0x13,0x0D,0x14,0x10,0x04,0x16,0x05,0x12,0x06

; ---------------------------------------------------------------------
; main menu: patrol log pages, then the hall of fame
lo_view:
        ld hl,mis_no            ; as career.asm ca_view: a finished career keeps
        ld de,car_name          ; its 35 missions (career_load makes it 0: only
        ld bc,CAR_LEN           ; "1 .. in progress" was listed until BUILD 354)
        call file_read
        jr z,.have
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,l_title
        ld b,1
        ld a,2
        call scr_ctext
        ld de,l_none
        ld b,10
        call lo_c1
        call lo_space
        call scr_wait
        ret nz
        jp lo_hofshow
.have:  call lo_load
        xor a
.pg:    ld (lg_first),a
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,l_title
        ld b,1
        ld a,2
        call scr_ctext
        ld de,l_cap
        ld b,3
        ld c,1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call pcap
        ld de,l_rank
        ld b,4
        ld c,1
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        call prank
        ld de,l_head
        ld b,5
        ld c,0
        ld a,2
        call scr_text
        ; rows
        ld a,(lg_first)
        ld c,a
        ld b,6
.row:   call lg_has
        jr z,.end
        push bc
        call lg_row
        pop bc
        inc c
        inc b
        ld a,b
        cp 21
        jr c,.row
.end:   ld a,c
        ld (lg_next),a
        ; totals
        ld de,l_tot
        ld b,22
        ld c,0
        ld a,1
        call scr_text
        ld a,3
        ld (txt_fg),a
        ld hl,(car_tons)
        call ptons
        ld a,1
        ld (txt_fg),a
        ld de,h_brt
        call pstr
        ld de,l_comma
        call pstr
        ld a,3
        ld (txt_fg),a
        ld hl,(car_ships)
        ld b,3
        call pnum
        ld a,1
        ld (txt_fg),a
        ld de,l_ships
        call pstr
        ; planes shot down over the whole career (bits 5-7 of each ships byte)
        ld de,l_comma
        call pstr
        ld hl,car_log+2
        ld de,4
        ld bc,NMIS*256
.ap:    ld a,(hl)
        rlca
        rlca
        rlca
        and 7
        add a,c
        ld c,a
        add hl,de
        djnz .ap
        ld a,3
        ld (txt_fg),a
        ld l,c
        ld h,b
        ld b,2
        call pnum
        ld a,1
        ld (txt_fg),a
        ld de,o_lair_hu
        call ov_lang
        call pstr
        call lo_space
        call scr_wait
        ret nz
        ; another page?
        ld a,(lg_next)
        ld c,a
        call lg_has
        jp z,lo_hofshow
        ld a,c
        jp .pg

; C = mission index -> NZ if it has a log line (done, or the current one tried)
lg_has:
        ld a,c
        ld hl,mis_no
        cp (hl)
        jr c,.y
        jr nz,.n
        cp NMIS
        jr nc,.n
        call lg_entry
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        or a
        ret
.n:     xor a
        ret
.y:     or 1
        ret

; C = mission index -> HL = its log entry
lg_entry:
        ld a,c
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,car_log
        add hl,de
        ret

; B = row, C = mission index
lg_row:
        push bc
        push bc
        ld a,1
        ld (txt_fg),a
        ld c,0
        call at_panel
        pop bc
        push bc
        ld l,c
        ld h,0
        inc hl
        ld b,2
        call pnum
        pop bc
        push bc
        ld a,(mis_no)
        cp c
        jr z,.cur
        ld c,17
        call at_panel
        pop bc
        push bc
        ld a,3
        ld (txt_fg),a
        call lg_entry
        ld e,(hl)
        inc hl
        ld a,(hl)
        and 0x0F                ; (warships, torpedo totals above)
        ld d,a
        inc hl
        ld a,(hl)
        push af
        ex de,hl
        call lg_tons
        pop af
        pop bc
        push bc
        push af
        ld c,24
        call at_panel
        pop af
        push af
        and 31                  ; ships (bits 0-4)
        ld l,a
        ld h,0
        ld b,5
        call pnum
        pop af
        rlca                    ; planes shot down (bits 5-7)
        rlca
        rlca
        and 7
        ld l,a
        ld h,0
        ld b,4
        call pnum
        jr .tries
.cur:   ld c,19
        call at_panel
        ld a,2
        ld (txt_fg),a
        ld de,l_run
        call pstr
.tries: pop bc
        push bc
        ld c,34
        call at_panel
        pop bc
        ld a,1
        ld (txt_fg),a
        call lg_entry
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        push af
        and 0x7F                ; bit 7: bonus task done (2026-12-21)
        ld de,l_dash4
        jr z,.nd
        ld l,a
        ld h,0
        ld b,5
        call pnum
        jr .db
.nd:    call pstr
.db:    pop af
        rla
        jr nc,.dt
        ld a,2
        ld (txt_fg),a
        ld a,'B'
        call pchar
.dt:    pop bc                  ; the date last: a long one (16) may run
        ld a,1                  ; into the blanks before the tons
        ld (txt_fg),a
        ld a,c
        ld c,3
        push af
        call at_panel
        pop af
        call md_str
        jp pstr

; HL = tons (x100) in a 7-wide column
lg_tons:
        ld a,h
        or l
        jp nz,ptons
        ld a,' '
        call pchar
        ld a,' '
        call pchar
        ld hl,0
        ld b,5
        jp pnum

; A = mission index -> DE = its date (in the current language)
md_str:
        ld hl,md_hu
        ld e,a
        ld a,(lang)
        or a
        jr z,.h
        ld hl,md_en
.h:     inc e
.f:     dec e
        jr z,.ok
.s:     ld a,(hl)
        inc hl
        or a
        jr nz,.s
        jr .f
.ok:    ex de,hl
        ret

; print the commander's name (without the trailing blanks)
pcap:   ld hl,car_cap+9
        ld b,10
.t:     ld a,(hl)
        cp ' '
        jr nz,.n
        dec hl
        djnz .t
        ret
.n:     ld hl,car_cap
.l:     ld a,(hl)
        push hl
        push bc
        call pchar
        pop bc
        pop hl
        inc hl
        djnz .l
        ret

; print the current rank
prank:  ld a,(car_rank)
; A = rank -> print it
prank_a:
        add a,a
        ld l,a
        ld h,0
        ld de,rank_strs
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        jp pstr

lo_hofshow:
        call hof_load
        xor a
        call scr_open
        MAPSEG SEG_PN
        ld de,f_title
        ld b,1
        ld a,2
        call scr_ctext
        ld ix,hof
        ld b,4
        ld c,1
.e:     push bc
        ld a,b
        ld (hf_row),a
        push bc
        ld a,1
        ld (txt_fg),a
        ld c,2
        call at_panel
        pop bc
        ld a,c
        add a,'0'
        call pchar
        ld a,'.'
        call pchar
        ld a,' '
        call pchar
        ld a,(ix+15)
        or a
        jr nz,.full
        ld de,l_dash
        call pstr
        jr .next
.full:  push ix
        call hof_line
        pop ix
.next:  pop bc
        ld de,HE_SIZE
        add ix,de
        ld a,b
        add a,3
        ld b,a
        inc c
        ld a,c
        cp 6
        jp c,.e
        call lo_space
        jp scr_wait

; one hall of fame entry (IX; the row and place are on the stack) - pnum uses IX
hof_line:
        ld a,3
        ld (txt_fg),a
        push ix
        pop hl
        ld b,10
.nm:    ld a,(hl)
        push hl
        push bc
        call pchar
        pop bc
        pop hl
        inc hl
        djnz .nm
        ld a,(hf_row)
        ld b,a
        ld c,24
        call at_panel
        ld l,(ix+12)
        ld h,(ix+13)
        push ix
        call ptons
        pop ix
        ld a,1
        ld (txt_fg),a
        ld de,h_brt
        call pstr
        ld a,(hf_row)
        inc a
        ld b,a
        ld c,4
        call at_panel
        ld a,(ix+14)
        call prank_a
        ld de,l_comma
        call pstr
        ld de,f_mis1
        call pstr
        ld a,(ix+15)
        ld l,a
        ld h,0
        ld b,1
        cp 10
        jr c,.w1
        inc b
.w1:    call pnum
        ld de,f_mis2
        jp pstr
hf_row: db 0

lg_first:   db 0
lg_next:    db 0
