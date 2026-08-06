;==============================================================================
; mzxrules 2023
;==============================================================================

EnMove_Card_NewDir: SUBROUTINE
    lda Rand16
    bmi .contdir_seek
    jmp EnMove_Card_RandDir
.contdir_seek
    jmp EnMove_Card_SeekDir
