'*********************************************
'*            const-intv-card.bas            *
'*********************************************
'*                                           *
'* Intellivision system constants for cards  *
'*                                           *
'*********************************************

CONST CARD_BASELINE = $0800
CONST CARD_MULT = 8
CONST #NEGATE_CARDNUM_BITS = $F807 'every bit of a card except its card number (bits 3-10): color, GRAM bit, color stack bit
CONST #NEGATE_COLOR_BITS = $EFF8 'every bit of a card except its color (bits 0-2, and bit 12 for colors 8-15); ANDing with this makes it black
