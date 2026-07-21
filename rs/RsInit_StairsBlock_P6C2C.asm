;==============================================================================
; mzxrules 2026
;==============================================================================

RsInit_StairsBlock_P6C2C: SUBROUTINE
    lda #RF_NO_ENCLEAR
    ora roomFlags
    sta roomFlags
    lda #BL_PUSH_BLOCK
    sta blType

    ldx #$6C
    stx blX
    ldx #$2C
    stx blY

    ldy #1
.loop
    lda rPF1RoomR+9,y
    and #$F3
    sta wPF1RoomR+9,y
    dey
    bpl .loop
    rts