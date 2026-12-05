'********************************************
'*              game-params.bas             *
'********************************************
'*                                          *
'*  screen for entering game parameters     *
'*  (term of office, turn length) before    *
'*  the game starts; matches the original   *
'*  game's parameter screen                 *
'*                                          *
'********************************************

'screen positions (row*20 + col), same as the original game
CONST PARAMS_POS_TERM_PROMPT   = 41  'row 2, col 1
CONST PARAMS_POS_TERM_INPUT    = 88  'row 4, col 8: 3-wide right-aligned field, so digits end at col 10 like the original
CONST PARAMS_POS_LENGTH_PROMPT = 121 'row 6, col 1
CONST PARAMS_POS_LENGTH_INPUT  = 168 'row 8, col 8: 3-wide right-aligned field, so digits end at col 10 like the original
CONST PARAMS_POS_LOWER_HALF    = 120 'row 6, col 0: start of area cleared when turn length is re-entered

'valid ranges, same as the original game
CONST PARAMS_TERM_MIN = 1
CONST PARAMS_TERM_MAX = 50
CONST PARAMS_TERM_MAX_DIGITS = 2
CONST PARAMS_LENGTH_MIN = 30
CONST PARAMS_LENGTH_MAX = 120
CONST PARAMS_LENGTH_MAX_DIGITS = 3

'relaxed ranges, for both, when FEATURE_RELAXED_TURNS is on (see options.bas): up to 255, since turns_left and
'seconds_per_turn are 8-bit
CONST PARAMS_RELAXED_MIN = 1
CONST PARAMS_RELAXED_MAX = 255
CONST PARAMS_RELAXED_MAX_DIGITS = 3

