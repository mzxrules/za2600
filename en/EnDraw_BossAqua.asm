;==============================================================================
; mzxrules 2024
;==============================================================================

EnDraw_BossAqua: SUBROUTINE
    sec
    lda en0Y
    sbc #18-8
    sta enY

    lda Frame
    and #1
    tax ; For EnDraw_SmallMissile
    ora enState
    and #EN_BOSS_AQUA_ANIM_MASK
    tay
    ror ; set carry to frame

    lda en0X
    bcc .skipSprShift ; c clear
    adc #8-1 ; c should clear
.skipSprShift
    ; assume c clear
    sta enX

    lda BossAqua_SprL,y
    sta enSpr+1
    lda BossAqua_SprH,y
    sta enSpr

    lda enStun
    asl
    asl
    adc #COLOR_EN_GREEN
    sta wEnColor
    lda #18-1
    sta wENH
    jmp EnDraw_SmallMissile

BossAqua_SprL:
    .byte #>SprAqua0, #>SprAqua2, #>SprAqua1, #>SprAqua2

BossAqua_SprH:
    .byte #<SprAqua0, #<SprAqua2, #<SprAqua1, #<SprAqua2