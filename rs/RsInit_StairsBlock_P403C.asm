;==============================================================================
; mzxrules 2022
;==============================================================================

RsInit_StairsBlock_P403C: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK
    sta blType

    ldx #$40
    stx blX
    lda #$3C
    sta blY

    lda #0
    sta wPF2Room + 13
    sta wPF2Room + 14
    rts