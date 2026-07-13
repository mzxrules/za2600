;==============================================================================
; mzxrules 2024
;==============================================================================

; enState flags
EN_GEL_INIT         = #$80
EN_GEL_SLOWSTEP_1   = #$01
EN_GEL_SLOWSTEP_2   = #$02

; enHp is treated as a bitflag
; xxxx_xxx1 = Gel 1 (represented by pl1 spr)
; xxxx_xx1x = Gel 2 (represented by m1 spr)

; En_ZolGel transforms into an En_Gel that processes two gel enemies.
; It can be spawned as a standalone enemy, or by an En_Zol when the player
; attacks it without a strong enough weapon.
;
; When transformed into by an En_Zol, the actor will be off-grid due to
; weapon recoil, and must be corrected first. Additionally, a small delay
; is added before transforming into the gel, which is configured in En_Zol
;
; En_ZolGel then configures its state so that the two gels start at the same
; spot, but immediately move in opposing directions at double distance for
; 4 steps. After, it resumes normal En_Gel behavior

; En_Gel has a quirk where the movement logic continues processing on
; dead/phantom gels. While not ideal, this is fine so long as the unwanted gel
; is positioned inbounds.

En_ZolGel: SUBROUTINE
; Setup initial position if offgrid
    lda #SLOT_F0_EN_MOVE
    sta BANK_SLOT

.init_fixgrid
    ldy en0X,x
    lda EnMove_OffgridLUT,y
    bne .init_move
    ldy en0Y,x
    lda EnMove_OffgridLUT,y
    beq .init_cont

.init_move
    lda enStun,x
    and #$FC
    ora enDir,x
    sta enStun,x
    jsr EnMoveDir
    jmp .init_fixgrid

.init_cont
; Idle wait here as a puff of smoke until the timer ends
    lda enGelStepTimer,x
    cmp #1
    adc #0
    sta enGelStepTimer,x
    bne .rts

; enGelStepTimer is 0, allowing each gel to move immediately
    lda #-5 ; move by 4 steps x2
    sta enGelStep,x
    sta enGelStep+2,x

    lda #EN_GEL
    sta enType,x

    lda enStun,x
    and #3
    ; move perpendicular to the last direction travelled
    eor #2
    sta enDir,x
    eor #1
    sta enDir+2,x
    lda #0
    sta enStun,x

    lda #%11
    sta enHp,x

.init_common
    lda en0X,x
    sta mi0X,x
    lda en0Y,x
    sta mi0Y,x

    lda #EN_GEL_INIT
    sta enState,x

    jsr Random
    sta enGelAnim,x

.rts
    rts

En_Gel: ; SUBROUTINE
    lda enState,x
    bmi .main ; EN_GEL_INIT

    lda #1
    sta enHp,x

    bpl .init_common ; jmp

.main
    lda enGelAnim,x
    clc
    adc #$11
    sta enGelAnim,x

.checkDamaged
    lda #SLOT_F0_BATTLE
    sta BANK_SLOT

    lda enHp,x
    sta enGelHpTemp

    lda #%11
    sta enGelTemp
    jsr HbGetPlAtt
    jsr HbEnSq4
.test_01
    ror enGelHpTemp
    bcc .test_10
    jsr HbPlAttCollide_EnBB
    lda HbResult
    bpl .test_10 ; not HB_BOX_HIT
    lda #%10
    sta enGelTemp
.test_10
    ror enGelHpTemp
    bcc .end_checkhit
    lda mi0X,x
    sta Hb_bb_x
    lda mi0Y,x
    sta Hb_bb_y
    jsr HbPlAttCollide
    lda HbResult
    bpl .end_checkhit ; not HB_BOX_HIT
    lda #%01
    and enGelTemp
    sta enGelTemp

.end_checkhit
; restore common enemy bank
    lda #SLOT_F0_EN
    sta BANK_SLOT
    lda enHp,x
    and enGelTemp
    sta enHp,x
    bne .endCheckDamaged
    jmp EnSys_KillEnemyA
.endCheckDamaged

; Check player hit
    bit plState2
    bvc .endCheckHit ; EN_LAST_DRAWN
    bit CXPPMM
    bmi .isHit
    bit CXM1P
    bpl .endCheckHit
.isHit
    lda #-4
    jsr UPDATE_PL_HEALTH
.endCheckHit

; Set enNum to double entity index
    lda enNum
    sta enGelNum
    lda enState,x
    sta enGelEnState
; select gel to update this frame
    lda Frame
    ror
    bcc .set_GelNum
    inx
    inx
.set_GelNum
    stx enNum

; Movement
    lda #SLOT_F0_EN_MOVE
    sta BANK_SLOT

; update EnMoveNX/NY
    lda en0X,x
    lsr
    lsr
    sta EnMoveNX
    lda en0Y,x
    lsr
    lsr
    sta EnMoveNY

    lda enGelStepTimer,x
    cmp #1
    adc #0
    sta enGelStepTimer,x
    bne .finally

    ldy en0X,x
    lda EnMove_OffgridLUT,y
    bne .move
    ldy en0Y,x
    lda EnMove_OffgridLUT,y
    bne .move

    jsr EnMove_Card_WallCheck
    lda enGelStep,x
    cmp #1
    adc #0
    sta enGelStep,x
    bne .go_direction

    jsr Random
    tay
    and #1
    ora #-4 ; (-3 or -4 for step dist 2 or 3)
    sta enGelStep,x
    tya
    and #$F8
    ora #$E0 ; -32 to -8
    sta enGelStepTimer,x
    lda enGelEnState
    ora EnGel_SlowstepFlag,x
    sta enGelEnState

    jsr EnMove_Card_NewDir
    sty enDir,x
    bpl .finally ; jmp

.go_direction
    jsr EnMove_Card_RandDirIfBlocked
    sty enDir,x

.move
    jsr EnMoveDir
    lda enGelEnState
    and EnGel_SlowstepFlag,x
    bne .finally
    jsr EnMoveDir

.finally
    ldx enGelNum
    stx enNum
    lda enGelEnState
    sta enState,x
    rts

EnGel_SlowstepFlag:
    .byte #EN_GEL_SLOWSTEP_1, #EN_GEL_SLOWSTEP_1
    .byte #EN_GEL_SLOWSTEP_2, #EN_GEL_SLOWSTEP_2