;==============================================================================
; mzxrules 2024
;==============================================================================

RsInit_StairsBlock_P1C2C: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK
    sta blType

    ldx #$1C
    stx blX
    ldx #$2C
    stx blY

    ldy #1
.loop
    lda rPF1RoomL+9,y
    and #$FC
    sta wPF1RoomL+9,y
    dey
    bpl .loop
    rts