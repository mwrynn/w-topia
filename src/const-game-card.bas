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
CONST CARD_NUM_LAND   = 1  'the land cards: each map loads just the land kinds it uses into them (see load_map in map.bas)
CONST CARD_NUM_N_LAND = 18 'the most land kinds a map can use; keep it even, so CARD_NUM_WEATHER is too
CONST CARD_NUM_BUILD  = CARD_NUM_LAND + CARD_NUM_N_LAND
CONST CARD_NUM_FORT = CARD_NUM_BUILD
CONST CARD_NUM_FACTORY = CARD_NUM_BUILD + 1
CONST CARD_NUM_CROPS = CARD_NUM_BUILD + 2
CONST CARD_NUM_SCHOOL = CARD_NUM_BUILD + 3
CONST CARD_NUM_HOSPITAL = CARD_NUM_BUILD + 4
CONST CARD_NUM_HOUSE = CARD_NUM_BUILD + 5
CONST CARD_NUM_REBEL = CARD_NUM_BUILD + 6
CONST CARD_NUM_PT_BOAT = CARD_NUM_BUILD + 7
CONST CARD_NUM_FISHING_BOAT = CARD_NUM_BUILD + 8
CONST CARD_NUM_WEATHER = CARD_NUM_BUILD + 9 '2 cards for each weather slot (16-row sprites need an even card number), loaded with its current frame as it animates (see load_weather_cards)
CONST CARD_NUM_DESTROY_FISHING_BOAT_ANIM = CARD_NUM_WEATHER + 4 '5 frames
CONST CARD_NUM_DESTROY_BUILDING_ANIM = CARD_NUM_DESTROY_FISHING_BOAT_ANIM + 5 '6 frames of 1 card each
CONST CARD_NUM_MATERIALIZE_REBEL_ANIM = CARD_NUM_DESTROY_BUILDING_ANIM + 6 '4 frames of 1 card each
CONST CARD_NUM_LAST_MATERIALIZE_REBEL_ANIM = CARD_NUM_MATERIALIZE_REBEL_ANIM + 3
CONST CARD_NUM_DIGITS = CARD_NUM_LAST_MATERIALIZE_REBEL_ANIM + 1 '10 cards, GRAM copies of the GROM digits 0-9, for numbers in colors 8-15 (see status-bar.bas)
CONST CARD_NUM_FISH = CARD_NUM_DIGITS + 10 '4 frames, for the schools of fish (see sea.bas)
CONST CARD_NUM_PIRATE = CARD_NUM_FISH + 4 'the pirate ship (a sinking pirate uses CARD_NUM_DESTROY_FISHING_BOAT_ANIM)
'upgraded buildings (FEATURE_BUILDING_UPGRADES), in the last 2 cards: they're not next to the other buildings' cards, so
'the checks for land and buildings check for them too (see cardnum_is_upgraded in map.bas)
CONST CARD_NUM_CROPS_2 = CARD_NUM_PIRATE + 1 'a level 2 crop: a bigger farm
CONST CARD_NUM_HOUSE_2 = CARD_NUM_PIRATE + 2 'a level 2 house: a taller building
'card 63 (CARD_NUM_HOUSE_2) is the last one: no cards are free during the game now

'cards only used before the game share GRAM with cards that aren't in use then, which init loads for the game
CONST CARD_NUM_TITLE_COLOR_BAR = CARD_NUM_MATERIALIZE_REBEL_ANIM 'title screen only, sharing with the rebel rising frames (the title has fish and pirates, but no rebels); a GRAM copy of GROM card 164, so it can be a pastel color
'the options screen's cards come after the first fish frame, sharing with the rest of the fish, the pirate and the free cards
CONST CARD_NUM_COLOR_BLOCK = CARD_NUM_FISH + 1 'options screen only: a solid block, for showing a color, including colors 8-15
CONST CARD_NUM_OPTIONS_ARROW = CARD_NUM_COLOR_BLOCK + 1 'options screen only: an arrow pointing right, for a submenu
CONST CARD_NUM_OPTIONS_BACK_ARROW = CARD_NUM_OPTIONS_ARROW + 1 'options screen only: an arrow pointing left, next to a submenu's title
CONST CARD_NUM_OPTIONS_PREVIEW = CARD_NUM_OPTIONS_BACK_ARROW + 1 'options screen only: 3 cards, the cursor, the PT boat and the fishing boat (in that order, like the FORM_ constants), for the color preview
'card 63 is the last one

' for checking the card data optimally, greater half of a 16-bit word matching this means it's a fishing boat
CONST CARD_INDEX_FISHING_BOAT = 8 * $0100
CONST CARD_INDEX_PT_BOAT = 7 * $0100

CONST CARD_NUM_FIRST_BUILDING = CARD_NUM_BUILD
CONST CARD_NUM_FIRST_NON_FORT_BUILDING = CARD_NUM_FIRST_BUILDING + 1
CONST CARD_NUM_LAST_REAL_BUILDING = CARD_NUM_FIRST_NON_FORT_BUILDING + 5 ' "real" buildings, not rebels or boats, but including crops

CONST CARD_NUM_FIRST_LAND_OR_BUILDING = 1
CONST CARD_NUM_LAST_LAND_OR_BUILDING = CARD_NUM_BUILD + 6 ' everything you can build up to and incl. rebel