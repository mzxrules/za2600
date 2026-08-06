;==============================================================================
; mzxrules 2024
;==============================================================================

; INCLUDE "gen/EnMove_SeekDirLUT.asm"

;==============================================================================
; Selects a new direction based on the shortest path to the player
; X = enNum
;==============================================================================
EnMove_Ord_SeekDir: SUBROUTINE
    lda #0
    sta EnMoveSeekFlags

    lda en0X,x
    sec
    sbc plX
    sta EnMoveTemp0 ; enX - plX >= 0, left
                    ; enX - plX <  0, right

    rol EnMoveSeekFlags
    bit EnMoveTemp0
    bpl .checkY
    ; negate A
    eor #$FF
    adc #1
    sta EnMoveTemp0

.checkY
    lda en0Y,x
    sec
    sbc plY
    sta EnMoveTemp1 ; enY - plY >= 0, down
                    ; enY - plY <  0, up

    rol EnMoveSeekFlags
    bit EnMoveTemp1
    bpl .checkAxis
    ; negate A
    eor #$FF
    adc #1
    sta EnMoveTemp1

.checkAxis
    lda EnMoveTemp0
    sec
    sbc EnMoveTemp1 ; abs(xDelta) - abs(yDelta)
    lda EnMoveSeekFlags
    rol
    asl
    asl
    tax
.loop
    inx
    ldy EnMove_SeekDirLUT-1,x
    ldx enNum
    rts
