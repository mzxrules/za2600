;==============================================================================
; mzxrules 2023
;==============================================================================

; INCLUDE "gen/EnMove_RandDirLUT.asm"

;==============================================================================
; Randomly selects a new cardinal direction
; EnMoveNextDir returns new direction
; X = enNum
; Y = EnMoveNextDir
;
; EnMoveRandDirSeed is a number between 0 and 23, such that:
; xxx11 = The first pick out of 4 EN_DIR directions
; xx1xx = permutation pattern
; 11xxx = permutation pattern "roll" index (0-2)
;
; The goal is to randomly select an EN_DIR until either an unblocked direction
; is found, or all directions are exhausted. We start by generating a random
; number between 0 and 23 for EnMoveRandDirSeed. This selects one out of the
; 24 possible permutations for selecting the 4 EN_DIR.
;
; Then, we generate the permutation using the following algorithm:
;
; Pick 1 is directly encoded into the EnMoveRandDirSeed variable.
; Pick 2 is EnMove_RandDirLUT index (EnMoveRandDirSeed + 24 +  0) % 24
; Pick 3 is EnMove_RandDirLUT index (EnMoveRandDirSeed + 24 -  8) % 24
; Pick 4 is EnMove_RandDirLUT index (EnMoveRandDirSeed + 24 - 16) % 24
;
; The structure of EnMove_RandDirLUT is somewhat tricky to explain.
;
; Note that after selecting the first direction, there are 3 remaining,
; giving us 6 unique permutations. These can be further simplified
; into two basic patterns: [0, 1, 2] and [0, 2, 1]
; We can cover all 6 permutations by selecting one of the two patterns at
; random, then "rolling" the digits in the pattern 0 to 2 places at random
;
; As such, an index into EnMove_RandDirLUT is structured such that...
; xxx11 = Offsets to a choose 3 permutation that omits the EN_DIR it matches
; 111xx = Creates the choose 3 permutation id (0-6), where...
; xx1xx = is an offset to one of the two basic permutation patterns and...
; 11xxx = is the "roll" (0-2) that is stepped to fetch the pick 3 sequence
;==============================================================================
EnMove_Card_RandDir: SUBROUTINE
    lda #3
    sta EnMoveRandDirCount
    jsr Random              ; 32
; Generate a random number between 0-2
    ldy #0
    cmp #$55
    bcc .select_seed
    iny
    cmp #$AA
    bcc .select_seed
    iny
.select_seed ; y = permutation pattern index
    and #7
    ora Mul8,y
    sta EnMoveRandDirSeed
    and #3
    tay ; EnMoveNextDir
.loop
    lda Bit8,y
    and EnMoveBlockedDir
    beq .select

    dec EnMoveRandDirCount
    bmi .miss
    ldy EnMoveRandDirSeed   ; 3
    ldx EnMove_RandDirStepLUT,y  ; 4
    stx EnMoveRandDirSeed
    ldy EnMove_RandDirLUT,x       ; 4
    bpl .loop
.select
.miss
    ldx enNum
    sty EnMoveNextDir
    rts

;==============================================================================
; Attempts to select enDir, then if blocked randomly selects cardinal direction
; EnMoveNextDir returns new direction
; X = enNum
; Y = EnMoveNextDir
;==============================================================================
EnMove_Card_RandDirIfBlocked:
    lda #3
    sta EnMoveRandDirCount
    jsr Random
; Generate a random number between 0-2
    ldy #0
    cmp #$55
    bcc .select3
    iny
    cmp #$AA
    bcc .select3
    iny
.select3 ; y = permutation pattern index
; Only the 111xx bits are seeded by RNG, the low bits are set based on enDir
    and #4
    ora Mul8,y
    ora enDir,x
    sta EnMoveRandDirSeed   ; 3
    ldy enDir,x
    bpl .loop ; JMP
