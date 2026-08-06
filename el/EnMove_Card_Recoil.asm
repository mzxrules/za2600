;==============================================================================
; mzxrules 2023
;==============================================================================

; INCLUDE "gen/EnMove_OffgridLUT.asm"

;==============================================================================
; Applies recoil movement, if applicable
; X = enNum
;==============================================================================
EnMove_Card_Recoil: SUBROUTINE
    lda enStun,x
    cmp #EN_STUN_RT
    bcc .doThings
.end_recoil
    lda enState,x
    and #~#EN_ENEMY_MOVE_RECOIL
    sta enState,x
.rts
    rts
EnMove_Card_RecoilMove
    lda enStun,x
.doThings
    and #3
    sta EnMoveTemp0 ; enRecoilDir
    and #2
    bne .recoil_ud
.recoil_lr
    ; if not x grid aligned
    ldy en0Y,x
    lda EnMove_OffgridLUT,y
    bne .end_recoil

    lda enStun,x
    cmp #EN_STUN_TIME1
    bcs .tryMove

    ldy en0X,x
    lda EnMove_OffgridLUT,y
    clc
    adc en0X,x
    sta en0X,x
    rts

.recoil_ud
    ; if not y grid aligned
    ldy en0X,x
    lda EnMove_OffgridLUT,y
    bne .end_recoil

    lda enStun,x
    cmp #EN_STUN_TIME1
    bcs .tryMove

    ldy en0Y,x
    lda EnMove_OffgridLUT,y
    clc
    adc en0Y,x
    sta en0Y,x
    rts

.tryMove
    jsr EnMove_Card_WallCheck
    ldy EnMoveTemp0
    lda Bit8,y
    and EnMoveBlockedDir
    bne .end_recoil
.moveDel
    lda #8
    clc
    adc EnMoveTemp0
    tay
    jmp EnMoveDel
