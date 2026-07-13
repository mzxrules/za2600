;==============================================================================
; mzxrules 2026
;==============================================================================

RsInit_StairsBlockArrow: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK_ARROW
    sta blType

    ldx #$18
    stx blX
    ldx #$2C
    stx blY
    rts
    LOG_SIZE "RsInit_BlockArrow", RsInit_BlockArrow