;==============================================================================
; mzxrules 2026
;==============================================================================

MoveDir_DeltaX:
    .byte -1,  1,  0,  0 ; cardinals
    .byte -1, -1,  1,  1 ; diagonals
    .byte -4,  4,  0,  0 ; cardinals 4x

MoveDir_DeltaY:
    .byte  0,  0,  1, -1 ; cardinals
    .byte  1, -1,  1, -1 ; diagonals
    .byte  0,  0,  4, -4 ; cardinals 4x

MoveDir_ReflectBounce:
    .byte EN_DIR_R
    .byte EN_DIR_L
    .byte EN_DIR_D
    .byte EN_DIR_U

MoveDir_ReflectBounceDiagonal:
    .byte EN_DIR_RD
    .byte EN_DIR_RU
    .byte EN_DIR_LD
    .byte EN_DIR_LU
