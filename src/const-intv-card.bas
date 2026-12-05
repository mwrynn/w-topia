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
CONST #CARDNUM_AND_GRAM_BITS = $0FF8 'a card's number (bits 3-10) and its GRAM bit (bit 11), to tell a GRAM card from the GROM card with the same number
CONST #NEGATE_COLOR_BITS = $EFF8 'every bit of a card except its color (bits 0-2, and bit 12 for colors 8-15); ANDing with this makes it black
