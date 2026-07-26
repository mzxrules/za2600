;==============================================================================
; mzxrules 2021
;==============================================================================

Cv_Del:
    ldx roomEX
    cpx #CV_END_LIST
    bcs .rts
    lda #EN_NPC_APPEAR
    sta enType
    lda CaveTypeH,x
    pha
    lda CaveTypeL,x
    pha
.rts
    rts

Cv_DoorRepair:
    lda #EN_NPC_DOOR_REPAIR
    ldy #NPC_SPR_MAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_Path1:
Cv_Path2:
Cv_Path3:
Cv_Path4:
    lda #EN_NPC_PATH
    ldy #NPC_SPR_MAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_Sword1:
Cv_Sword2:
Cv_Sword3:
Cv_Note:
    lda #EN_NPC_GIVE_ONE
    ldy #NPC_SPR_MAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_Rupees100:
Cv_Rupees30:
Cv_Rupees10:
    lda #EN_NPC_GIVE_ONE
    ldy #NPC_SPR_MONSTER | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_MoneyGame:
    lda #EN_NPC_GAME
    ldy #NPC_SPR_MAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_Shop1:
Cv_Shop2:
Cv_Shop3:
Cv_Shop4:
    lda #EN_NPC_SHOP
    ldy #NPC_SPR_SHOP | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_Potion:
    lda #EN_NPC_SHOP
    ldy #NPC_SPR_WOMAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Rs_TakeHeartRupee:
    lda #EN_NPC_APPEAR
    sta enType
    lda #CV_TAKE_HEART_RUPEE
    sta roomEX
    lda #RS_NONE
    sta roomRS
Cv_TakeHeartRupee:
Cv_GiveHeartPotion:
    lda #EN_NPC_SHOP2
    ldy #NPC_SPR_MAN | #NPC_CAVE
    bne .Cv_SetNpcTypeAndState ; jmp

Cv_MesgHintGrave:
Cv_MesgHintLostWoods:
Cv_MesgHintLostHills:
Cv_MesgHintTreeAtDeadEnd:
    lda #EN_NPC
    ldy #NPC_SPR_WOMAN | #NPC_CAVE

.Cv_SetNpcTypeAndState
    sta npcType
    sty enState
    rts

Rs_Npc:
    lda #EN_NPC_APPEAR
    sta enType
    lda #EN_NPC
    sta npcType
    lda #RS_NONE
    sta roomRS
    rts

Rs_EntCaveWallLeft: SUBROUTINE
    ldx #$14
    lda #$3C
    ldy #$38
    bne RS_TRY_ENTER_CAVE ; jmp

Rs_EntCaveWallRight:
    ldx #$6C
    lda #$3C
    ldy #$38
    bne RS_TRY_ENTER_CAVE ; jmp

Rs_EntCaveWallCenter:
    ldx #$40
    lda #$3C
    ldy #$38
    bne RS_TRY_ENTER_CAVE ; jmp

Rs_EntCaveWall_P2820:
    ldx #$28
    lda #$24
    ldy #$20
    bne RS_TRY_ENTER_CAVE ; jmp

Rs_EntCaveWall_P4820:
    ldx #$48
    lda #$24
    ldy #$20
    bne RS_TRY_ENTER_CAVE ; jmp

Rs_EntCaveMidSecretNorth:
    lda plState
    and #PS_GLIDE
    bne .rts

    ldy plY
    cpy #48
    bcc Rs_EntCaveMid
    lda plX
    sbc #$3C
    cmp #$44+1 - #$3C
    bcs .rts
    bit CXP0FB
    bpl .rts
    lda plDir
    cmp #PL_DIR_U
    bne .rts
    iny
    sty plY
    lda plState
    ora #[#PS_GLIDE | #PS_LOCK_ALL]
    sta plState
    lda #SEQ_SOLVE_DUR
    sta SeqSolveCur
.rts
    rts

Rs_EntCaveMid:
    ldx #$40
    lda #$28
    ldy #$20

;==============================================================================
; RS_TRY_ENTER_CAVE
;----------
; Tests if player position would enter a cave
;----------
; X = check X and worldSX
; A = check y
; Y = worldSY
;==============================================================================
RS_TRY_ENTER_CAVE:
    cpx plX
    bne .rts
    cmp plY
    bne .rts

    lda #HALT_TYPE_EXIT_TO_CAVE
    jmp EXIT_TO_SUBWORLD

