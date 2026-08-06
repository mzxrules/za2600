;==============================================================================
; mzxrules 2024
;==============================================================================

; enState flags
EN_BOSS_MANHANDLA_INIT          = #$80
EN_BOSS_MANHANDLA_END_BOUNCE    = #$40
EN_BOSS_MANHANDLA_HEAD_MASK     = #$0F
EN_BOSS_MANHANDLA_HEAD_L        = #[1 << #EN_DIR_L]
EN_BOSS_MANHANDLA_HEAD_R        = #[1 << #EN_DIR_R]
EN_BOSS_MANHANDLA_HEAD_U        = #[1 << #EN_DIR_U]
EN_BOSS_MANHANDLA_HEAD_D        = #[1 << #EN_DIR_D]

; Head flags also apply to enManhandlaHitFlags and enManhandlaInvince

En_BossManhandla: SUBROUTINE
    bit enState
    bmi .main
    lda #[#EN_BOSS_MANHANDLA_INIT | #EN_BOSS_MANHANDLA_HEAD_MASK]
    sta enState

; 4 hp per head
    lda #$40 - $10
    sta enHp
    sta enHp+1
    sta enHp+2
    sta enHp+3

    lda #4
    sta enDir

    lda #$40
    sta en0X
    lda #$2C
    sta en0Y
    lda #0
    sta enManhandlaStun
    rts
.main

.checkDamaged
    lda #SLOT_F0_BATTLE
    sta BANK_SLOT
    jsr HbGetPlAtt
    jsr HbManhandla

    lda #0
    sta enManhandlaHitFlags

.checkHitLeft
    lda en0Y
    sta Hb_bb_y

    lda en0X
    clc
    adc #-12
    sta Hb_bb_x
    jsr HbPlAttCollide
    lda HbResult
    bpl .checkHitRight ; not HB_BOX_HIT
    lda #EN_BOSS_MANHANDLA_HEAD_L
    sta enManhandlaHitFlags

.checkHitRight
    lda en0X
    clc
    adc #12
    sta Hb_bb_x
    jsr HbPlAttCollide
    lda HbResult
    bpl .checkHitUp ; not HB_BOX_HIT
    lda #EN_BOSS_MANHANDLA_HEAD_R
    ora enManhandlaHitFlags
    sta enManhandlaHitFlags

.checkHitUp
    lda en0X
    sta Hb_bb_x

    lda en0Y
    clc
    adc #12
    sta Hb_bb_y
    jsr HbPlAttCollide
    lda HbResult
    bpl .checkHitDown ; not HB_BOX_HIT
    lda #EN_BOSS_MANHANDLA_HEAD_U
    ora enManhandlaHitFlags
    sta enManhandlaHitFlags

.checkHitDown
    lda en0Y
    clc
    adc #-12
    sta Hb_bb_y
    jsr HbPlAttCollide
    lda HbResult
    bpl .checkHitComplete ; not HB_BOX_HIT
    lda #EN_BOSS_MANHANDLA_HEAD_D
    ora enManhandlaHitFlags
    sta enManhandlaHitFlags

.checkHitComplete

; compute damage dealt per head
    ldy HbDamage
    lda EnDam_Manhandla,y
    asl
    asl
    asl
    asl
    sta HbDamage

    lda #SLOT_F0_EN
    sta BANK_SLOT

; factor in head invincibility
;
; When a head is attacked, it becomes temporarily invincible while Manhandla
; is stunned.
; enManhandlaInvince tracks which heads are currently invincible.
; By toggling those bits (with eor), it creates a bitmask that when applied
; to enManhandlaHitFlags zeroes any hits on invincible heads.
; enState, which tracks which heads are alive, is applied as a mask to
; invalidate hits that connected to any "phantom" head.
    lda enManhandlaInvince
    eor #EN_BOSS_MANHANDLA_HEAD_MASK
    and enManhandlaHitFlags
    and enState
    sta enManhandlaHitFlags
    beq .endCheckDamaged

; Any heads hit should now be marked as invincible
    ora enManhandlaInvince
    sta enManhandlaInvince

; reset stun timer
    lda #-32
    sta enManhandlaStun

; update hp
.updateHpLeft
    lda #EN_BOSS_MANHANDLA_HEAD_L
    and enManhandlaHitFlags
    beq .updateHpRight

    ldy #EN_DIR_L
    jsr En_BossManhandlaUpdateHp

.updateHpRight
    lda #EN_BOSS_MANHANDLA_HEAD_R
    and enManhandlaHitFlags
    beq .updateHpUp

    ldy #EN_DIR_R
    jsr En_BossManhandlaUpdateHp

