;==============================================================================
; mzxrules 2024
;==============================================================================

EnDraw_Zol: SUBROUTINE
    lda #>SprE22
    sta enSpr+1

    lda Frame
    and #$10
    lsr ; clc
    adc #<SprE22
    sta enSpr

    ldy #CI_EN_BLACK
    jmp EnDraw_PosAndStunColor