Rs_Cave:
    lda roomFlags
    ora #RF_NO_ENCLEAR
    sta roomFlags
    and #RF_EV_LOADED
    beq .skip_initcave
    jmp Cv_Del
.skip_initcave

    lda #$30
    cmp plY
    bpl .skip_cave_SetPos
    sta plY
.skip_cave_SetPos

    lda plY
    cmp #$08
    bne .rts
    lda #MS_PLAY_THEME_L
    jmp RETURN_WORLD

;==============================================================================
; RsSelectEnSlotByPri
;----------
; Selects a slot to insert an entity into based on entity priority.
; It is assumed that the slot will be used for an entity that must be created.
; X - Returns enNum slot to overwrite
; Y - Untouched
;==============================================================================
RsSelectEnSlotByPri: SUBROUTINE
; Priority ranges from 0 to 3, with 3 being highest/most protected.
; 0 - EN_NONE (slot always free)
; 1 - EN_ITEM when an rng drop
; 2 - Most entities
; 3 - EN_STAIRS, EN_ITEM when a perm drop. It is assumed only two can exist.
;
; When slot priority is 0, that slot is selected. slot0 must wins 0 tie.
; When slot priority is 3, the other slot is selected. a tie is invalid.

; pre-load result
    ldx #0

; check slot0
    lda enType
    beq .select_slot0   ; Slot0 Pri = 0
    cmp #EN_ID_NPC_PRI2
    bcs .slot0_is_pri2  ; Slot0 Pri = 2
; is EN_ITEM or EN_STAIRS
    bit enState
    bvs .select_slot1   ; Slot0 Pri = 3
;   bvc .slot0_is_pri1  ; Slot0 Pri = 1

; check slot1
; Since slot0 priority can only be 1 or 2, all 4 cases are solved trivially:
;
; slot1 priority 0: 0 <= 1 to 2, select slot1
; slot1 priority 1: 1 <= 1 to 2, select slot1
; slot1 priority 2: 2 >= 1 to 2, select slot0
; slot1 priority 3: 3 >  1 to 2, select slot0

.slot0_is_pri1
.slot0_is_pri2
    lda enType+1
    beq .select_slot1 ; Slot1 Pri = 0
    cmp #EN_ID_NPC_PRI2
    bcs .select_slot0 ; Slot1 Pri = 2
    bit enState+1
    bvs .select_slot0 ; Slot1 Pri = 3
;   bvc .select_slot1 ; Slot1 Pri = 1

.select_slot1
    inx
.select_slot0
    rts

;==============================================================================
; RsCheckItemAppear
;----------
; Checks if the requirements to spawn the room's item have been met
; Note: roomENCount is checked outside to save cycles on critical path
;----------
; RoomItem      = Item to Spawn
; RoomItemExPos = Item ExPos. See EnItem for more info
;==============================================================================
RsCheckItemAppear: SUBROUTINE
    lda rRoomItem
    beq .rts ; No Item

    lda roomId
    and #$7F
    tax
    lda rWorldRoomFlags,x
    bmi .rts ; #WRF_SV_ITEM_GET

    lda roomFlags
    and #RF_EV_ITEM
    bne .rts

;==============================================================================
; RsSpawnPermItem
;----------
; Spawns a permanently collectable item
;----------
; RoomItem      = Item to Spawn
; RoomItemExPos = Item ExPos. See EnItem for more info
;==============================================================================
RsSpawnPermItem: ; SUBROUTINE
    jsr RsSelectEnSlotByPri

.set_item_slot
    lda #EN_ITEM
    sta enType,x
    lda #EN_ITEM_TYPE_PERMANENT | #EN_ITEM_SET_EXPOS
    sta enState,x
    lda #RF_EV_ITEM
    ora roomFlags
    sta roomFlags

    lda rRoomItem
    sta cdItemType,x
    lda rRoomItemExPos
    sta cdItemExPos,x
.rts
    rts

Rs_Item: SUBROUTINE
    lda roomEX
    ldx #$00
    beq RsSetItemAndPos ; jmp

