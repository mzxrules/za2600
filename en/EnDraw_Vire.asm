;==============================================================================
; mzxrules 2024
;==============================================================================

EnDraw_Vire: SUBROUTINE
    lda #>SprE26
    sta enSpr+1
    lda Frame
    and #$10
    lsr ; clc
    adc #<SprE26
    sta enSpr

    ldy #CI_EN_BLUE
    jmp EnDraw_PosAndStunColor

    LOG_SIZE "EnDraw_Vire", EnDraw_Vire