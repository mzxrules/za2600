;==============================================================================
; mzxrules 2024
;==============================================================================

RsInit_Waterfall: SUBROUTINE
    lda #BL_PUSH_BLOCK_WATERFALL
    sta blType

    lda #$40
    sta blX
    lda #$38
    sta blY

    lda #$7F
    sta wPF2Room + 12
    sta wPF2Room + 13
    rts