;==============================================================================
; mzxrules 2024
;==============================================================================

RsInit_StairsBlockSpiralKey:
RsInit_StairsBlockSpiral: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK
    sta blType

    ldx #$28
    stx blX
    ldx #$40
    stx blY
    rts