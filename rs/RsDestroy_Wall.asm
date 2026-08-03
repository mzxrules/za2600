;==============================================================================
; mzxrules 2026
;==============================================================================

Rs_EntCaveWallCenterBlocked:
Rs_EntCaveWallLeftBlocked:
Rs_EntCaveWallRightBlocked:
Rs_EntCaveWallBlocked_P2820:
Rs_EntCaveWallBlocked_P4820:

;==============================================================================
; RsDestroy_Wall
;----------
; Tests if a wall was destroyed by a bomb, and updates the room state if so.
; X = roomRS
;----------
; More information can be found in pf_destroy.py
;==============================================================================
RsDestroy_Wall: SUBROUTINE
; Test if ball collision occurred
    bit CXM0FB
    bvc .rts
; Active Item is Bomb
    lda plState2
    and #PS_ACTIVE_ITEM
    cmp #PLAYER_BOMB
    bne .rts
; Bomb not alive
    ldy plItemTimer
    bpl .rts
; Bomb was not drawn last frame
    lda plItem2Time
    ror
    bcs .rts

    cpy #ITEM_ANIM_BOMB_BREAKWALL
    bpl RsDestroy_OpenAndRunRsInit ; jmp
.rts
    rts