Rs_ItemKey_Center: ; SUBROUTINE
    ldx #$00
    lda #GI_KEY
    bne RsSetItemAndPos ; jmp

Rs_ItemMap:
Rs_ItemCompass:
Rs_ItemKey:
Rs_ItemBomb:
Rs_ItemRupee5:
    ldx roomRS
    lda RsSetItem_LUT-#RS_ITEM_MAP,x
    ldx roomEX

RsSetItemAndPos
    sta wRoomItem
    stx wRoomItemExPos
    rts

RsSetItem_LUT:
    .byte #GI_MAP
    .byte #GI_COMPASS
    .byte #GI_KEY
    .byte #GI_BOMB
    .byte #GI_RUPEE5

Rs_StairsBlockCompass_P402C:
Rs_StairsBlockKey_P402C:
Rs_StairsBlockBomb_P402C:
Rs_StairsBlockRupee5_P402C:
    ldx roomRS
    lda RsSetItem_LUT+1-#RS_STAIRS_BLOCK_COMPASS_P402C,x
    ldx #RS_STAIRS_BLOCK_P402C
    stx roomRS
    ldx #$4A
    bne RsSetItemAndPos ; jmp

Rs_StairsBlockCompass_P6C2C:
Rs_StairsBlockKey_P6C2C:
Rs_StairsBlockBomb_P6C2C:
Rs_StairsBlockRupee5_P6C2C:
    ldx roomRS
    lda RsSetItem_LUT+1-#RS_STAIRS_BLOCK_COMPASS_P6C2C,x
    ldx #RS_STAIRS_BLOCK_P6C2C
    stx roomRS
    ldx #0
    beq RsSetItemAndPos ; jmp

Rs_StairsEastCenterKey:
Rs_StairsEastCenterBomb:
Rs_StairsEastCenterRupee5:
; In theory it should be safe to miss one update cycle of script,
; as player shouldn't be able to trigger the loading zone
    ldx roomRS
    lda RsSetItem_LUT+2-#RS_STAIRS_EAST_CENTER_KEY,x
    ldx #RS_STAIRS_EAST
    stx roomRS
    ldx #0
    beq RsSetItemAndPos ; jmp

Rs_EntDungBush: SUBROUTINE
    ldx #EN_STAIRS_DISPLAY_ONLY
    ldy #STAIR_POS_P401C
    jsr PlaceStairs

    ldx #$40
    ldy #$1C
    cpx plX
    bne .rts
    cpy plY
    bne .rts

    ldx #$48
    lda #HALT_TYPE_EXIT_TO_STAIRS
    jmp EXIT_TO_SUBWORLD

Rs_ExitDung: ; SUBROUTINE
    bit roomFlags
    bmi .rts ; #RF_EV_LOAD
    lda plY
    cmp #BoardYD
    bne .rts
Rs_ExitDung2:
    lda #MS_PLAY_THEME_L
    jmp RETURN_WORLD

STAIR_POS_P402C = 0
STAIR_POS_P1834 = 1
STAIR_POS_P7448 = 2
STAIR_POS_P2828 = 3
STAIR_POS_P401C = 4
STAIR_POS_P5034 = 5

; Y = Stair Position LUT index
PlaceStairs: ; SUBROUTINE
    ldx #EN_STAIRS_HIDE_IF_OBSCURED
; X = Stair Type
PlaceStairs_Type:
    lda #EN_STAIRS
    cmp enType
    beq .rts
    cmp enType+1
    beq .rts

    txa
    pha ; type

    jsr RsSelectEnSlotByPri

.entity_index_set
    lda #EN_STAIRS
    sta enType,x
    lda #NPC_HIGH_PRIORITY
    sta enState,x

    sty cdStairPos,x
    lda #$80
    sta en0Y,x
    pla ; type
    sta cdStairType,x
.rts
    rts

Rs_StairsBlockPath: ; SUBROUTINE
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    ldy #STAIR_POS_P1834
    bpl PlaceStairs ; jmp

Rs_StairsBlock_P403C: ; SUBROUTINE
Rs_Stairs: ;SUBROUTINE
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    ldy #STAIR_POS_P402C
    bpl PlaceStairs ; jmp

