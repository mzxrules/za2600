;==============================================================================
; mzxrules 2024
;==============================================================================
HtTask_AnimEast: SUBROUTINE
    jsr Halt_TaskStall_OVERSCAN
    lda #SLOT_RW_F0_ROOMSCROLL
    sta BANK_SLOT_RAM

    dec roomTimer
    bne .continue
    jmp Halt_TaskNext

.continue
    ldx #1
    lda rOSFrameState
    bmi .skip ; #OS_FRAME_VBLANK
    dex ; 0
.skip
    lda RSCR_EW_IndexEnd,x
    sta roomScrollTemp
    ldy RSCR_EW_IndexStart,x

.loop
    jmp RoomScroll_Left
RoomScroll_Left_rts
    dey
    cpy roomScrollTemp
    bne .loop

    lda roomTimer
    cmp #32
    beq HtTask_AnimEastWestColor
    rts

HtTask_AnimWest: SUBROUTINE
    jsr Halt_TaskStall_OVERSCAN
    lda #SLOT_RW_F0_ROOMSCROLL
    sta BANK_SLOT_RAM

    dec roomTimer
    bne .continue
    jmp Halt_TaskNext

.continue
    ldx #1
    lda rOSFrameState
    bmi .skip ; #OS_FRAME_VBLANK
    dex ; 0
.skip
    lda RSCR_EW_IndexEnd,x
    sta roomScrollTemp
    ldy RSCR_EW_IndexStart,x

.loop
    jmp RoomScroll_Right
RoomScroll_Right_rts
    dey
    cpy roomScrollTemp
    bne .loop

    lda roomTimer
    cmp #32
    beq HtTask_AnimEastWestColor
    rts

HtTask_AnimEastWestColor: SUBROUTINE
    ldy #[#ROOM_PX_HEIGHT/2]-1
.loop_color
    lda rCOLUPF_B,y
    sta wCOLUPF_A,y
    lda rCOLUBK_B,y
    sta wCOLUBK_A,y

    lda rCOLUPF_B+10,y
    sta wCOLUPF_A+10,y
    lda rCOLUBK_B+10,y
    sta wCOLUBK_A+10,y

    dey
    bpl .loop_color
    rts

RSCR_EW_IndexStart
    .byte #ROOM_PX_HEIGHT-1, #[#ROOM_PX_HEIGHT/2]-1
RSCR_EW_IndexEnd
    .byte #[#ROOM_PX_HEIGHT/2]-1, #0-1