#!/usr/bin/env python3
from func_common import ToSnakeCase

# pf_destroy.py's primary purpose is to create the scripts that handle the
# two destructible overworld objects: bombable walls and burnable bushes.
# It automates setting up the room in one of two states:
# - The Blocked state where the object is alive
# - The Opened state where the object is destroyed.

# Doing this requires modifying room sprite pixels and positioning the ball
# sprite (both for graphics and hit detection), which in turn requires a bit
# of complex math to toggle off the correct playfield sprite bits

# To solve this, pf_destroy.py creates RsInit_*_Blocked and RsInit_*_Opened
# scripts for all walls and bushes, labels which can then be referenced in
# ptr.py

# While most RoomScripts will use the RsInit_*_Blocked script to initialize
# the room state, the room scripts handling the normally open cave openings
# will use the RsInit_Wall_Opened script to carve out the opening, which
# saves on having to make specific room sprites for wall openings

# Walls have a uniform size of 2x3 room sprite pixels
# Bushes are similarly 2x2 room sprite pixels

# Block PFRoom sprite is at offset (Y - 8) / 4
# PF1L is $04-$1C inclusive, msb is leftmost
# PF2  is $24-$5C inclusive, msb is rightmost
# PF1R is $64-$7C inclusive, mirror of PF1L

ROOM_PX_HEIGHT = 20
PF_OFF_LUT = {
    "PF1RoomL" : ROOM_PX_HEIGHT * 0,
    "PF2Room"  : ROOM_PX_HEIGHT * 1,
    "PF1RoomR" : ROOM_PX_HEIGHT * 2,
}

DESTROY_LOCATIONS = {}
POSITION_LUT = {
    (0x00,0x80) : "POS_ID_P0080"
}

# !HACK
POS_ID_BUSH_START_CONST = "POS_ID_BUSH_START = 1"

# x, y, blockedRs, openedRs

# The location data is used to create RsInit scripts for the open and blocked
# room states.
# (x, y) sets the room position of the bush or wall object
# blockedRs sets the initial RoomScript associated to that position.
#   When not 'None', it also creates an alias RsInit_* that maps to an
#   equivalent RsInit_*_PXXYY label
# openedRs sets an optional RoomScript that is swapped to on #WRF_SV_DESTROY
#   When not 'None', it also creates an alias RsInit_* that maps to an
#   equivalent RsInit_*_PXXYY label

bush_locations = [
    (0x40,0x1C, "Rs_EntDungBushBlocked", "Rs_EntDungBush"),
    (0x34,0x28, "Rs_EntCaveBushBlocked_P3428", None),
    (0x40,0x2C, "Rs_EntCaveBushBlocked_P402C", None),
    (0x4C,0x44, "Rs_EntCaveBushBlocked_P4C44", None),
    (0x58,0x20, "Rs_EntCaveBushBlocked_P5820", None),
    (0x64,0x20, "Rs_EntCaveBushBlocked_P6420", None),
    (0x64,0x38, "Rs_EntCaveBushBlocked_P6438", None),
    (0x6C,0x18, "Rs_EntCaveBushBlocked_P6C18", None),
]

wall_locations = [
    (0x14,0x38, "Rs_EntCaveWallLeftBlocked",    "Rs_EntCaveWallLeft"),
    (0x40,0x38, "Rs_EntCaveWallCenterBlocked",  "Rs_EntCaveWallCenter"),
    (0x6C,0x38, "Rs_EntCaveWallRightBlocked",   "Rs_EntCaveWallRight"),
    (0x28,0x20, "Rs_EntCaveWallBlocked_P2820",  "Rs_EntCaveWall_P2820"),
    (0x48,0x20, "Rs_EntCaveWallBlocked_P4820",  "Rs_EntCaveWall_P4820"),
]

stair_locations = [
    (0x40,0x2C),
    (0x18,0x34),
    (0x74,0x48),
    (0x28,0x28),
    (0x40,0x1C),
    (0x50,0x34)
]


