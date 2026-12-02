'********************************************
'*                  map.bas                 *
'********************************************
'*                                          *
'*  map-related constants, map locations    *
'*  and functions                           *
'*                                          *
'********************************************

'defines map card constants to be used in a map
CONST OO = 0
CONST XX = CARD_BASELINE + (CARD_NUM_LAND + 0) * CARD_MULT + TAN
CONST AA = CARD_BASELINE + (CARD_NUM_LAND + 1) * CARD_MULT + TAN
CONST BB = CARD_BASELINE + (CARD_NUM_LAND + 2) * CARD_MULT + TAN
CONST CC = CARD_BASELINE + (CARD_NUM_LAND + 3) * CARD_MULT + TAN
CONST DD = CARD_BASELINE + (CARD_NUM_LAND + 4) * CARD_MULT + TAN
CONST EE = CARD_BASELINE + (CARD_NUM_LAND + 5) * CARD_MULT + TAN
CONST FF = CARD_BASELINE + (CARD_NUM_LAND + 6) * CARD_MULT + TAN
CONST GG = CARD_BASELINE + (CARD_NUM_LAND + 7) * CARD_MULT + TAN
CONST HH = CARD_BASELINE + (CARD_NUM_LAND + 8) * CARD_MULT + TAN
CONST II = CARD_BASELINE + (CARD_NUM_LAND + 9) * CARD_MULT + TAN
CONST JJ = CARD_BASELINE + (CARD_NUM_LAND + 10)* CARD_MULT + TAN
CONST KK = CARD_BASELINE + (CARD_NUM_LAND + 11)* CARD_MULT + TAN
CONST LL = CARD_BASELINE + (CARD_NUM_LAND + 12)* CARD_MULT + TAN
CONST MM = CARD_BASELINE + (CARD_NUM_LAND + 13)* CARD_MULT + TAN
CONST NN = CARD_BASELINE + (CARD_NUM_LAND + 14)* CARD_MULT + TAN
CONST PP = CARD_BASELINE + (CARD_NUM_LAND + 15)* CARD_MULT + TAN
CONST QQ = CARD_BASELINE + (CARD_NUM_LAND + 16)* CARD_MULT + TAN

'useful for checking whether a card is ANY land (check the range)
CONST FIRST_LAND = XX
CONST LAST_LAND = QQ

'map_cards: 2D array that defines the land graphics (cards) to be used for each location
'OO means the sea and everythinge else is a land card
map_cards:
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,AA,OO,OO,OO,OO,OO,OO,OO,GG,BB,OO,AA,OO,OO,AA,OO,OO,OO
    DATA OO,GG,XX,BB,OO,OO,OO,OO,OO,OO,KK,XX,PP,FF,NN,MM,LL,OO,OO,OO
    DATA OO,KK,XX,LL,OO,OO,OO,OO,OO,OO,EE,II,OO,OO,EE,XX,XX,BB,OO,OO
    DATA OO,EE,FF,XX,MM,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,EE,XX,XX,BB,OO
    DATA OO,OO,OO,EE,XX,XX,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,JJ,XX,LL,OO
    DATA OO,OO,OO,OO,JJ,XX,QQ,MM,BB,OO,OO,OO,OO,OO,OO,DD,FF,XX,II,OO
    DATA OO,OO,OO,DD,FF,II,OO,EE,FF,NN,PP,CC,OO,OO,OO,OO,OO,HH,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO

'player ownership
CONST WW = 2
CONST YY = 0
CONST ZZ = 1

'map_ownership: 2D array that defines the owner of each land location
'YY means player 0, ZZ means player 1, and XX means no owner
'potential memory optimization: maybe make it sparse?
'for example we don't need to store the first two lines so we could just assume for
'a lookup of row 0 or 1 (and also whatever indexes of the last three rows), it's always OO
'another option is to set large rectangle boundaries, with water (OO) always assumed to be owned by nobody
'this being ROM it doesn't have to be so efficient. but consider once you've got multiple maps!
map_ownership:
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,WW,ZZ,WW,WW,ZZ,WW,WW,WW
    DATA WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,YY,YY,YY,WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,ZZ,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW

' island_top_left:
'     DATA 41, 50

' island_horiz_bound:
'     DATA 51, 58

island_vert_bound:
    DATA 6, 6

'each DATA statement is leftmost map index for player 1 followed by same for player 2
island_left_row_index:
    DATA 42, 50
    DATA 61, 70
    DATA 81, 90
    DATA 101, 115
    DATA 123, 136
    DATA 144, 155
    DATA 163, 177

island_right_row_index:
    DATA 42, 56
    DATA 63, 76
    DATA 83, 97
    DATA 105, 118
    DATA 126, 138
    DATA 148, 158
    DATA 171, 177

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

