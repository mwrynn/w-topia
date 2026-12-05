'********************************************
'*              num-keys.bas                *
'********************************************
'*                                          *
'* constants and procedures related to      *
'* input processing for number keys, incl.  *
'* CLEAR and ENTER                          *
'*                                          *
'********************************************

CONST KEY_CURSOR_SELECT = 0
CONST KEY_FORT          = 1
CONST KEY_FACTORY       = 2
CONST KEY_CROPS         = 3
CONST KEY_SCHOOL        = 4
CONST KEY_HOSPITAL      = 5
CONST KEY_HOUSE         = 6
CONST KEY_REBEL         = 7
CONST KEY_PT_BOAT       = 8
CONST KEY_FISHING_BOAT  = 9
CONST KEY_CLEAR         = 10
CONST KEY_ENTER         = 11
CONST KEY_NOTHING       = 12

'PROCEDURE init_num_key_states: initializes all keypress-related variables to indicate nothing is pressed
'PRECONDITIONS:
'   last_num_key_pressed, registered_command, key_pressed have been DIM'd
'POSTCONDITIONS:
'   none
'RETURNS:
'   last_num_key_pressed set to KEY_NOTHING (all p indexes)
'   registered_command set to KEY_NOTHING (all p indexes)
'   key_pressed set to KEY_NOTHING (all p indexes)

init_num_key_states:    PROCEDURE
    FOR i = 0 TO (N_PLAYERS-1)
        last_num_key_pressed(i) = KEY_NOTHING
        registered_command(i) = KEY_NOTHING
        key_pressed(i) = KEY_NOTHING
    NEXT i
END

