; =====================================================================
;  The patrol's route and events for the replay (src/replay.asm), the
;  mission code of random missions (BUILD 295, Balázs 2026-12-24: "Mind a
;  4-et kérem").  Page 0/1: called from code2, code3 and overlays.
;  Data: vars.asm rt_* (saved with the game).
; =====================================================================
TE_TORP     equ 0           ; torpedo fired        (merged within a point)
TE_MER      equ 1           ; merchant sunk by us
TE_WAR      equ 2           ; warship sunk by us
TE_AIR      equ 3           ; aircraft shot down
TE_DMG      equ 4           ; damage taken         (merged within a point)
TE_DONE     equ 5           ; main task done
TE_BON      equ 6           ; bonus task done
TE_N        equ 7

