'*********************************************
'*           const-game-card.bas             *
'*********************************************
'*                                           *
'*  consts related to card indexes and the   *
'*  like; not Intellivision system consts    *
'*  (see const-intv-card for those)          *
'*                                           *
'*********************************************

CONST CARD_NUM_CURSOR = 0
CONST CARD_NUM_LAND   = 1  'there are many but this is the first one
CONST CARD_NUM_LAND_2 = 17 'second block of land cards, because limit of 16 cards loaded at a time
CONST CARD_NUM_BUILD  = 18
CONST CARD_NUM_FORT = CARD_NUM_BUILD
CONST CARD_NUM_CROPS = CARD_NUM_BUILD + 2
CONST CARD_NUM_REBEL = CARD_NUM_BUILD + 6
CONST CARD_NUM_PT_BOAT = CARD_NUM_BUILD + 7
CONST CARD_NUM_FISHING_BOAT = CARD_NUM_BUILD + 8
CONST CARD_NUM_DESTROY_FISHING_BOAT_ANIM = CARD_NUM_BUILD + 9
CONST CARD_NUM_RAIN_CLOUD = CARD_NUM_DESTROY_FISHING_BOAT_ANIM + 5 '5 frames of 2 cards each (16-row sprites need an even card number)
CONST CARD_NUM_HURRICANE = CARD_NUM_RAIN_CLOUD + 10 '6 frames of 2 cards each
CONST CARD_NUM_DESTROY_BUILDING_ANIM = CARD_NUM_HURRICANE + 12 '6 frames of 1 card each
CONST CARD_NUM_MATERIALIZE_REBEL_ANIM = CARD_NUM_DESTROY_BUILDING_ANIM + 6 '4 frames of 1 card each (cards 60-63, the last ones); game only, so it shares card 60 with the title screen's CARD_NUM_TITLE_COLOR_BAR
CONST CARD_NUM_LAST_MATERIALIZE_REBEL_ANIM = CARD_NUM_MATERIALIZE_REBEL_ANIM + 3
CONST CARD_NUM_TITLE_COLOR_BAR = CARD_NUM_DESTROY_BUILDING_ANIM + 6 'title screen only; a GRAM copy of GROM card 164, so it can be a pastel color. init redefines this card for the game (see CARD_NUM_MATERIALIZE_REBEL_ANIM)

' for checking the card data optimally, greater half of a 16-bit word matching this means it's a fishing boat
CONST CARD_INDEX_FISHING_BOAT = 8 * $0100
CONST CARD_INDEX_PT_BOAT = 7 * $0100

CONST CARD_NUM_FIRST_BUILDING = CARD_NUM_BUILD
CONST CARD_NUM_FIRST_NON_FORT_BUILDING = CARD_NUM_FIRST_BUILDING + 1
CONST CARD_NUM_LAST_REAL_BUILDING = CARD_NUM_FIRST_NON_FORT_BUILDING + 5 ' "real" buildings, not rebels or boats, but including crops

CONST CARD_NUM_FIRST_LAND_OR_BUILDING = 1
CONST CARD_NUM_LAST_LAND_OR_BUILDING = CARD_NUM_BUILD + 6 ' everything you can build up to and incl. rebel