'''

'PROCEDURE get_num_key_press: returns key pressed; 0-9 for numbers, 10=clear, 11=enter, 12=nothing pressed
'   kind of not the most useful proc in and of itself, as the setup and finish could alone do it all
'   but I want to be consistent with the typical pattern of setup/main proc/finish
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   
'PARAMETERS:
'   cont_input_key: item-per-player array: keypress value, 0-9 for numbers, 10=clear, 11=enter, 12=nothing pressed 
'RETURNS:
'   key_pressed: keypress value, 0-9 for numbers, 10=clear, 11=enter, 12=nothing pressed
get_num_key_press:  PROCEDURE 
    key_pressed(p) = cont_input_key(p)
END

'PROCEDURE process_key_press: this is the "main" proc of handling key presses
'   only takes action when this frame's key press <> previous frame's keypress (release of the key basically)
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'PARAMETERS:
'   key_pressed: item-per-player array: the current key press that we may be processing an action for
'   last_num_key_pressed: item-per-player array: the key press from the last frame: if same as current do nothing
'   current_form: item-per-player array: player's current form (FORM_CURSOR, FORM_PT_BOAT, FORM_FISHING_BOAT)
'                   used for handling 0 keypresses as well as the building commands
'   cur_x: item-per-player array: x position of the top-left corner of the cursor in pixels
'            not used directly by this proc, but by another that it calls
'   cur_y: item-per-player array: y position of the top-left corner of the cursor in pixels
'            not used directly by this proc, but by another that it calls
'   money: item-per-player array: money of the current player
'   registered_command: item-per-player array: the current command that has been registered, but unconfirmed (with ENTER press) as of yet
'   dock_map_index: item-per-player array: card index of the dock for current player
'   player_color_low_bits item-per-player array: 
'   cur_f: item-per-player array:
'RETURNS:
'   registered_command is set if a new command is registered (for p index)
'   last_num_key_pressed is set to the num key pressed if no command is processed AND key_pressed <> last_num_key_pressed (for p index)
'   #cur_f card of player cursor that is updated if necessary (for p index)
'   current_form (for p index)
'   cur_x: updated location of cursor, upper left of selected boat. if no boat selection, not modified (for p index)
'   cur_y: updated location of cursor, upper left of selected boat. if no boat selection, not modified (for p index)

process_key_press:  PROCEDURE
    'ignore keypresses spanning multiple iterations - player holding the key for longer than exactly one frame is expected
    IF key_pressed(p) = last_num_key_pressed(p) THEN 'this will be checked a ton - any room for optimization?
        RETURN
    END IF

    'every key press clicks, as in the original (the EXEC clicks for it); if the press isn't allowed, the razz below
    'replaces the click
    IF key_pressed(p) <> KEY_NOTHING THEN
        GOSUB play_sfx_click
    END IF

    IF current_form(p) = FORM_CURSOR THEN
        IF key_pressed(p) = KEY_NOTHING THEN
            'lock in building selection command once the player releases the key
            IF last_num_key_pressed(p) >= 1 AND last_num_key_pressed(p) <= 9 THEN 
                registered_command(p) = last_num_key_pressed(p)
            END IF 

        ELSEIF key_pressed(p) = KEY_ENTER THEN 
            IF registered_command(p) = KEY_NOTHING THEN 
                GOSUB invalid_key_press
                RETURN
            ELSE 'command good so try to build the thing
                IF #money(p) < build_costs(last_num_key_pressed(p)-1) THEN 'player cannot afford it
                    GOSUB invalid_key_press
                    RETURN
                ELSE 'player can afford it
                    GOSUB build
                    registered_command(p) = KEY_NOTHING
                END IF 
            END IF

        ELSEIF key_pressed(p) >= 1 AND key_pressed(p) <= 9 THEN
            IF registered_command(p) = KEY_NOTHING THEN
                registered_command(p) = key_pressed(p)
            ELSE
                GOSUB invalid_key_press
                RETURN
            END IF
        ELSEIF key_pressed(p) = KEY_CLEAR THEN
            'as in the original: CLEAR cancels the item picked, or razzes if none is
            IF registered_command(p) = KEY_NOTHING THEN
                GOSUB invalid_key_press
                RETURN
            END IF
            registered_command(p) = KEY_NOTHING
        ELSEIF key_pressed(p) = KEY_CURSOR_SELECT THEN
            'check if cursor on boat that player owns, and if so, select the boat!
            GOSUB attempt_to_select_boat
        END IF
    ELSE 'catch-all for both boat types which can be handled the same
        IF key_pressed(p) = KEY_CURSOR_SELECT THEN
            IF current_form(p) = FORM_DYING_PT_BOAT OR current_form(p) = FORM_DYING_FISHING_BOAT THEN
                GOSUB invalid_key_press 'a sinking boat can't be parked (the original razzes)
            ELSE
                GOSUB attempt_to_switch_to_cursor
            END IF
        ELSEIF key_pressed(p) = KEY_NOTHING THEN 'need to check this or when releasing KEY_CURSOR_SELECT logic flows into invalid_key_press case
            p = p 'noop
        ELSE
            GOSUB invalid_key_press
        END IF
    END IF

    last_num_key_pressed(p) = key_pressed(p)
END 

'''
'attempt to select a boat at the current cursor location (p_cur_x and p_cur_y)
'must match player
'if cursor not at a boat of matching player, then invalid selection
'PRECONDITIONS:
'   p is set
'PARAMETERS:
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is tbe top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is tbe top-left pixel of the cursor)
'RETURNS:
    '#cur_f new card if a boat is selected (p index)
    'current_form (p index)
    'cur_x: if boat is selected, this is the upper left pixel coordinate of the boat location, x dim (p index)
    'cur_y: if boat is selected, this is the upper left pixel coordinate of the boat location, y dim (p index)
    'last_cur_x: needs to be set for the "snap" when boat is selected, else if collision we will go back to cursor location (p index)
    'last_cur_y: see above (p index)
'MODIFIES:
    'backtab to remove boat from location
attempt_to_select_boat:  PROCEDURE
    GOSUB can_select_boat_at_cursor

    DIM get_boat_type_at_cursor_result

    IF result = 1 THEN
         'change form and remove boat from map and have fun!
        GOSUB get_boat_type_at_cursor
        current_form(p) = get_boat_type_at_cursor_result
        other_current_form(p XOR 1) = current_form(p)
        #backtab(map_index) = #backtab(map_index) AND #COLOR_STACK_BG_SHIFT 'water, keeping the background bit (see set_boat)
        IF pt_damaged(p) = map_index THEN 'a damaged parked PT boat stays damaged, steered (see pirate_bounty_tic)
            pt_damaged(p) = PT_DAMAGED_STEERED
        END IF
        '"snap" current coordinates into place so that boat is not skewed - place at the top-left of selected "tile"
        'TODO: might want to move this map math to map.bas
        cur_x(p) = (map_index % 20 + 1) * 8
        cur_y(p) = (map_index / 20 + 1) * 8
        last_cur_x(p) = cur_x(p)
        last_cur_y(p) = cur_y(p)
        boat_edge_state(p) = mirror_x(p) * BOAT_EDGE_FACING_LEFT 'a new boat isn't waiting or blocked, and faces where it faces (see check_boat_land_edge)

        IF current_form(p) = FORM_FISHING_BOAT THEN
            #cur_f(p) = (#cur_f(p) AND $F807) OR (CARD_NUM_FISHING_BOAT * CARD_MULT) 'AND F807 wipes all the card bits, then OR the fishing boat bits in
        ELSEIF current_form(p) = FORM_PT_BOAT THEN
            #cur_f(p) = (#cur_f(p) AND $F807) OR (CARD_NUM_PT_BOAT * CARD_MULT) 'AND F807 wipes all the card bits, then OR the PT boat bits in
        ELSE
            'SHOULDN'T GET HERE!
            PRINT AT 8 COLOR player_color(p), "WUT"
        END IF 
    ELSE
        GOSUB invalid_key_press
    END IF
