;==============================================================================
; mzxrules 2026
;==============================================================================

; INCLUDE "el/MoveDir_Data.asm"

EnMoveDir:
    ldy enDir,x
EnMoveDel:
    lda en0X,x      ; 4
    clc             ; 2
    adc MoveDir_DeltaX,y   ; 4
    sta en0X,x      ; 4 (14)

    lda en0Y,x      ; 4
    clc             ; 2
    adc MoveDir_DeltaY,y   ; 4
    sta en0Y,x      ; 4 (28)

    rts             ; 6 (34)