def rs_to_rsinit(label:str):
    if label.startswith('Rs'):
        return f'RsInit{label[2:]}'

def get_pf_y_off(worldY):
    return (worldY // 4 - 2)

def get_pf_x(worldX):
    pf1L_mask_pattern = [
        0xC0, 0x60, 0x30, 0x18,
        0x0C, 0x06, 0x03,
    ]
    pf2_mask_pattern = [
        0x00000003, 0x06, 0x0C,
        0x18, 0x30, 0x60, 0xC0,

        0x80, #$40

        # PF2 right
        0xC0, 0x60, 0x30, 0x18,
        0x0C, 0x06, 0x03,
    ]
    pf1R_mask_pattern = [
        0x00000003, 0x06, 0x0C,
        0x18, 0x30, 0x60, 0xC0
    ]
    if (0x04 <= worldX <= 0x1C):
        return ("PF1RoomL", pf1L_mask_pattern[(worldX-0x04)//4])
    elif (0x24 <= worldX <= 0x5C):
        return ("PF2Room", pf2_mask_pattern[(worldX-0x24)//4])
    elif (0x64 <= worldX <= 0x7C):
        return ("PF1RoomR", pf1R_mask_pattern[(worldX-0x64)//4])
    return None

def get_ball_postXY(worldX, worldY):
    if ((0x24 <= worldX < 0x40) or (0x40 < worldX <= 0x5C)):
        return ((2 * 0x40 - worldX), worldY)
    return (0,0x80)

def can_be_predestroyed(worldX, worldY):
    if ((0x24 <= worldX < 0x40) or (0x40 < worldX <= 0x5C)):
        return False
    return True

def generate_pf_destroy(x, y, depth = 3):
    pfy = get_pf_y_off(y)
    pfVar, mask = get_pf_x(x)

    destroy_asm = ""
    for i in range(depth-1, 0-1, -1):
        destroy_asm += \
f'''PF_Destroy_P{x:02X}{y:02X}_{i+1}:
    lda r{pfVar} + {pfy+i}
    and #~${mask:02X}
    sta w{pfVar} + {pfy+i}
'''
    destroy_asm += '    rts\n\n'
    return destroy_asm

def set_destroy_location(x, y, depth):
    DESTROY_LOCATIONS.setdefault((x,y), 0)
    if DESTROY_LOCATIONS[(x,y)] < depth:
        DESTROY_LOCATIONS[(x,y)] = depth

def set_ball_position(x,y):
    add_pos_to_lut(x,y)
    add_pos_to_lut(*get_ball_postXY(x,y))

def add_pos_to_lut(x,y):
    POSITION_LUT.setdefault((x,y), f"POS_ID_P{x:02X}{y:02X}")

def generate_ball_pos(x, y):
    return f'''
    ldy #{POSITION_LUT[(x,y)]}
'''.lstrip('\n')

def generate_roomRS_swap(openedRS):
    if openedRS is not None:
        return f'''
    ldx #{ToSnakeCase(openedRS)}
    stx roomRS
'''.lstrip('\n')
    return ""

def generate_rsinit_bush_cave(v):
    x, y, blockedRS, openedRS = v
    return generate_opening(x, y, 2, False, blockedRS, openedRS, 'RsInit_Bush')

def generate_rsinit_wall_cave(v):
    x, y, blockedRS, openedRS = v
    preDestroy = can_be_predestroyed(x, y)
    return generate_opening(x, y, 3, preDestroy, blockedRS, openedRS, 'RsInit_Wall')


def generate_opening(x, y, depth, preDestroy, blockedRS, openedRS, label):
    plabel = f'P{x:02X}{y:02X}'
    output = f'''
{label}_{plabel}: SUBROUTINE
'''.lstrip('\n')
    if blockedRS is not None:
        output += f'''
{rs_to_rsinit(blockedRS)} ; External Ref
'''.lstrip('\n')
    # Ball initial position
    ax = x
    ay = y
    # Ball final position
    bx, by = get_ball_postXY(x, y)

    destroy_label = f'PF_Destroy_P{x:02X}{y:02X}_{depth}'
    setball_label = f'PF_SetBallWall' if depth != 2 else f'PF_SetBallPos'

##############################################
    if preDestroy:
##############################################
        output += ' ; preDestroy\n'
        output += generate_ball_pos(ax, ay)
        output += f'''
    jsr PF_Check_WRF_SV_DESTROY
    beq {label}_Blocked_{plabel}
'''.lstrip('\n')
        if openedRS is not None:
            output += f'''
{rs_to_rsinit(openedRS)}: ; External Ref
'''.lstrip('\n')
        output += f'''

{label}_Opened_{plabel}
'''.lstrip('\n')
        output += generate_ball_pos(bx, by)
        output += generate_roomRS_swap(openedRS)
        output += f'''
{label}_Blocked_{plabel}:
    jsr {setball_label}
    jmp {destroy_label}

'''.lstrip('\n')

##############################################
    else: # no preDestroy
##############################################
        output += ' ; No preDestroy\n'
        output += generate_ball_pos(ax, ay)
        output += f'''
    jsr PF_Check_WRF_SV_DESTROY
    beq {label}_Blocked_{plabel}
'''.lstrip('\n')
        if openedRS is not None:
            output += f'''
{rs_to_rsinit(openedRS)}
'''.lstrip('\n')
        output += f'''
{label}_Opened_{plabel}
'''.lstrip('\n')
        output += generate_ball_pos(bx, by)
        output += generate_roomRS_swap(openedRS)
        output += f'''
    jsr {destroy_label}
{label}_Blocked_{plabel}:
    jmp {setball_label}

'''.lstrip('\n')

##############################################
    return output

def generate_position_lut():
    output = f"{POS_ID_BUSH_START_CONST}\n"
    for i, (k, v) in enumerate(POSITION_LUT.items()):
        output += f'''
{v} = {i}
'''.lstrip('\n')
    output += "\n"
    #create ball pos lut
    output += f'''
PF_POSX_LUT:
'''.lstrip('\n')
    for x, y in POSITION_LUT:
        output += f"    .byte #${x:02X}\n"

    output += f'''
PF_POSY_LUT:
'''.lstrip('\n')
    for x, y in POSITION_LUT:
        output += f"    .byte #${y:02X}\n"
    output += "\n"
    return output

def main_func():
    # bush locations must be added in order to pos lut
    for x,y,_,_ in bush_locations:
        add_pos_to_lut(x, y)

    for x,y,_,_ in bush_locations:
        set_destroy_location(x,y, 2)
        set_ball_position(x,y)

    for x,y,_,_ in wall_locations:
        set_destroy_location(x,y, 3)
        set_ball_position(x,y)

    for x,y in stair_locations:
        add_pos_to_lut(x, y)

    output = ""
    for k, depth in DESTROY_LOCATIONS.items():
        x, y = k
        output += generate_pf_destroy(x,y, depth)


# create subroutine for extracting flag
    pf_subroutine = f'''
PF_Check_WRF_SV_DESTROY: SUBROUTINE
    ldx roomId
    lda rWorldRoomFlags,x
    and #WRF_SV_DESTROY
    rts

PF_SetBallWall: SUBROUTINE
    lda #11
    sta wBLH
; y = position lut index
PF_SetBallPos: SUBROUTINE
    lda PF_POSX_LUT,y
    sta blX
    lda PF_POSY_LUT,y
    sta blY
    rts

'''.lstrip('\n')

    output += pf_subroutine

    for v in bush_locations:
        output += generate_rsinit_bush_cave(v)

    for v in wall_locations:
        output += generate_rsinit_wall_cave(v)

    with open(f'gen/pf_destroy.asm', "w") as file:
        file.write(output)

    with open(f'gen/pf_pos_lut.asm', "w") as file:
        file.write(generate_position_lut())

main_func()