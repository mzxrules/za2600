;==============================================================================
; mzxrules 2026
;==============================================================================
En_ItemStairwell: SUBROUTINE
    lda #SLOT_F0_SHOP
    sta BANK_SLOT

    lda #RF_EV_ITEM
    ora roomFlags
    sta roomFlags

    ldx cdItemType
    jsr HaveGiDel
    beq .become_item
    lda #EN_NONE
    sta enType
    rts

.become_item
    lda #EN_ITEM
    sta enType

    lda #EN_ITEM_TYPE_PERMANENT | #EN_ITEM_SET_EXPOS
    sta enState

    lda #$87
    sta cdItemExPos

    ldx enNum
    jmp EnItem