Rs_StairsArmos:
    lda enType
    cmp #EN_ARMOS
    bne .rts
    lda enState
    bpl .rts ; !#EN_ARMOS_STATE_UNFROZEN
.place_stairs
    ldy #STAIR_POS_P5034
    bpl PlaceStairs ; jmp

Rs_StairsBlock_P402C:
Rs_StairsBlockArrow:
Rs_StairsBlock_P6C2C:
Rs_StairsBlock_P1C2C: ; SUBROUTINE
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    ldy #STAIR_POS_P7448
    bpl PlaceStairs ; jmp

Rs_StairsBlockSpiralKey:
    ldx #$DE
    lda #GI_KEY
    jsr RsSetItemAndPos
    lda #RS_STAIRS_BLOCK_SPIRAL
    sta roomRS
Rs_StairsBlockSpiral: ; SUBROUTINE
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    ldy #STAIR_POS_P2828
    bpl PlaceStairs ; jmp

Rs_StairsEast: ; SUBROUTINE
    lda rHaltType
    cmp #HALT_TYPE_RSCR_EAST
    bne .rts
    lda #BoardXR+1
    sta plX
    sta plXL

    lda #HALT_TYPE_EXIT_TO_STAIRS
    jmp EXIT_TO_SUBWORLD

Rs_EntCaveWallCenterBlocked: SUBROUTINE
    SET_WALL_DESTROY_XY 40, 38
Rs_EntCaveWallLeftBlocked:
    SET_WALL_DESTROY_XY 14, 38
Rs_EntCaveWallRightBlocked:
    SET_WALL_DESTROY_XY 6C, 38
Rs_EntCaveWallBlocked_P2820:
    SET_WALL_DESTROY_XY 28, 20
Rs_EntCaveWallBlocked_P4820:
    SET_WALL_DESTROY_XY 48, 20

;==============================================================================
; Rs_EntCaveWallBlocked
;----------
; Tests if a wall was destroyed by a bomb.
;----------
; Room scripts that call SET_WALL_DESTROY_XY push a RsInit_Wall_PXXYY
; pointer onto the stack, then jumps here. If the check passes, the
; RsInit_Wall routine is called, destroying the wall on the playfield
;==============================================================================
Rs_EntCaveWallBlocked
    bit CXM0FB
    bvc .skip_rts
    lda plState2
    and #PS_ACTIVE_ITEM
    cmp #PLAYER_BOMB
    bne .skip_rts
    ldy plItemTimer
    cpy #ITEM_ANIM_BOMB_BREAKWALL
    bmi .skip_rts
; opening destroyed
    lda #SEQ_SOLVE_DUR
    sta SeqSolveCur
    ldy roomId
    lda rWorldRoomFlags,y
    ora #WRF_SV_DESTROY
    sta wWorldRoomFlags,y
    rts ; jmp RsInit_Wall
.skip_rts
    pla
    pla
.rts
    rts

; Read Rs_EntCaveBushBlocked
Rs_EntDungBushBlocked: SUBROUTINE ; $40, $1C
    SET_BUSH_DESTROY_XY 40, 1C
Rs_EntCaveBushBlocked_P3428:
    SET_BUSH_DESTROY_XY 34, 28
Rs_EntCaveBushBlocked_P402C:
    SET_BUSH_DESTROY_XY 40, 2C
Rs_EntCaveBushBlocked_P4C3C:
    SET_BUSH_DESTROY_XY 4C, 3C
Rs_EntCaveBushBlocked_P5820:
    SET_BUSH_DESTROY_XY 58, 20
Rs_EntCaveBushBlocked_P6420:
    SET_BUSH_DESTROY_XY 64, 20
Rs_EntCaveBushBlocked_P6438:
    SET_BUSH_DESTROY_XY 64, 38
Rs_EntCaveBushBlocked_P6C18:
    SET_BUSH_DESTROY_XY 6C, 18

