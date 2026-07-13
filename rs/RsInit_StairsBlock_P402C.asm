;==============================================================================
; mzxrules 2022
;==============================================================================

RsInit_StairsBlock_P402C: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK
    sta blType

    ldx #$40
    stx blX
    ldx #$2C
    stx blY

    ldy #1
.loop
    lda rPF2Room+9,y
    and #$7F
    sta wPF2Room+9,y
    dey
    bpl .loop
    rts