'helper macros for the complex procedure get_cursor_backtab_overlaps below
DEF FN cardnum_from_backtab(#backtab_item) =  ((#backtab_item / 8) AND $00FF)
DEF FN color_from_backtab(#backtab_item) = ((#backtab_item AND 7) + ((#backtab_item / 512) AND 8)) 'color number 0-15: bits 0-2, plus bit 12 for colors 8-15
DEF FN cardnum_is_destroy_building_anim(cardnum) = (cardnum >= CARD_NUM_DESTROY_BUILDING_ANIM) AND (cardnum <= CARD_NUM_LAST_MATERIALIZE_REBEL_ANIM) 'a building crumbling or a rebel materializing (see destroy-building-anim.bas); their cards come one after the other
DEF FN cardnum_is_land(cardnum) = (cardnum >= CARD_NUM_FIRST_LAND_OR_BUILDING) AND (cardnum <= CARD_NUM_LAST_LAND_OR_BUILDING)
DEF FN cardnum_is_land_for_rebel_candidate(cardnum) = (cardnum >= CARD_NUM_FIRST_LAND_OR_BUILDING) AND (cardnum <= CARD_NUM_LAST_LAND_OR_BUILDING) AND (cardnum <> CARD_NUM_REBEL) AND cardnum_not_fort(cardnum)
DEF FN cardnum_not_fort(cardnum) = (cardnum <> CARD_NUM_FORT)
DEF FN cardnum_not_rebel(cardnum) = (cardnum <> CARD_NUM_REBEL)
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
    tmp1 = cardnum_from_backtab(#BACKTAB(tmp3 + left_i)) 'cardnum to check

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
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
    tmp1 = cardnum_from_backtab(#BACKTAB(tmp3 + right_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set first bit
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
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
    tmp1 = cardnum_from_backtab(#BACKTAB(tmp2 + left_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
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
    tmp1 = cardnum_from_backtab(#BACKTAB(tmp2 + right_i))

    '--- land check --- (nested IFs, since ANDs and ORs don't short circuit: water, the usual case for a boat, is 1 compare)
    IF tmp1 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN
        IF tmp1 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN
            #cursor_backtab_overlaps = #cursor_backtab_overlaps OR $0001 'set bit 0
        ELSEIF cardnum_is_destroy_building_anim(tmp1) THEN 'a building crumbling or a rebel materializing (see destroy-building-anim.bas) is still land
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
    'by looking up in DATA array map_ownership
'PRECONDITIONS:
'   none
'PARAMETERS:
    'map_index: the one-dimensional index of the tile in the map for which the owner is returned
'RETURNS:
    'map_ownership_result: the owner bits, 2 = no owner, 0 = player 0, 1 = player 1
get_map_ownership:  PROCEDURE
    map_ownership_result = map_ownership(map_index) AND &00000011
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

    IF result THEN
        #backtab(map_index) = map_cards(map_index) OR #COLOR_STACK_BG_SHIFT
    ELSE
        #backtab(map_index) = map_cards(map_index)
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

'find available space for rebel in opponent's land
'uses reservoir sampling algorithm
'PRECONDITION
    'set other_p
    '#backtab has been loaded with map
'PARAMETERS
'RETURNS:
    'ret_select_rebel_index: the square, or BACKTAB_OUT_OF_BOUNDS_INDEX if there's no valid square
    'result: 1 if the rebel lands on (destroys) a building, 0 if not (the shared result variable; see init.bas)
select_rebel_index:   PROCEDURE
    DIM n_valid_iterations, n_successes
    DIM ret_select_rebel_index
    DIM selected_cardnum
   
    n_valid_iterations = 0
    n_successes = 0
    ret_select_rebel_index = BACKTAB_OUT_OF_BOUNDS_INDEX 'stays this if no square is valid (e.g. forts protect the whole island)
    selected_cardnum = 0 'so result is 0 then too

    FOR i = 0 TO island_vert_bound(other_p)
        FOR j = island_left_row_index(i * N_PLAYERS + other_p) TO island_right_row_index(i * N_PLAYERS + other_p) 'this row's DATA line, other_p's entry
            map_index = j 'the row index DATA is map indexes already

            tmp3 = cardnum_from_backtab(#backtab(map_index)) 'tmp3 is cardnum to check
            'IF cardnum_is_land_for_rebel_candidate(check_cardnum) THEN 'rebel can wipe out buildings or empty, but not forts or rebels
            IF tmp3 >= CARD_NUM_FIRST_LAND_OR_BUILDING THEN 'begin optimized cardnum_is_land_for_rebel_candidate logic
            IF tmp3 <= CARD_NUM_LAST_LAND_OR_BUILDING THEN 
            IF cardnum_not_rebel(tmp3) THEN
            IF cardnum_not_fort(tmp3) THEN ' end optimized cardnum_is_land_for_rebel_candidate logic
                'check all 8 surrounding squares 😬 - nested IFs because ANDs don't short circuit; consider optimization if necessary - could put a bit in spare 2 bits in backtab loc at time of setting fort, to mark as protected
                'TODO: HEADS UP may need to watch map_index boundaries; for the built-in maps it should be fine but if alternate maps are made that touch the screen edges, the boundaries would have to be checked
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(map_index-1))) THEN 'left
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(map_index+1))) THEN 'right
            tmp1 = map_index-20 'map index above
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp1))) THEN 'above
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp1-1))) THEN 'above-and-to-left
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp1+1))) THEN 'above-and-to-right
            tmp2 = map_index+20 'map index below
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp2))) THEN 'below
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp2-1))) THEN 'below-and-to-left
            IF cardnum_not_fort(cardnum_from_backtab(#backtab(tmp2+1))) THEN 'below-and-to-right

                GOSUB get_map_ownership

                IF map_ownership_result = other_p THEN
                    'random number between 1 and number of iterations (RANDOM(x) produces between 0 and x-1 incl.)
                    n_valid_iterations = n_valid_iterations + 1
                    IF RANDOM(n_valid_iterations) = 0 THEN
                        ret_select_rebel_index = map_index
                        selected_cardnum = tmp3
                        n_successes = n_successes + 1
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
        NEXT j
    NEXT i

    IF (selected_cardnum >= CARD_NUM_FIRST_NON_FORT_BUILDING) AND (selected_cardnum <= CARD_NUM_LAST_REAL_BUILDING) THEN
        result = 1
    ELSE
        result = 0
    END IF
END