END

'''
'attempt_to_switch_to_cursor - must already be in boat form
'PRECONDITIONS:
    'p is set
'PARAMETERS:
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is tbe top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is tbe top-left pixel of the cursor)
    'color_low_bits: item-per-player array: for use in setting card to a new one if necessary
    'current_form item-per-player array
'RETURNS:
    'current_form (p index)
    'cur_x: if boat is selected, this is the upper left pixel coordinate of the boat location, x dim (p index)
    'cur_y: if boat is selected, this is the upper left pixel coordinate of the boat location, y dim (p index)
    '#cur_f: card for the current form (p index)
'MODIFIES:
    'backtab to set boat at location
attempt_to_switch_to_cursor:  PROCEDURE
    GOSUB can_leave_boat_at_cursor

    IF result = 0 THEN
        GOSUB invalid_key_press
        RETURN 
    END IF

    building_index = 6 + current_form(p) 'a bit hacky but the form should be 1 or 2, add 6 offsets properly for boats
    current_form(p) = FORM_CURSOR
    other_current_form(p XOR 1) = FORM_CURSOR
    boat_edge_state(p) = 0 'the cursor isn't waiting or blocked (see check_boat_land_edge)
    #cur_f(p) = (#cur_f(p) AND #NEGATE_CARDNUM_BITS) OR (CARD_NUM_CURSOR * CARD_MULT) 'keeps the color, including bit 12 for colors 8-15

    GOSUB get_map_index_at_cursor 

    map_index_to_set_boat_at = map_index

    GOSUB set_boat
    IF pt_damaged(p) = PT_DAMAGED_STEERED THEN 'a damaged PT boat stays damaged, parked (see pirate_bounty_tic)
        pt_damaged(p) = map_index_to_set_boat_at
    END IF
END

'PROCEDURE can_select_boat_at_cursor: helper function to check if can select a boat at a given location
    'considers:
        'tile that cursor is most overlapping with
        'owner of the boat
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'registered_command: item-per-player array
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is the top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is the top-left pixel of the cursor)
'RETURNS:
    'result: 0 if cannot select boat, 1 if can select boat (the shared result variable; see init.bas)
can_select_boat_at_cursor:    PROCEDURE
    GOSUB get_map_index_at_cursor
    GOSUB get_boat_ownership

    IF get_boat_ownership_result = p THEN
        result = 1
        RETURN
    END IF
    result = 0
END

'''
'PROCEDURE can_leave_boat_at_cursor: helper function to check if can build buildings at a given location
    'considers: whether the most overlapped tile has a boat.
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'registered_command: item-per-player array
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is the top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is the top-left pixel of the cursor)
'RETURNS:
    'result: 0 if cannot select boat, 1 if can select boat (the shared result variable; see init.bas)
can_leave_boat_at_cursor:    PROCEDURE
    GOSUB get_boat_type_at_cursor

    IF get_boat_type_at_cursor_result = FORM_PT_BOAT OR get_boat_type_at_cursor_result = FORM_FISHING_BOAT THEN
        result = 0
        RETURN
    END IF

    result = 1
END

'''
'PROCEDURE get_boat_type_at_cursor: helper function to check which boat type is at the tile indicated by the given coordinates
'PARAMETERS:
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is the top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is the top-left pixel of the cursor)
'RETURNS:
    'get_boat_type_at_cursor_result: returns FORM_PT_BOAT or FORM_FISHING_BOAT or something else if no boat is there
get_boat_type_at_cursor:    PROCEDURE
    GOSUB get_map_index_at_cursor
    'TODO document the formula below
    get_boat_type_at_cursor_result = (((#backtab(map_index) AND NOT 7) - CARD_BASELINE) / CARD_MULT) - CARD_NUM_BUILD - 6
END

'''

