'*****************************************
'*        const-intv-sprite.bas          *
'*****************************************
'*                                       *
'* Intellivision system sprite constants *
'*                                       *
'*****************************************

CONST X_NO_INTERACT  = $0000
CONST X_INTERACT     = $0100
CONST X_VISIBLE      = $0200
CONST X_INVISIBLE    = $0000
CONST X_DOUBLE_SIZE  = $0400
CONST X_NORMAL_SIZE  = $0000

CONST Y_NORMAL_SCALE = $0100
CONST Y_HALF_SCALE   = $0000
CONST Y_DOUBLE_SCALE = $0200
CONST Y_QUAD_SCALE   = $0300
CONST Y_MIRROR_X     = $0400
CONST Y_MIRROR_Y     = $0800
CONST Y_16_ROWS      = $0080 '16-row sprite (uses 2 cards: the given even card on top, the next card below)

CONST A_BEHIND_BACKGROUND = $2000 'in a sprite's card (a) value: drawn behind the background's drawn pixels

CONST COL_HIT_BACKGROUND = $0100 'bit 8 of a sprite's collision register (COL0-COL7): touched something drawn in the background
