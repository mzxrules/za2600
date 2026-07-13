;==============================================================================
; mzxrules 2023
;==============================================================================
RsInit_StairsBlockPath: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PATH_PUSH_BLOCK
    sta blType

    lda #$80
    sta blY
    rts