;==============================================================================
; Rs_EntCaveBushBlocked
;----------
; Tests if a bush was destroyed by fire.
;----------
; Room scripts that call SET_BUSH_DESTROY_XY push a RsInit_Bush_PXXYY
; pointer onto the stack, then jump here. If the check passes, the
; RsInit_Bush routine is called, which removes the bush from the playfield.
;==============================================================================
Rs_EntCaveBushBlocked
    ldy roomId
    lda rWorldRoomFlags,y
    and #WRF_SV_DESTROY
    bne Rs_EntCaveBushStairs

    bit CXM0FB
    bvc .skip_rts
    lda plState3
    and #PS_ACTIVE_ITEM2
    cmp #PLAYER_FIRE_FX
    bne .skip_rts
    lda plItem2Time
    cmp #ITEM_ANIM_FIRE_BURNBUSH
    bcc .skip_rts

; opening destroyed
    lda #SEQ_SOLVE_DUR
    sta SeqSolveCur
    ldy roomId
    lda rWorldRoomFlags,y
    ora #WRF_SV_DESTROY
    sta wWorldRoomFlags,y
    rts ; jmp RsInit_Bush_PXXYY
.skip_rts
    pla
    pla
.rts
    rts

Rs_EntCaveBushStairs:
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    lda roomRS
    sec
    sbc #RS_ENT_DUNG_BUSH_BLOCKED - (StairBushPosX - StairPosX)
    tay
    jmp PlaceStairs

Rs_StairwellItem: SUBROUTINE
    lda #RS_STAIRWELL
    sta roomRS

    lda #EN_ITEM_STAIRWELL
    sta enType

    lda rSubRoomIdR
    and #$7F
    sta cdItemType

Rs_Stairwell: SUBROUTINE
    lda plY
    cmp #$48
    beq .leave_stairwell

; Check if the player is in the item chamber, and clamp Y pos
    cmp #$30
    ; $24 to $5C
    bcc .rts

    lda plX
    cmp #$24
    bcc .rts
    cmp #$5C+1
    bcs .rts
    lda #$30
    sta plY
.rts
    rts

.leave_stairwell
    lda rSubRoomIdL
    ldx plX
    cpx #$40
    bcc .leave_stairwell_setroom
    lda rSubRoomIdR

.leave_stairwell_setroom
    sta roomIdNext
    lda #HALT_TYPE_RSCR_STAIRS
    sta wHaltType
    lda #RF_EV_LOAD
    ora roomFlags
    sta roomFlags
    rts

Rs_EntCaveLake: SUBROUTINE
    ldy roomId
    lda rWorldRoomFlags,y
    and #WRF_SV_DESTROY
    bne .animate

; extra safety check
    lda roomFlags
    and #RF_EV_LOAD
    bne .rts

    lda plState2
    and #PS_ACTIVE_ITEM
    cmp #PLAYER_FLUTE
    bne .rts
    lda plItemTimer
    bpl .rts

; reveal dungeon
    lda plState
    ora #PS_LOCK_ALL
    sta plState

    lda #-$40
    sta roomTimer

    lda #$80
    sta m0Y

    ldy roomId
    lda rWorldRoomFlags,y
    ora #WRF_SV_DESTROY
    sta wWorldRoomFlags,y

    lda plState3
    and #PS_ACTIVE_ITEM2
    cmp #PLAYER_FLUTE_FX
    bne .rts
    lda #0
    sta plItem2Time
.rts
    rts

.animate
    lda #-8
    sta plItemTimer

    lda roomTimer
    beq .endAnimate

    ; negate
    eor #$FF
    sec
    adc #0

    tax ;temp
    lsr
    lsr
    lsr
    tay
    lda .LEVEL_7_PF2,y
    sta wPF2Room+7,y
    txa
    and #7
    eor #5
    bne .rts

    lda #SFX_QUAKE
    sta SfxFlags
    rts

.endAnimate
    lda plState
    and #~PS_LOCK_ALL
    sta plState

    lda #SEQ_SOLVE_DUR
    sta SeqSolveCur

    lda #RS_ENT_CAVE_MID
    sta roomRS
    rts

.LEVEL_7_PF2:
    .byte $68 ; |...X.XX.| mirrored
    .byte $74 ; |..X.XXX.| mirrored
    .byte $7E ; |.XXXXXX.| mirrored
    .byte $EE ; |.XXX.XXX| mirrored
    .byte $C6 ; |.XX...XX| mirrored
    .byte $92 ; |.X..X..X| mirrored
    .byte $C6 ; |.XX...XX| mirrored
    .byte $FC ; |..XXXXXX| mirrored