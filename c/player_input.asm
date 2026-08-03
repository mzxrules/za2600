;==============================================================================
; mzxrules 2022
;==============================================================================

; Carry stores "Is PS_LOCK_AXIS set?"
; Zero flags stores directional axis:
; 0 = x-axis
; 1 = y-axis
MovePlayer:
MovePlayerR: SUBROUTINE
    bcc .MovePlayerRFr
    bne .rts
.MovePlayerRFr
    lda #PL_DIR_R
    sta plDir
    inc plX
.rts
    rts

MovePlayerL:
    bcc .MovePlayerLFr
    bne .rts
.MovePlayerLFr
    lda #PL_DIR_L
    sta plDir
    dec plX
    rts

MovePlayerD:
    bcc .MovePlayerDFr
    beq .rts
.MovePlayerDFr
    lda #PL_DIR_D
    sta plDir
    dec plY
    rts

MovePlayerU:
    bcc .MovePlayerUFr
    beq .rts
.MovePlayerUFr
    lda #PL_DIR_U
    sta plDir
    inc plY
MovePlayerN:
    rts

PlayerPause: SUBROUTINE
    bit rINPTAB
    bvs .skipCheckForPause
    lda plItemTimer
    bmi .skipCheckForPause
; Check Flute Warp in
    lda plState3
    and #[#PS_ACTIVE_ITEM2 & $FE]
    cmp #PLAYER_FLUTE_FX
    bne .noWarpIn
    bit plItem2Dir ; PS_CATCH_WIND
    bmi .skipCheckForPause
.noWarpIn
; Check death
    ldx plHealth
    dex
    bmi .skipCheckForPause
    ldy #HALT_TYPE_PAUSE_GAME
    jmp HALT_GAME_FC
.skipCheckForPause
    rts

PlayerInput: SUBROUTINE
    ; test if player locked
    lda #PS_LOCK_ALL
    bit plState
    beq .InputContinue
    lda plState
    and #~#PS_USE_ITEM
    sta plState
    lda plState2
    and #PS_ACTIVE_ITEM
    bne .rts2
    sta plItemTimer
.rts2
    rts
.InputContinue
    ; Test and update fire button state and related flags
    lda plState
    cmp #INPT_FIRE_PREV ; Test if fire pressed last frame, store in carry
    and #~[INPT_FIRE_PREV + PS_USE_ITEM] ; mask out button held and use current item event
    ora #$80 ; INPT_FIRE_PREV
    bit rINPTAB
    bmi .FireNotHit ; Button not pressed
    eor #$80 ; invert flag
    bcc .FireNotHit ; Button held down
    ldx plItemTimer
    bne .FireNotHit ; Item in use
    ora #PS_USE_ITEM
.FireNotHit
    sta plState

; Player Recoil
    lda plStun
    bpl .noRecoil
    cmp #PL_STUN_RT
    bcs .noRecoil
    lsr
    lsr
    and #3
    tax
    lda PlayerStunColors,x
    sta wPlColor

    lda plStun
    and #3
    tay ; plRecoilDir
    ldx ObjXYAddr,y         ; 4
    lda OBJ_PL,x            ; 4
    clc
    adc PlayerRecoilDist,y  ; 4*
    sta OBJ_PL,x            ; 4
; clamp recoil movement to board bounds
    ldx plX
    ldy plY
.recoilL
    cpx #BoardXL
    bcs .recoilR
    ldx #BoardXL
.recoilR
    cpx #BoardXR
    bcc .recoilD
    ldx #BoardXR
.recoilD
    cpy #BoardYD
    bcs .recoilU
    ldy #BoardYD
.recoilU
    cpy #BoardYU
    bcc .recoilSetPlXY
    ldy #BoardYU
.recoilSetPlXY
    stx plX
    sty plY
    rts
.noRecoil
    lda plState
    ldx #COLOR_PLAYER_02
    bit ITEMV_RING_RED
    bmi .setPlColor
    ldx #COLOR_PLAYER_01
    bvs .setPlColor
    ldx #COLOR_PLAYER_00
.setPlColor
    stx wPlColor

    and #PS_LOCK_MOVE_EN | #PS_LOCK_MOVE_IT
    bne .rts

; Move by joystick:
    ldy rINPTJ
    ldx PlInput_DirMov_AxisCheckOff,y
    lda $00,x
    and #3
    ora PlInput_DirMov_PatternOff,y
    tax
    lda #>MovePlayer
    pha
    lda PlInput_DirMov_PtrLo,x
    pha

; Set flags for MovePlayer* routines
    lda plState
    lsr ; PS_LOCK_AXIS
    lda #2
    bit plDir

.rts
    rts

PlayerRecoilDist:
    .byte 2, -2, -2, 2

    LOG_SIZE "Input", PlayerInput

PlayerItem: SUBROUTINE
    ; update player item timers
    lda plItemTimer
    cmp #1
    adc #0
    sta plItemTimer
    bne .skipUnlock
    lda plState
    and #~PS_LOCK_MOVE_IT
    sta plState
.skipUnlock

    lda plItem2Time
    cmp #1
    adc #0
    sta plItem2Time

    jsr PlayerUseItem
    jsr PlayerUpdateItem
    jsr PlayerUpdateSecondaryItem
    rts

PlayerUseItem: SUBROUTINE
    bit plState
    bvc .rts ;PS_USE_ITEM
    lda plState2
    and #PS_ACTIVE_ITEM
    tax
    lda PlUseItemH,x
    pha
    lda PlUseItemL,x
    pha
.rts
    rts

PlayerUpdateItem: SUBROUTINE
    ldy plItemTimer
    beq .rts
    lda plState2
    and #PS_ACTIVE_ITEM
    tax
    lda PlUpdateItemH,x
    pha
    lda PlUpdateItemL,x
    pha
.rts
    rts

PlayerUpdateSecondaryItem: SUBROUTINE
    lda plState3
    and #PS_ACTIVE_ITEM2
    tax
    cpx #PLAYER_FLUTE_FX2
    beq .forceWarpIn
    ldy plItem2Time
    beq .rts
.forceWarpIn
    lda PlUpdateItemH+8,x
    pha
    lda PlUpdateItemL+8,x
    pha
.rts
    rts
