;==============================================================================
; mzxrules 2024
;==============================================================================

EnDraw_Gel: SUBROUTINE
    ldy #CI_EN_BLACK
    jsr EnDraw_PosAndStunColor
    jsr EnDraw_Gel2
    lda Frame

    lda #>SprE13
    sta enSpr+1
    lda #<SprE13
    sta enSpr

    ldy #$80 ; draw off-screen
    lda enHp,x
    ror
    bcs .test_draw_second
    sty enY

.test_draw_second
    ror
    bcs .apply_shake
    sty m1Y

.apply_shake
    ldy enGelAnim,x
    tya
    and #$E0
    bne .skip_obj_en_Shake
    inc enX
.skip_obj_en_Shake
    tya
    and #$E
    bne .rts
    inc m1X
.rts
    rts