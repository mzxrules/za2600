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
    lda plState2
    and #PS_ACTIVE_ITEM
    cmp #PLAYER_BOMB
    bne .rts
    ldy plItemTimer
    bpl .rts ; Bomb not alive
    cpy #ITEM_ANIM_BOMB_BREAKWALL
    bpl RsDestroy_OpenAndRunRsInit ; jmp
.rts
    rts