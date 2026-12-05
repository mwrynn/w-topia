'********************************************
'*                  map.bas                 *
'********************************************
'*                                          *
'*  map-related constants, map locations    *
'*  and functions                           *
'*                                          *
'********************************************

'land kinds, used in the maps below: each is one of the land bitmaps (see land_bitmaps in bitmap-land.bas, in this
'order), or OO for the sea. a map's land kinds go into GRAM when it's loaded, each into one of the CARD_NUM_N_LAND land
'cards, as listed in map_land_kinds (see load_map)
CONST OO = 0
CONST XX = 1
CONST AA = 2
CONST BB = 3
CONST CC = 4
CONST DD = 5
CONST EE = 6
CONST FF = 7
CONST GG = 8
CONST HH = 9
CONST II = 10
CONST JJ = 11
CONST KK = 12
CONST LL = 13
CONST MM = 14
CONST NN = 15
CONST PP = 16
CONST QQ = 17
CONST RR = 18 'west tip
CONST SS = 19 'north-south neck
CONST TT = 20 'southwest corner
CONST UU = 21 'islet 1
CONST VV = 22 'islet 2
CONST F2 = 23 'south edge 2, to break up a row of FF
CONST N_LAND_KINDS = 23

'player ownership
CONST WW = 2
CONST YY = 0
CONST ZZ = 1

'island_left_row_index, island_right_row_index: where the rebel looks for a square on a player's island (see
'select_rebel_index): on each row, the map indexes of the player's leftmost and rightmost land squares. squares in
'between can be sea or the other player's land (ownership is checked with map_ownership). each map has MAP_ROWS DATA
'lines: player 0's, then player 1's
'NL and NR are for a row with none of that player's island: NL is past any map index, so the rebel skips the row
CONST NL = 255
CONST NR = 0

'the maps' tables (map_cards, map_land_kinds, map_ownership, island_left_row_index, island_right_row_index) are in
'map-data.bas, in a ROM area of their own (see w-topia.bas)

'helper macros for the current map (map_number; see init_map_number)
DEF FN map_card(map_i) = map_cards(map_number * MAP_N_CARDS + map_i) 'the map's original land kind at a map index: OO for the sea
DEF FN land_card(slot) = (CARD_BASELINE + (CARD_NUM_LAND + slot) * CARD_MULT + TAN) 'the #backtab value of land card number slot (see map_land_kinds)
DEF FN island_row(row_i, player_i) = (map_number * MAP_ROWS + row_i) * N_PLAYERS + player_i 'a row's entry for a player in island_left_row_index and island_right_row_index

DIM map_ownership_result
DIM get_boat_ownership_result
DIM building_index
DIM map_index_to_set_boat_at

'PROCEDURE get_map_index_at_cursor: gets the map tile that the cursor is most closely placed over
'PRECONDITIONS:
'   set p (the player index)
'PARAMETERS:
'   cur_x: item-per-player array: pixel coordinate of the cursor's upper left corner for, x dimension
'   cur_y: item-per-player array: pixel coordinate of the cursor's upper left corner for, y dimension
'RETURNS:
'   map_index: the one-dimensional index of the tile
'       (since we need to access the data via a single index)
'NOTES:
'   a "tile index" refers to not a pixel coordinate, but rather the index from 0 to 19 across (x) or 0 to 11 up and down (y)
get_map_index_at_cursor:   PROCEDURE 'translates upper-left coordinates of cursor to a map tile; estimates to closest if not exact match: e.g (17, 10) => 2, 1
    DIM map_index
    'tmp1 is map_tile_fx, tmp2 is map_tile_y
    'map_tile_x = ((cur_x(p)-8+4) - (cur_x(p)-8+4) % 8) / 8 '8 for card size in x dimension; 4 is half of 8; minus 8 is because p_cur_x and p_cur_y are upper left
    tmp1 = (cur_x(p)-4) / 8 'simplified from commented out expression in immediately preceding line
    'map_tile_y = ((p_cur_y-8+4) - (p_cur_y-8+4) % 8) / 8 '8 for card size in y dimension; 4 is half of 8; minus 8 is because p_cur_x and p_cur_y are upper left
    tmp2 = (cur_y(p)-4) / 8 'simplified from commented out expression in immediately preceding line
    map_index = (16 * tmp2 + 4 * tmp2) + tmp1 'intybasic docs say powers of 2 mult is internally optimized as bit shifts, so this is an optimization attempt
END

'PROCEDURE get_map_land_slot: gets which land card the map's original land at map_index is loaded into (see load_map)
'PRECONDITIONS:
'   map_number is set; map_index is land (not the sea), so its kind is in the map's map_land_kinds
'PARAMETERS:
'   map_index: the one-dimensional index of the tile in the map
'RETURNS:
'   map_land_slot: the land card number, from 0 (see land_card)
get_map_land_slot:  PROCEDURE
    DIM map_land_slot
    'tmp1 is the land kind; tmp2 is where the map's map_land_kinds start
    tmp1 = map_card(map_index)
    tmp2 = map_number * CARD_NUM_N_LAND
    map_land_slot = 0
    WHILE map_land_kinds(tmp2 + map_land_slot) <> tmp1
        map_land_slot = map_land_slot + 1
    WEND
END

'PROCEDURE load_map: loads the map's land cards into GRAM, just the kinds it uses (see map_land_kinds), and draws it
'PRECONDITIONS:
'   map_number is set (a map, or MAP_NUMBER_TITLE for the title screen's island); the screen's MODE is set
'PARAMETERS:
'   none
'RETURNS:
'   nothing
'MODIFIES:
'   GRAM land cards, #backtab (the whole screen), i, map_index
load_map:   PROCEDURE
    FOR i = 0 TO (CARD_NUM_N_LAND - 1)
        tmp1 = map_land_kinds(map_number * CARD_NUM_N_LAND + i) 'tmp1 is the land kind for this card
        IF tmp1 <> OO THEN
            DEFINE CARD_NUM_LAND + i, 1, VARPTR land_bitmaps((tmp1 - 1) * 4) '4 words a card
            WAIT 'only one DEFINE a frame is copied
        END IF
    NEXT i

    FOR i = 0 TO (MAP_N_CARDS - 1)
        IF map_card(i) = OO THEN
            #backtab(i) = 0
        ELSE
            map_index = i
            GOSUB get_map_land_slot
            #backtab(i) = land_card(map_land_slot)
        END IF
    NEXT i
