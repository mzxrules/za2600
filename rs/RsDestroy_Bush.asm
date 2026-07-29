;==============================================================================
; mzxrules 2026
;==============================================================================

Rs_EntDungBushBlocked:
Rs_EntCaveBushBlocked_P3428:
Rs_EntCaveBushBlocked_P402C:
Rs_EntCaveBushBlocked_P4C44:
Rs_EntCaveBushBlocked_P5820:
Rs_EntCaveBushBlocked_P6420:
Rs_EntCaveBushBlocked_P6438:
Rs_EntCaveBushBlocked_P6C18:

;==============================================================================
; RsDestroy_Bush
;----------
; Checks if a bush is destroyed by fire, and updates the room state if so.
; X = roomRS
;----------
; More information can be found in pf_destroy.py
;==============================================================================
RsDestroy_Bush: SUBROUTINE
    ldy roomId
    lda rWorldRoomFlags,y
    and #WRF_SV_DESTROY
    bne .check_place_stairs

    bit CXM0FB
    bvc .rts
    lda plState3
    and #PS_ACTIVE_ITEM2
    cmp #PLAYER_FIRE_FX
    bne .rts
    lda plItem2Time
    cmp #ITEM_ANIM_FIRE_BURNBUSH
    bne .rts

; opening destroyed
RsDestroy_OpenAndRunRsInit
    lda #SEQ_SOLVE_DUR
    sta SeqSolveCur

    ldy roomId
    lda rWorldRoomFlags,y
    ora #WRF_SV_DESTROY
    sta wWorldRoomFlags,y

; run RsInit
    lda #SLOT_F0_RS_INIT
    sta BANK_SLOT
    lda RsInitH,x
    pha
    lda RsInitL,x
    pha
;   jmp RsInit_Bush_PXXYY
.rts
    rts

.check_place_stairs
    lda roomFlags
    and #RF_EV_CLEAR
    beq .rts
    txa ; roomRS
    sec
    sbc #RS_ENT_DUNG_BUSH_BLOCKED - #POS_ID_BUSH_START
    tay
    jmp PlaceStairs