.updateHpUp
    lda #EN_BOSS_MANHANDLA_HEAD_U
    and enManhandlaHitFlags
    beq .updateHpDown

    ldy #EN_DIR_U
    jsr En_BossManhandlaUpdateHp

.updateHpDown
    lda #EN_BOSS_MANHANDLA_HEAD_D
    and enManhandlaHitFlags
    beq .testHp

    ldy #EN_DIR_D
    jsr En_BossManhandlaUpdateHp

.testHp
    lda enState
    and #EN_BOSS_MANHANDLA_HEAD_MASK
    bne .endCheckDamaged
    jsr EnSysRoomKill
    jmp EnSys_KillEnemyB

.endCheckDamaged

; Check player hit
    lda enManhandlaStun,x
    bmi .endCheckHit
    bit CXPPMM
    bpl .endCheckHit
    lda #-8
    jsr UPDATE_PL_HEALTH
.endCheckHit

    lda enManhandlaStun
    cmp #1
    adc #0
    sta enManhandlaStun
    bne .skipResetInvince
    sta enManhandlaInvince
.skipResetInvince

; Movement Logic
    lda #SLOT_F0_EN_MOVE2
    sta BANK_SLOT

    lda #1
    sta enManhandlaLoopTemp ; Loop

.movement_loop

; calculate speed factor by counting the number of live heads
    ldy #0
    lda enState
    and #EN_BOSS_MANHANDLA_HEAD_MASK
.loop_bitcount
    lsr
    bcc .skip_count
    iny
.skip_count
    bne .loop_bitcount

    lda En_BossManhandla_Speed-1,y
    sec
    adc enManhandlaSpdFrac
    sta enManhandlaSpdFrac
    bcc .skipMove

; Move boss
    bit enState ;
    bvs .move ; EN_BOSS_MANHANDLA_END_BOUNCE

    lda enState
    and #3
    tax

    lda en0X
    cmp En_BossManhandla_BoardL,x
    beq .bounce
    cmp En_BossManhandla_BoardR,x
    beq .bounce

    lda enState
    lsr
    lsr
    and #3
    tax

    lda en0Y
    cmp En_BossManhandla_BoardU,x
    beq .bounce
    cmp En_BossManhandla_BoardD,x
    beq .bounce

; Try select new direction
    lda enManhandlaTimer
    bne .move

    ldx enNum
    jsr EnMove_Ord_SeekDir
    jsr Random
    lsr
    bcs .dirSet
    and #$07
    tay

.dirSet
    sty enDir

    lda Rand16
    and #$1F
    adc #$D8
    sta enManhandlaTimer
    bmi .move ; jmp

.bounce
    ldy enDir
    lda MoveDir_ReflectBounce,y
    sta enDir
    lda enState
    ora #EN_BOSS_MANHANDLA_END_BOUNCE
    sta enState

.move
    lda enManhandlaTimer
    cmp #1
    adc #0
    sta enManhandlaTimer

    lda enState,x
    and #~#EN_BOSS_MANHANDLA_END_BOUNCE
    sta enState,x

    ldx enNum
    jsr EnMoveDir
.skipMove
    dec enManhandlaLoopTemp
    bpl .movement_loop
    rts

; Y = side hit, as an EN_DIR_*
En_BossManhandlaUpdateHp: SUBROUTINE
    lda enHp,y
    clc
    adc HbDamage
    sta enHp,y
    bpl .rts
    lda En_BossManhandla_Masks,y
    and enState
    sta enState
.rts
    rts

En_BossManhandla_Speed:
    .byte #$80-1, #$60-1, #$40-1, #$20-1

En_BossManhandla_Masks:
    .byte #~#EN_BOSS_MANHANDLA_HEAD_L
    .byte #~#EN_BOSS_MANHANDLA_HEAD_R
    .byte #~#EN_BOSS_MANHANDLA_HEAD_U
    .byte #~#EN_BOSS_MANHANDLA_HEAD_D

En_BossManhandla_BoardL:
    .byte #EnBoardXL + 4, #EnBoardXL + 12, #EnBoardXL + 4, #EnBoardXL + 12

En_BossManhandla_BoardR:
    .byte #EnBoardXR - 4, #EnBoardXR - 4, #EnBoardXR - 12, #EnBoardXR - 12

En_BossManhandla_BoardU:
    .byte #EnBoardYU - 4, #EnBoardYU - 12, #EnBoardYU - 4, #EnBoardYU - 12

En_BossManhandla_BoardD:
    .byte #EnBoardYD + 4, #EnBoardYD + 4, #EnBoardYD + 12, #EnBoardYD + 12