'would like to move the build-related functions to build.bas
'but they don't work positioned there - lol. figure out why (TODO)

'PROCEDURE place_rebel: puts a rebel on other_p's island, on a random square it can go to (see select_rebel_index). if it
'   lands on a building, the building is destroyed (crumbling first, if FEATURE_BUILDING_ANIMS is on); the rebel may then
'   materialize there (if FEATURE_REBEL_ANIM is on). used for a rebel bought with the 7 key, on the opponent's island,
'   and for one from the end of a turn, on the player's own (see end-turn.bas), as the original does for both
'PRECONDITIONS:
'   other_p is set
'   #backtab has been loaded with map
'RETURNS:
'   ret_select_rebel_index: the square, or BACKTAB_OUT_OF_BOUNDS_INDEX if there's nowhere it can go (then nothing is done)
'MODIFIES:
'   #backtab; map_index, building_index, result
place_rebel:    PROCEDURE
    GOSUB select_rebel_index
    IF ret_select_rebel_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
        RETURN
    END IF
    map_index = ret_select_rebel_index
    building_index = KEY_REBEL - 1

    IF result THEN 'the rebel lands on a building, destroying it
        GOSUB play_sfx_smite

        IF #feature_flags AND FEATURE_BUILDING_ANIMS THEN
            GOSUB start_rebel_destroy_building_anim 'it crumbles, then the rebel materializes (if FEATURE_REBEL_ANIM), and is set when it's done
            RETURN
        END IF
    END IF

    'the rebel is set right away, on an empty square or over the building; then it may materialize there
    GOSUB set_building
    IF #feature_flags AND FEATURE_REBEL_ANIM THEN
        map_index = ret_select_rebel_index 'set_building moves map_index along to check the cards after it
        GOSUB start_rebel_materialize_anim
    END IF
END

'builds the building at cursor location, or a boat at the dock (or auto-adjusted close-to-dock location)
'PRECONDITIONS:
    'p is set
'PARAMETERS:
    'registered_command: 
    '#money: 
    'dock_map_index: item-per-player array: index of current player's dock in case a dock is being built
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is tbe top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is tbe top-left pixel of the cursor)
'POSTCONDITIONS:
    'none
'RETURNS:
    '#money - subtracted from by the cost of thing to build (for p index)
'MODIFIES:
    '#backtab to create building or boat
'validates whether location is valid, i.e. no preexisting building exists and checks ownership
'assumes that having enough money (#p_money) has already been checked
'deducts money from #p_money; after calling this, caller must set #p[1|2]_money accordingly
build:  PROCEDURE
    'any building case
    building_index = registered_command(p) - 1
    IF registered_command(p) >= KEY_FORT AND registered_command(p) <= KEY_HOUSE THEN 
        IF #feature_flags AND FEATURE_BUILDING_UPGRADES THEN
            GOSUB upgrade_at_cursor 'a crop or house on a crop or house: an upgrade
            IF result THEN
                RETURN
            END IF
        END IF
        GOSUB can_build_at_cursor
        IF result THEN
            #money(p) = #money(p) - build_costs(building_index)         
            GOSUB set_building
        ELSE
            GOSUB invalid_key_press
        END IF
    ELSEIF registered_command(p) = KEY_REBEL THEN
        IF absent_player <> NO_ABSENT_PLAYER THEN 'solo play: there's no opponent to send one to
            GOSUB invalid_key_press
            RETURN
        END IF
        GOSUB place_rebel 'on the opponent's island (other_p)
        IF ret_select_rebel_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN 'nowhere on the opponent's island the rebel can go
            GOSUB invalid_key_press
            RETURN
        END IF
        '#money(p) = #money(p) - build_costs(building_index)
    ELSEIF registered_command(p) = KEY_PT_BOAT OR registered_command(p) = KEY_FISHING_BOAT THEN
        GOSUB can_build_at_dock

        IF result THEN
            #money(p) = #money(p) - build_costs(building_index)
            map_index_to_set_boat_at = dock_map_index(p)
            GOSUB set_boat
        END IF
    ELSE 'wtf case
        ASM NOP
    END IF
END