END

'helper macros for the complex procedure get_cursor_backtab_overlaps below
DEF FN cardnum_from_backtab(#backtab_item) =  ((#backtab_item / 8) AND $00FF)
DEF FN color_from_backtab(#backtab_item) = ((#backtab_item AND 7) + ((#backtab_item / 512) AND 8)) 'color number 0-15: bits 0-2, plus bit 12 for colors 8-15
DEF FN cardnum_is_destroy_building_anim(cardnum) = (cardnum >= CARD_NUM_DESTROY_BUILDING_ANIM) AND (cardnum <= CARD_NUM_LAST_MATERIALIZE_REBEL_ANIM) 'a building crumbling or a rebel materializing (see destroy-building-anim.bas); their cards come one after the other
DEF FN cardnum_is_land(cardnum) = (cardnum >= CARD_NUM_FIRST_LAND_OR_BUILDING) AND (cardnum <= CARD_NUM_LAST_LAND_OR_BUILDING)
DEF FN cardnum_is_land_for_rebel_candidate(cardnum) = (cardnum >= CARD_NUM_FIRST_LAND_OR_BUILDING) AND (cardnum <= CARD_NUM_LAST_LAND_OR_BUILDING) AND (cardnum <> CARD_NUM_REBEL) AND cardnum_not_fort(cardnum)
DEF FN cardnum_not_fort(cardnum) = (cardnum <> CARD_NUM_FORT)
DEF FN gram_cardnum_from_backtab(#backtab_item) = (cardnum_from_backtab(#backtab_item) AND ((#backtab_item AND CARD_BASELINE) <> 0)) 'the card number of a GRAM card, or 0 (the sea's) for a GROM card: so the Wompus (GROM, on the water; see wompus.bas) isn't taken for land, which has GRAM cards with the same numbers
DEF FN cardnum_is_upgraded(cardnum) = (cardnum >= CARD_NUM_CROPS_2) AND (cardnum <= CARD_NUM_HOUSE_2) 'a level 2 crop or house (FEATURE_BUILDING_UPGRADES): land with a building on it, like the others
DEF FN cardnum_not_rebel(cardnum) = (cardnum <> CARD_NUM_REBEL)
DEF FN backtab_item_not_fort(#backtab_item) = ((#backtab_item AND #CARDNUM_AND_GRAM_BITS) <> (CARD_BASELINE + CARD_NUM_FORT * CARD_MULT)) 'checks the GRAM bit too: the status bar's GROM text could have the fort's card number (land on row 10 is next to the status bar)
DEF FN is_fishing_boat(cardnum) = (cardnum = CARD_NUM_FISHING_BOAT)  'selected card is fishing boat (as a card, not sprite, it is parked)
DEF FN backtab_item_color_is_opponents(#backtab_item, p) = color_from_backtab(#backtab_item) = player_index_to_opponent_color(p)
DEF FN get_collision_bits(#cursor_backtab_overlaps, i1, i2) = (#cursor_backtab_overlaps OR ((i1 + i2) * 4) OR $0002)  'set bit 1 and set collision index at bit 2-9


'''

'PROCEDURE get_cursor_backtab_overlaps: gets whether the four coordinates associated with a
'   given p_cur_x/p_cur_y (which represents the upper left corner of sprite) overlaps with
'   things of concern in #backtabs for collision purposes
'   gets "flags" to indicate ALL types of things collided with
'   different bits set for each type (see below)
'PRECONDITIONS:
'   set p (the player index)
'PARAMETERS:
'   cur_x: item-per-player array: pixel coordinate of the cursor's upper left corner for, x dimension
'   cur_y: item-per-player array: pixel coordinate of the cursor's upper left corner for, y dimension
'RETURNS:
'   #cursor_backtab_overlaps:
'       bit 0 (LSB): 1 if overlaps with land, else 0
'       bit 1: 1 if overlaps with parked fishing boat belonging to opponent, else 0
'       bit 2-9: if overlap with parked fishing boat, this is the backtab index of that boat; if no overlap then 00000000; if multiple collisiosn with parked fishing boats, an arbitrary one is chosen
'NOTES:
'   a "tile index" refers to not a pixel coordinate, but rather the index from 0 to 19 across (x) or 0 to 11 up and down (y)
'   this will not return overlaps with any sprites - can use sprite collision detection for that
get_cursor_backtab_overlaps:   PROCEDURE 
    'a lot of repetition in this proc - part of intentional optimization - this was causing slow boat movement prior

    'could potentially optimize this proc more using early RETURNs: if both bits are set an early RETURN may be possible
    'however the vast majority of calls to this proc should be for non-collisions
    'the collision case being suboptimal isn't the worst thing

    'could also potentially optimize if a "parameter" is current cursor's form. if irrelvant type exit out of some logic sooner
    #cursor_backtab_overlaps = $0000

    '--- TOP LEFT CHECKS ---
    DIM left_i, right_i 'using tmp2 instead of bottom_i, tmp3 for top_i
    left_i = (cur_x(p) - 8) / 8       'cursor sprite's left edge index component
    tmp3 = 20 * ((cur_y(p) - 8) / 8) 'cursor sprite's top edge index component; needs to be multiplied by 20 to get correct row

    '--- content at top-left corner ---
    tmp1 = gram_cardnum_from_backtab(#BACKTAB(tmp3 + left_i)) 'cardnum to check

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
            #cursor_backtab_overlaps = $0001 'set bit 0
        ELSEIF cardnum_is_upgraded(tmp1) THEN 'so is a level 2 building
            #cursor_backtab_overlaps = $0001 'set bit 0
        END IF
    END IF

    '--- parked fishing boat check ---
    IF is_fishing_boat(tmp1) THEN
        IF (backtab_item_color_is_opponents(#BACKTAB(tmp3 + left_i), p)) THEN ' combining this with above expression ANDed is slow due to apparent lack of short circuiting
            #cursor_backtab_overlaps = get_collision_bits(#cursor_backtab_overlaps, tmp3, left_i)
        END IF
    END IF
    '--- END TOP LEFT CHECKS ---

    '--- TOP RIGHT CHECKS ---
    right_i = (cur_x(p) - 1) / 8 'simplified from (p_cur_x - 8 + 7) / 8 
    'top_i already computed above in TOP LEFT CHECKS section

    '--- content at top-right corner ---
    tmp1 = gram_cardnum_from_backtab(#BACKTAB(tmp3 + right_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set first bit
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set first bit
        ELSEIF cardnum_is_upgraded(tmp1) THEN 'so is a level 2 building
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set first bit
        END IF
    END IF

    '--- parked fishing boat check ---
    IF is_fishing_boat(tmp1) THEN
        IF (backtab_item_color_is_opponents(#BACKTAB(tmp3 + right_i), p)) THEN 
            #cursor_backtab_overlaps = get_collision_bits(#cursor_backtab_overlaps, tmp3, right_i)
        END IF
    END IF

    '--- END TOP RIGHT CHECKS ---

    '--- BOTTOM LEFT CHECKS ---
    'corner_check_left already computed above in TOP LEFT CHECKS section

    tmp2 = 20 * ((cur_y(p) - 1) / 8) 'cursor sprite's bottom edge index component; needs to be multiplied by 20 to get correct row; simplified expr from 20 * ((p_cur_y - 8 + 7) / 8)

    '--- content at bottom-left corner ---
    tmp1 = gram_cardnum_from_backtab(#BACKTAB(tmp2 + left_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_upgraded(tmp1) THEN 'so is a level 2 building
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        END IF
    END IF

    '--- parked fishing boat check ---
    IF is_fishing_boat(tmp1) THEN
        IF (backtab_item_color_is_opponents(#BACKTAB(tmp2 + left_i), p)) THEN 
            #cursor_backtab_overlaps = get_collision_bits(#cursor_backtab_overlaps, tmp2, left_i)
        END IF
    END IF

    '--- BOTTOM RIGHT CHECKS ---
    'already have bottom_i (tmp2) and right_i from above

    '--- content at bottom-left corner ---
    tmp1 = gram_cardnum_from_backtab(#BACKTAB(tmp2 + right_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_upgraded(tmp1) THEN 'so is a level 2 building
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        END IF
    END IF

    '--- parked fishing boat check ---
    IF is_fishing_boat(tmp1) THEN
        IF (backtab_item_color_is_opponents(#BACKTAB(tmp2 + right_i), p)) THEN 
             #cursor_backtab_overlaps = get_collision_bits(#cursor_backtab_overlaps, tmp2, right_i)
        END IF
    END IF
    '--- END BOTTOM RIGHT CHECKS ---
END


'''

'PROCEDURE: get_map_ownership: gets the owner of a tile given the one-dimensional map_index,
    'by looking up in DATA array map_ownership, for the current map
'PRECONDITIONS:
'   map_number is set (see init_map_number)
'PARAMETERS:
    'map_index: the one-dimensional index of the tile in the map for which the owner is returned
'RETURNS:
    'map_ownership_result: the owner: WW (2) = no owner, YY (0) = player 0, ZZ (1) = player 1. in solo play (see
    'absent_player), all the land is the player who's playing: both islands
get_map_ownership:  PROCEDURE
    map_ownership_result = map_ownership(map_number * MAP_N_CARDS + map_index)
    IF absent_player <> NO_ABSENT_PLAYER THEN
        IF map_ownership_result <> WW THEN
            map_ownership_result = absent_player XOR 1
        END IF
    END IF
END

'''
'PROCEDURE: get_boat_ownership gets the player number of the boat at map_index
'PRECONDITIONS:
'   p is set
'PARAMETERS:
    'map_index: the one-dimensional index of the tile in the map at which the boat's owner is returned
'RETURNS:
    'get_boat_ownership_result: the owner bits: 0 = player 0, 1 = player 1; -1 means no boat at map_index
'''
get_boat_ownership: PROCEDURE
    'only a boat has an owner by its color: buildings, crops and rebels have their own colors, which a player's color
    'can match (e.g. a dark green player and crops), and so can water (0, black)
    tmp1 = cardnum_from_backtab(#backtab(map_index))
    IF tmp1 < CARD_NUM_PT_BOAT OR tmp1 > CARD_NUM_FISHING_BOAT THEN
        get_boat_ownership_result = -1
        RETURN
    END IF

    'a damaged parked PT boat (see pirate_bounty_tic) may be flashing its other color: it's known by its square
    FOR i = 0 TO (N_PLAYERS-1)
        IF pt_damaged(i) = map_index THEN
            get_boat_ownership_result = i
            RETURN
        END IF
    NEXT i

    'the card's color (all 4 bits) is the player's
    FOR i = 0 TO (N_PLAYERS-1)
        IF color_from_backtab(#backtab(map_index)) = player_color(i) THEN
            get_boat_ownership_result = i
            RETURN
        END IF
    NEXT i

    get_boat_ownership_result = -1
END

''' 

'PROCEDURE set_building: sets a building card in #backtab (background table) at the position indicated by map_index
'PRECONDITIONS:
    'set p
    'assumes all validations (ownership, land vs. water checks) have already been done
'PARAMETERS:
    'building_index: the index of which building to place
    'map_index: the one-dimensional index of the tile in the map for which the building is be placed
'RETURNS:
    'nothing (may be worth returning a success status?)
'MODIFIES:
    '#backtab - sets the new building of building_index at map_index
set_building:   PROCEDURE
    'much of this proc has to do with handling background bit complexity
    'the logic:
    'check prev card - if prev has building, then set the background bit to off for the new building's card
    'check that all subsequent cards have background bit off until you hit a non-building, then set that one to on
    'have to enable the bit and redraw for the subsequent map locations that do NOT have a building

    'look back to the previous card and check if there is a building
    map_index = map_index - 1
    GOSUB has_building_or_rebel

    'put map_index back to where we want to set the new building
    map_index = map_index + 1

    IF result THEN 'previous card has a building
        'set the new building at map_index with background bit off
        #backtab(map_index) = (CARD_BASELINE + (CARD_NUM_BUILD + building_index) * CARD_MULT + build_colors(building_index)) AND #NEGATE_COLOR_STACK_BG_SHIFT
    ELSE
        'set the new building at map_index with background bit on
        #backtab(map_index) = (CARD_BASELINE + (CARD_NUM_BUILD + building_index) * CARD_MULT + build_colors(building_index)) OR #COLOR_STACK_BG_SHIFT
    END IF

    DO
        map_index = map_index + 1
        GOSUB has_building_or_rebel

        IF result = 1 THEN
            #backtab(map_index) = #backtab(map_index) AND #NEGATE_COLOR_STACK_BG_SHIFT
        END IF
    LOOP WHILE result = 1

    #backtab(map_index) = #backtab(map_index) OR #COLOR_STACK_BG_SHIFT
END

'''

'PROCEDURE remove_building: removes a building (or crop or rebel) from #backtab, putting back the original land card
'   this is the opposite of set_building, including its background bit logic. a card's background bit is on when
'   it has a building and the previous card doesn't, or the other way around; so the removed card and the card after it
'   are the only ones that can change (same as the original game's L_571C)
'PRECONDITIONS:
    'map_index is the index of a building, crop or rebel
'PARAMETERS:
    'map_index: the one-dimensional index of the tile in the map to remove the building from
'RETURNS:
    'nothing
'MODIFIES:
    '#backtab at map_index and map_index + 1
remove_building:    PROCEDURE
    'put back the original land card, with background bit on only if the previous card has a building
    map_index = map_index - 1
    GOSUB has_building_or_rebel
    map_index = map_index + 1

    GOSUB get_map_land_slot 'doesn't change result
    IF result THEN
        #backtab(map_index) = land_card(map_land_slot) OR #COLOR_STACK_BG_SHIFT
    ELSE
        #backtab(map_index) = land_card(map_land_slot)
    END IF

    'next card: background bit on only if it has a building, now that this card doesn't
    map_index = map_index + 1
    GOSUB has_building_or_rebel

    IF result THEN
        #backtab(map_index) = #backtab(map_index) OR #COLOR_STACK_BG_SHIFT
    ELSE
        #backtab(map_index) = #backtab(map_index) AND #NEGATE_COLOR_STACK_BG_SHIFT
    END IF

    map_index = map_index - 1 'put map_index back
END

'''

'PROCEDURE has_building_or_rebel: checks whether given tile has a building
'PRECONDITIONS:
    'map_index is set
'PARAMETERS
    'map_index: the backtab index for which to check for a building
'RETURNS
    'result: 1 if a building was found at map_index, 0 if not found (the shared result variable; see init.bas)
has_building_or_rebel:   PROCEDURE
    tmp1 = cardnum_from_backtab(#backtab(map_index))
    
    IF (tmp1 >= CARD_NUM_FIRST_BUILDING) AND (tmp1 <= CARD_NUM_REBEL) THEN
    'IF (#backtab(map_index) AND #NEGATE_COLOR_STACK_BG_SHIFT) >= (CARD_BASELINE + CARD_NUM_BUILD*CARD_MULT) THEN
        result = 1
        RETURN
    END IF
    IF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling (see destroy-building-anim.bas) still counts until it's gone, so its color stack bit stays right, and nothing can be built there yet
        result = 1
        RETURN
    END IF
    IF cardnum_is_upgraded(tmp1) THEN 'a level 2 building (its cards aren't next to the others')
        result = 1
        RETURN
    END IF
    result = 0
END 

'PROCEDURE is_dock_tile_occupied: checks whether the dock tile is already occupied by a boat
'PRECONDITIONS:
    'set p
'PARAMETERS
    'dock_map_index: item-per-player array: index (not pixel location) of the dock to check 
'RETURNS
    'result: 1 if a boat was found at the dock position, 0 if not found (the shared result variable; see init.bas)

is_dock_tile_occupied:  PROCEDURE
    IF (#backtab(dock_map_index(p)) AND #NEGATE_COLOR_STACK_BG_SHIFT) = OO THEN 'water; it can have the background bit on, if the square before it has a building
        result = 0
    ELSE
        result = 1
    END IF 
END

'PROCEDURE set_boat: sets boat at location
'   does no validations; assumes already done
'PRECONDITION:
'   set p
'PARAMETERS:
'   building_index: building index of the boat to set, must only be one of the boat values, not a true "building"
'       such as a factory; does no validation
'   map_index_to_set_boat_at: location (card index) to set buliding at
'MODIFIES:
'   #backtab state to set the boat indicated by building_index at dock_map_index(p)
set_boat:   PROCEDURE
    'keep the water's background bit: it's on if the square before it has a building (see set_building)
    #backtab(map_index_to_set_boat_at) = (#backtab(map_index_to_set_boat_at) AND #COLOR_STACK_BG_SHIFT) OR (CARD_BASELINE + (CARD_NUM_BUILD + building_index) * CARD_MULT + player_color_low_bits(p))
    IF player_color_high_bit(p) = 1 THEN 'colors 8-15 have their high bit in bit 12, same as for the cursor in init_cursor
        #backtab(map_index_to_set_boat_at) = #backtab(map_index_to_set_boat_at) OR $1000
    END IF
END

'find available space for rebel in opponent's land (in solo play, anywhere on the land: see absent_player)
'uses reservoir sampling algorithm
'PRECONDITION
    'set other_p
    '#backtab has been loaded with map
'PARAMETERS
'RETURNS:
    'ret_select_rebel_index: the square, or BACKTAB_OUT_OF_BOUNDS_INDEX if there's no valid square
    'result: 1 if the rebel lands on (destroys) a building, 0 if not (the shared result variable; see init.bas)
select_rebel_index:   PROCEDURE
    DIM n_valid_iterations
    DIM ret_select_rebel_index
    DIM selected_cardnum
    DIM island_row_entry 'the row's entry for other_p in island_left_row_index and island_right_row_index
   
    n_valid_iterations = 0
    ret_select_rebel_index = BACKTAB_OUT_OF_BOUNDS_INDEX 'stays this if no square is valid (e.g. forts protect the whole island)
    selected_cardnum = 0 'so result is 0 then too

    IF absent_player <> NO_ABSENT_PLAYER THEN
        'solo play: all the land is other_p's (the player who's playing; see get_map_ownership), on both islands, so
        'every square is looked at, not just other_p's island's rows
        FOR map_index = 0 TO (MAP_N_CARDS-1)
            GOSUB consider_rebel_square
        NEXT map_index
    ELSE
        FOR i = 0 TO (MAP_ROWS-1)
            island_row_entry = island_row(i, other_p)
            IF island_left_row_index(island_row_entry) <= island_right_row_index(island_row_entry) THEN 'other_p's island is on this row (a FOR always runs at least once, so check first)
            FOR j = island_left_row_index(island_row_entry) TO island_right_row_index(island_row_entry)
                map_index = j 'the row span DATA is map indexes already
                GOSUB consider_rebel_square
            NEXT j
            END IF
        NEXT i
    END IF

    IF ((selected_cardnum >= CARD_NUM_FIRST_NON_FORT_BUILDING) AND (selected_cardnum <= CARD_NUM_LAST_REAL_BUILDING)) OR cardnum_is_upgraded(selected_cardnum) THEN
        result = 1
    ELSE
        result = 0
    END IF
END

'PROCEDURE consider_rebel_square: select_rebel_index's check of one square: if a rebel can go there, it may be the one
'   picked (reservoir sampling: each square that can be has the same chance, in the end)
'PRECONDITIONS:
'   select_rebel_index's variables are set up; other_p is set
'PARAMETERS:
'   map_index: the square
'RETURNS:
'   n_valid_iterations, ret_select_rebel_index, selected_cardnum
consider_rebel_square:  PROCEDURE
    tmp3 = gram_cardnum_from_backtab(#backtab(map_index)) 'tmp3 is cardnum to check (GRAM only: in solo play every square is looked at, and the Wompus's GROM card on the water isn't land)
    'IF cardnum_is_land_for_rebel_candidate(check_cardnum) THEN 'rebel can wipe out buildings or empty, but not forts or rebels
    IF tmp3 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN 'begin optimized cardnum_is_land_for_rebel_candidate logic
    IF (tmp3 <= CARD_NUM_LAST_LAND_OR_BUILDING) OR cardnum_is_upgraded(tmp3) THEN 'a level 2 building can be destroyed too
    IF cardnum_not_rebel(tmp3) THEN
    IF cardnum_not_fort(tmp3) THEN ' end optimized cardnum_is_land_for_rebel_candidate logic
        'check all 8 surrounding squares 😬 - nested IFs because ANDs don't short circuit; consider optimization if necessary - could put a bit in spare 2 bits in backtab loc at time of setting fort, to mark as protected
        'no boundary checks: a map's islands stay off the screen's edges (see map_cards)
    IF backtab_item_not_fort(#backtab(map_index-1)) THEN 'left
    IF backtab_item_not_fort(#backtab(map_index+1)) THEN 'right
    tmp1 = map_index-20 'map index above
    IF backtab_item_not_fort(#backtab(tmp1)) THEN 'above
    IF backtab_item_not_fort(#backtab(tmp1-1)) THEN 'above-and-to-left
    IF backtab_item_not_fort(#backtab(tmp1+1)) THEN 'above-and-to-right
    tmp2 = map_index+20 'map index below
    IF backtab_item_not_fort(#backtab(tmp2)) THEN 'below
    IF backtab_item_not_fort(#backtab(tmp2-1)) THEN 'below-and-to-left
    IF backtab_item_not_fort(#backtab(tmp2+1)) THEN 'below-and-to-right

        GOSUB get_map_ownership 'the square can be the other player's land (it doesn't change tmp3)

        IF map_ownership_result = other_p THEN
            'random number between 1 and number of iterations (RANDOM(x) produces between 0 and x-1 incl.)
            n_valid_iterations = n_valid_iterations + 1
            IF RANDOM(n_valid_iterations) = 0 THEN
                ret_select_rebel_index = map_index
                selected_cardnum = tmp3
            END IF
        END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
    END IF
END
