;==============================================================================
; mzxrules 2023
;==============================================================================

; Room $1A
EN_WATERFALL_HEIGHT = #32-1
EN_WATERFALL_POSY   = #$38

; Unused height/pos for overworld room #$0A
EN_WATERFALL_ALT_HEIGHT = #24-1
EN_WATERFALL_ALT_POSY   = #$8


En_Waterfall: = ALWAYS_RTS
EnDraw_Waterfall: SUBROUTINE
    ; draw sprite
    lda #$40
    sta enX
    ldx #EN_WATERFALL_HEIGHT
    ldy #EN_WATERFALL_POSY

    stx wENH
    sty enY
    lda #>SprWaterfall0
    sta enSpr+1

    ldy #COLOR_EN_LIGHT_BLUE
    lda Frame
    ror
    bcc .set
.alt ; carry set
    ldy #COLOR_PF_BLUE_L
    adc #4
.set
    and #$7
    adc #<SprWaterfall1-7
    sta enSpr
    sty wEnColor
    rts

    LOG_SIZE "EnDraw_Waterfall", EnDraw_Waterfall