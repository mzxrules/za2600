;==============================================================================
; mzxrules 2026
;==============================================================================

PlDraw_RangFx: SUBROUTINE
    lda Frame
    and #4
    ror ; clc
    ror
    tay
;   clc
    lda plm1X
    adc WeaponOffX_rang,y
    sta m0X
    clc
    lda plm1Y
    adc WeaponOffY_rang,y
    sta m0Y

    lda .rangM0H,y
    sta wM0H
    lda .rangNUSIZ0,y
    sta wNUSIZ0_T
    rts

.rangM0H ; Vert, Horiz
    .byte #3, #1

.rangNUSIZ0
    .byte #%010000, #%100000