'to save memory, this screen borrows variables from the game that aren't in use yet (init sets them all up for the game
'afterward), like the title screen does:
'   key_pressed(0): key pressed (see get_params_key_press)
'   last_num_key_pressed(0): key pressed the frame before
'   dying_boat_backtab_index: screen position of the 3-wide right-aligned field to show the number in
'   registered_command(0): max number of digits that may be entered
'   backtab_anim_frame: number of digits entered so far
'   backtab_anim_frame_timer: 1 once ENTER is pressed
'   seconds_left: 1 if the number entered is in range
'   #score(PARAMS_NUMBER_INDEX): the number entered
CONST PARAMS_NUMBER_INDEX = 0

'PROCEDURE game_params_screen: prompts for term of office (number of turns, unless FEATURE_PLAY_N_TURNS is off), then turn
'   length (seconds per turn)
'   the ranges are the original game's, or 1 to 255 for both if FEATURE_RELAXED_TURNS is on
'   accepted digits and ENTER get a click; out of range values get a bzzt and the prompt starts over, like the original game:
'       bad term of office clears the whole screen
'       bad turn length clears only the lower half (term of office stays on screen)
'PRECONDITIONS:
'   #feature_flags is set (see init_feature_flags)
'PARAMETERS:
'   none
'RETURNS:
'   turns_left: number of turns in the game
'   seconds_per_turn: length of each turn in seconds
'NOTES:
'   init must be called afterward, since it does the CLS and MODE for the game screen
game_params_screen:  PROCEDURE
    MODE 0, BLUE, BLUE, BLUE, BLUE

    'term of office, unless the game doesn't last a number of turns (see FEATURE_PLAY_N_TURNS)
    IF #feature_flags AND FEATURE_PLAY_N_TURNS THEN
        DO
            CLS
            GOSUB update_sfx 'sounds play in the background (e.g. the bzzt that started this prompt over)
            WAIT
            PRINT AT PARAMS_POS_TERM_PROMPT COLOR BLACK, "TERM OF OFFICE:"
            dying_boat_backtab_index = PARAMS_POS_TERM_INPUT
            IF #feature_flags AND FEATURE_RELAXED_TURNS THEN
                registered_command(0) = PARAMS_RELAXED_MAX_DIGITS
            ELSE
                registered_command(0) = PARAMS_TERM_MAX_DIGITS
            END IF
            GOSUB get_params_number

            IF #feature_flags AND FEATURE_RELAXED_TURNS THEN
                seconds_left = (#score(PARAMS_NUMBER_INDEX) >= PARAMS_RELAXED_MIN) AND (#score(PARAMS_NUMBER_INDEX) <= PARAMS_RELAXED_MAX)
            ELSE
                seconds_left = (#score(PARAMS_NUMBER_INDEX) >= PARAMS_TERM_MIN) AND (#score(PARAMS_NUMBER_INDEX) <= PARAMS_TERM_MAX)
            END IF
            IF seconds_left = 0 THEN
                GOSUB play_sound_bzzt
            ELSE
                GOSUB play_sound_click
            END IF
        LOOP WHILE seconds_left = 0

        turns_left = #score(PARAMS_NUMBER_INDEX)
        turns_in_term = turns_left 'kept, for the Wompus (see wompus_caught)
    ELSE
        CLS
        WAIT 'MODE takes effect at the next frame, from IntyBASIC's _color variable, which PRINT COLOR changes right away; so wait before any PRINT
        turns_left = 0 'not used for now: the game can't end without a term of office yet
    END IF

    'turn length
    DO
        FOR i = PARAMS_POS_LOWER_HALF TO 239
            #backtab(i) = 0
        NEXT i
        PRINT AT PARAMS_POS_LENGTH_PROMPT COLOR BLACK, "TURN LENGTH:"
        dying_boat_backtab_index = PARAMS_POS_LENGTH_INPUT
        registered_command(0) = PARAMS_LENGTH_MAX_DIGITS 'same as PARAMS_RELAXED_MAX_DIGITS
        GOSUB get_params_number

        IF #feature_flags AND FEATURE_RELAXED_TURNS THEN
            seconds_left = (#score(PARAMS_NUMBER_INDEX) >= PARAMS_RELAXED_MIN) AND (#score(PARAMS_NUMBER_INDEX) <= PARAMS_RELAXED_MAX)
        ELSE
            seconds_left = (#score(PARAMS_NUMBER_INDEX) >= PARAMS_LENGTH_MIN) AND (#score(PARAMS_NUMBER_INDEX) <= PARAMS_LENGTH_MAX)
        END IF
        IF seconds_left = 0 THEN
            GOSUB play_sound_bzzt
        ELSE
            GOSUB play_sound_click
        END IF
    LOOP WHILE seconds_left = 0

    seconds_per_turn = #score(PARAMS_NUMBER_INDEX)

    'wait for release so that the ENTER press doesn't carry over into the game
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
END

'PROCEDURE get_params_number: reads a number from the keypad of either controller, one digit at a time, until ENTER is pressed
'   each digit appears as it is entered; CLEAR erases what has been entered so far
'   digits beyond registered_command(0) are ignored
'PRECONDITIONS:
'   none
'PARAMETERS:
'   dying_boat_backtab_index: screen position of the 3-wide right-aligned field to show the number in
'   registered_command(0): max number of digits that may be entered
'RETURNS:
'   #score(PARAMS_NUMBER_INDEX): the number entered (0 if ENTER pressed with no digits)
get_params_number:  PROCEDURE
    #score(PARAMS_NUMBER_INDEX) = 0
    backtab_anim_frame = 0
    backtab_anim_frame_timer = 0

    GOSUB get_params_key_press
    last_num_key_pressed(0) = key_pressed(0) 'so that a key still held from before (e.g. ENTER for the previous prompt) is not taken as a new press

    DO
        GOSUB update_sfx
        WAIT
        GOSUB get_params_key_press

        IF key_pressed(0) <> last_num_key_pressed(0) THEN 'only act on a new key press
            IF key_pressed(0) <= 9 THEN
                IF backtab_anim_frame < registered_command(0) THEN
                    #score(PARAMS_NUMBER_INDEX) = #score(PARAMS_NUMBER_INDEX) * 10 + key_pressed(0)
                    backtab_anim_frame = backtab_anim_frame + 1
                    PRINT AT dying_boat_backtab_index COLOR BLACK, <.3>#score(PARAMS_NUMBER_INDEX)
                    GOSUB play_sound_click
                END IF
            ELSEIF key_pressed(0) = KEY_CLEAR THEN
                #score(PARAMS_NUMBER_INDEX) = 0
                backtab_anim_frame = 0
                PRINT AT dying_boat_backtab_index COLOR BLACK, "   "
                GOSUB play_sound_click
            ELSEIF key_pressed(0) = KEY_ENTER THEN
                backtab_anim_frame_timer = 1
            END IF

            last_num_key_pressed(0) = key_pressed(0)
        END IF
    LOOP WHILE backtab_anim_frame_timer = 0
END

'PROCEDURE get_params_key_press: gets the key pressed on either controller's keypad (the original game takes input from either)
'PRECONDITIONS:
'   none
'PARAMETERS:
'   none
'RETURNS:
'   key_pressed(0): 0-9 for numbers, 10=clear, 11=enter, 12=nothing pressed
get_params_key_press:   PROCEDURE
    key_pressed(0) = CONT1.key
    IF key_pressed(0) = KEY_NOTHING THEN
        key_pressed(0) = CONT2.key
    END IF
END
