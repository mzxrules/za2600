;==============================================================================
; mzxrules 2023
;==============================================================================

; INCLUDE "gen/EnMove_SeekDirLUT.asm"

;==============================================================================
; Selects a new direction based on the shortest path to the player, but only
; If the current path is blocked
; X = enNum
; Y = EnMoveNextDir
;==============================================================================
EnMove_Card_SeekDirIfBlocked: SUBROUTINE
    ldy enDir,x
    lda Bit8,y
    and EnMoveBlockedDir
    beq .found_dir

;==============================================================================
; Selects a new direction based on the shortest path to the player
; X = enNum
; Y = EnMoveNextDir
;==============================================================================
EnMove_Card_SeekDir:
    lda #0
    sta EnMoveSeekFlags

    lda en0X,x
    sec
    sbc plX
    sta EnMoveTemp0 ; enX - plX >= 0, left (carry set)
                    ; enX - plX <  0, right (carry clear)

    rol EnMoveSeekFlags ; clear carry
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
    sta EnMoveTemp1 ; enY - plY >= 0, down (carry set)
                    ; enY - plY <  0, up (carry clear)

    rol EnMoveSeekFlags ; clear carry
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
    lda Bit8,y
    and EnMoveBlockedDir
    bne .loop
.found_dir
    ldx enNum
    sty EnMoveNextDir
    rts
