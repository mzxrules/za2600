;==============================================================================
; mzxrules 2024
;==============================================================================

; INCLUDE "gen/EnMove_Ord_BorderCheckLUT.asm"

;==============================================================================
; Tests if flying enemy hits the board boundaries
; X = enNum
; Y = next unblocked direction
;==============================================================================
EnMove_Ord_BorderCheck: SUBROUTINE
    lda #EnBoardXR

;==============================================================================
; Tests if flying enemy hits the board boundaries
; A = Custom EnBoardXR value
; X = enNum
; Y = next unblocked direction
;==============================================================================
EnMove_Ord_BorderCheck_BoardXR: SUBROUTINE
    sta EnMoveOrdBoardXR
    ldy enDir,x

.check_left
    lda en0X,x
    cmp #EnBoardXL
    bcs .check_right

    lda EnMove_Ord_BorderCheckLUT+$00,y
    tay

.check_right
    lda en0X,x
    cmp EnMoveOrdBoardXR ;#EnBoardXR
    bcc .check_up

    lda EnMove_Ord_BorderCheckLUT+$08,y
    tay

.check_up
    lda en0Y,x
    cmp #EnBoardYU
    bcc .check_down

    lda EnMove_Ord_BorderCheckLUT+$10,y
    tay

.check_down
    lda en0Y,x
    cmp #EnBoardYD
    bcs .rts

    lda EnMove_Ord_BorderCheckLUT+$18,y
    tay

.rts
    rts
