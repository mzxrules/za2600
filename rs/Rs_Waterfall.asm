;==============================================================================
; mzxrules 2022
;==============================================================================
Rs_Waterfall: SUBROUTINE
    lda #EN_WATERFALL
    sta enType
    ldx #$40
    lda #$38
    ldy #$30
    jmp RS_TRY_ENTER_CAVE_ARG_Y