'PROCEDURE upgrade_at_cursor: with FEATURE_BUILDING_UPGRADES, building a crop on a crop, or a house on a house, on the
'   player's own land, upgrades it to level 2 (CARD_NUM_CROPS_2 or CARD_NUM_HOUSE_2: a level 2 crop counts as 2 crops,
'   and a level 2 house as 2 houses, at the end of a turn; see count_buildings). it costs the same as building one
'PRECONDITIONS:
'   p is set; registered_command(p) is a building's key; the player can afford it (see process_key_press)
'RETURNS:
'   result: 1 if it was upgraded (then the money is paid, and the sound plays), 0 if there's nothing here to upgrade
'MODIFIES:
'   #backtab at the square; map_index
upgrade_at_cursor:  PROCEDURE
    result = 0
    IF registered_command(p) <> KEY_CROPS THEN
        IF registered_command(p) <> KEY_HOUSE THEN
            RETURN
        END IF
    END IF
    GOSUB get_map_index_at_cursor
    GOSUB get_map_ownership
    IF map_ownership_result <> p THEN
        RETURN
    END IF

    'the same thing, level 1, has to be there: its card (with the GRAM bit, so status bar text can't match)
    IF registered_command(p) = KEY_CROPS THEN
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) <> (CARD_BASELINE + CARD_NUM_CROPS * CARD_MULT) THEN
            RETURN
        END IF
        #backtab(map_index) = (#backtab(map_index) AND #NEGATE_CARDNUM_BITS) OR (CARD_NUM_CROPS_2 * CARD_MULT) 'the same color and color stack bit
    ELSE
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) <> (CARD_BASELINE + CARD_NUM_HOUSE * CARD_MULT) THEN
            RETURN
        END IF
        #backtab(map_index) = (#backtab(map_index) AND #NEGATE_CARDNUM_BITS) OR (CARD_NUM_HOUSE_2 * CARD_MULT)
    END IF
    #money(p) = #money(p) - build_costs(registered_command(p) - 1)
    GOSUB play_sfx_upgrade
    result = 1
END

'PROCEDURE can_build_at_cursor: helper function to check if can build buildings at a given location
    'considers:
        'tile that cursor is most overlapping with
        'owner of that tile
        'whether command is for a building (e.g. a fort but not a PT Boat)
    'does not consider:
        'if player has enough money
    'does not actually create/set the building
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'registered_command: item-per-player array: command indicating what is being attempted to build (or other command)
    'cur_x: item-per-player array: map pixel in x dimension (practically speaking, this is tbe top-left pixel of the cursor)
    'cur_y: item-per-player array: map pixel in y dimension (practically speaking, this is tbe top-left pixel of the cursor)
'RETURNS:
    'result (1/0) (the shared result variable; see init.bas)
can_build_at_cursor:    PROCEDURE

    IF registered_command(p) >= KEY_FORT AND registered_command(p) <= KEY_HOUSE THEN 'any "building" i.e. not a boat/rebel, must be on land owned by player
        GOSUB get_map_index_at_cursor
        GOSUB get_map_ownership

        IF map_ownership_result = p THEN
            'verify no building preexists at location
            GOSUB has_building_or_rebel
            IF result = 0 THEN 'not IF NOT result: NOT is bitwise, so NOT 1 is $FFFE, which is still true
                result = 1
                RETURN
            END IF
        'ELSE
            'PRINT AT 8 COLOR player_color(p), "can-build-1c"
        END IF
    END IF
    result = 0
END

'does not consider cost
'has no setup/finish funcs
'PROCEDURE can_build_at_dock: helper function to check if can build boat at a given dock location
    'considers:
        'owner of that tile
        'whether command is for a boat (e.g. a PT boat or a fishing boat, but not a hospital, etc.)
    'does not consider:
        'if player has enough money
    'does not actually create/set the building
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'registered_command: item-per-player array: command indicating what is being attempted to build (or other command)
    'dock_map_index: item-per-player array: dock location (not pixels but "tile")
'RETURNS:
    'result (1/0) (the shared result variable; see init.bas)

can_build_at_dock:    PROCEDURE
    IF registered_command(p) = KEY_PT_BOAT OR registered_command(p) = KEY_FISHING_BOAT THEN    
        GOSUB is_dock_tile_occupied
        IF result = 1 THEN
            'PRINT AT 23 COLOR player_color(p), <.3>result
            result = 0
            RETURN
        END IF
        result = 1
        RETURN
    END IF
    result = 0
END

'PROCEDURE invalid_key_press: resets variables pertaining to an invalid key press
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'NONE
'RETURNS:
    'registered_command (p index)
    'last_num_key_pressed (p index)
invalid_key_press:  PROCEDURE
    registered_command(p) = KEY_NOTHING
    last_num_key_pressed(p) = KEY_NOTHING
    GOSUB play_sound_bzzt
END