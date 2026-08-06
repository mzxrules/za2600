;==============================================================================
; mzxrules 2023
;==============================================================================

EnMove_Card_ContDir: SUBROUTINE
    lda Rand16
    bmi .contdir_seek
    jmp EnMove_Card_RandDirIfBlocked
.contdir_seek
    jmp EnMove_Card_SeekDirIfBlocked
