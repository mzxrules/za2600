;==============================================================================
; mzxrules 2023
;==============================================================================

; INCLUDE "gen/room_collision_lut.asm"
; INCLUDE "gen/EnMove_BallBlockedLUT.asm"

;==============================================================================
; Finds walls cardinal to position (EnMoveNX, EnMoveNY)
; EnMoveBlockedDir stores all blocked directions
; X = enNum
; Clobbers Y register
;==============================================================================
EnMove_Card_WallCheck: SUBROUTINE
; Check if ball is blocking the way
    lda blY
    sec
    sbc en0Y,x
    clc
    adc #8
    cmp #17
    bcs .ballNotBlocking
    tay
    lda blX
    sec
    sbc en0X,x
    clc
    adc #8
    cmp #17
    bcs .ballNotBlocking
    tax
    lda EnMove_BallBlockedXLUT,x
    and EnMove_BallBlockedYLUT,y
    bpl .endBallCheck ;jmp
.ballNotBlocking
    lda #0
.endBallCheck
; Check board boundaries
    ldx EnMoveNX
    cpx #[EnBoardXR/4]
    bcc .testBlockedL
    ora #EN_BLOCKED_DIR_R
.testBlockedL
    cpx #[EnBoardXL/4] + 1
    bcs .testBlockedD
    ora #EN_BLOCKED_DIR_L
.testBlockedD
    ldy EnMoveNY
    cpy #[EnBoardYD/4] + 1
    bcs .testBlockedU
    ora #EN_BLOCKED_DIR_D
.testBlockedU
    cpy #[EnBoardYU/4]
    bcc .checkPFHit
    ora #EN_BLOCKED_DIR_U
.checkPFHit
    sta EnMoveBlockedDir


;EnCol_RoomSprCheck_XA:
.dl ; LEFT (-1, 0)
    tya ; EnMoveNY

; todo - determine if bounds check is necessary
    ; cpx #[$04/4 + 1] ; 2
    ; bmi .dl_blocked
    ; cpy #[$10/4] ; 2
    ; bmi .dl_blocked

    cpx #[$60/4 + 1]
    beq .dl_special_right
    cpx #[$20/4 + 1]
    beq .dl_special_left
    clc
    adc room_col8_off-1 -1,x
    tay
    lda rPF1RoomL-2,y
    ora rPF1RoomL-1,y
    and room_col8_mask-1 -1,x
    bne .dl_blocked
    beq .dr

.dl_special_right
    adc #ROOM_PX_HEIGHT -1
.dl_special_left
    tay
    lda rPF1RoomL-2,y
    ora rPF1RoomL-1,y
    ora rPF2Room-2,y
    ora rPF2Room-1,y
    and #1
    beq .dr

.dl_blocked
    lda #EN_BLOCKED_DIR_L
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir


.dr ; RIGHT (1, 0)
    ldy EnMoveNY
    tya

    cpx #[$60/4 - 1]
    beq .dr_special_right
    cpx #[$20/4 - 1]
    beq .dr_special_left
    clc
    adc room_col8_off-1 +1,x
    tay
    lda rPF1RoomL-2,y
    ora rPF1RoomL-1,y
    and room_col8_mask-1 +1,x
    bne .dr_blocked
    beq .dud

.dr_special_right
    adc #ROOM_PX_HEIGHT -1
.dr_special_left
    tay
    lda rPF1RoomL-2,y
    ora rPF1RoomL-1,y
    ora rPF2Room-2,y
    ora rPF2Room-1,y
    and #1
    beq .dud

.dr_blocked
    lda #EN_BLOCKED_DIR_R
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir

.dud
    ; UP   (0,  1)
    ; DOWN (0, -1)

    ldy EnMoveNY
    tya

    cpx #[$60/4]
    beq .dud_special_right
    cpx #[$20/4]
    beq .dud_special_left
    clc
    adc room_col8_off-1,x
    tay
    lda rPF1RoomL-2 +1,y
    ora rPF1RoomL-1 +1,y
    and room_col8_mask-1,x
    beq .dud2
    lda #EN_BLOCKED_DIR_U
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir
.dud2
    lda rPF1RoomL-2 -1,y
    ora rPF1RoomL-1 -1,y
    and room_col8_mask-1,x
    beq .rts
    lda #EN_BLOCKED_DIR_D
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir
    ldx enNum
    rts

.dud_special_right
    adc #ROOM_PX_HEIGHT -1
.dud_special_left
    tay
    lda rPF1RoomL-2 +1,y
    ora rPF1RoomL-1 +1,y
    ora rPF2Room-2 +1,y
    ora rPF2Room-1 +1,y
    and #1
    beq .dud_special_right2
    lda #EN_BLOCKED_DIR_U
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir
.dud_special_right2
    lda rPF1RoomL-2 -1,y
    ora rPF1RoomL-1 -1,y
    ora rPF2Room-2 -1,y
    ora rPF2Room-1 -1,y
    and #1
    beq .rts
    lda #EN_BLOCKED_DIR_D
    ora EnMoveBlockedDir
    sta EnMoveBlockedDir
.rts
    ldx enNum
    rts
