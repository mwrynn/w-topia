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

'PROCEDURE game_params_screen: prompts for term of office (number of turns), then turn length (seconds per turn)
'   accepted digits and ENTER get a click; out of range values get a bzzt and the prompt starts over, like the original game:
'       bad term of office clears the whole screen
'       bad turn length clears only the lower half (term of office stays on screen)
'PRECONDITIONS:
'   none
'PARAMETERS:
'   none
'RETURNS:
'   turns_left: number of turns in the game
'   seconds_per_turn: length of each turn in seconds
'NOTES:
'   init must be called afterward, since it does the CLS and MODE for the game screen
game_params_screen:  PROCEDURE
    DIM params_is_valid
    DIM #params_number
    DIM params_input_pos, params_max_digits

    MODE 0, BLUE, BLUE, BLUE, BLUE

    'term of office
    DO
        CLS
        WAIT
        PRINT AT PARAMS_POS_TERM_PROMPT COLOR BLACK, "TERM OF OFFICE:"
        params_input_pos = PARAMS_POS_TERM_INPUT
        params_max_digits = PARAMS_TERM_MAX_DIGITS
        GOSUB get_params_number

        params_is_valid = (#params_number >= PARAMS_TERM_MIN) AND (#params_number <= PARAMS_TERM_MAX)
        IF params_is_valid = 0 THEN
            GOSUB play_sound_bzzt
        ELSE
            GOSUB play_sound_click
        END IF
    LOOP WHILE params_is_valid = 0

    turns_left = #params_number

    'turn length
    DO
        FOR i = PARAMS_POS_LOWER_HALF TO 239
            #backtab(i) = 0
        NEXT i
        PRINT AT PARAMS_POS_LENGTH_PROMPT COLOR BLACK, "TURN LENGTH:"
        params_input_pos = PARAMS_POS_LENGTH_INPUT
        params_max_digits = PARAMS_LENGTH_MAX_DIGITS
        GOSUB get_params_number

        params_is_valid = (#params_number >= PARAMS_LENGTH_MIN) AND (#params_number <= PARAMS_LENGTH_MAX)
        IF params_is_valid = 0 THEN
            GOSUB play_sound_bzzt
        ELSE
            GOSUB play_sound_click
        END IF
    LOOP WHILE params_is_valid = 0

    seconds_per_turn = #params_number

    'wait for release so that the ENTER press doesn't carry over into the game
    DO
        WAIT
    LOOP WHILE CONT <> 0
END

'PROCEDURE get_params_number: reads a number from the keypad of either controller, one digit at a time, until ENTER is pressed
'   each digit appears as it is entered; CLEAR erases what has been entered so far
'   digits beyond params_max_digits are ignored
'PRECONDITIONS:
'   none
'PARAMETERS:
'   params_input_pos: screen position of the 3-wide right-aligned field to show the number in
'   params_max_digits: max number of digits that may be entered
'RETURNS:
'   #params_number: the number entered (0 if ENTER pressed with no digits)
get_params_number:  PROCEDURE
    DIM params_n_digits
    DIM params_key, params_last_key
    DIM params_entered

    #params_number = 0
    params_n_digits = 0
    params_entered = 0

    GOSUB get_params_key_press
    params_last_key = params_key 'so that a key still held from before (e.g. ENTER for the previous prompt) is not taken as a new press

    DO
        WAIT
        GOSUB get_params_key_press

        IF params_key <> params_last_key THEN 'only act on a new key press
            IF params_key <= 9 THEN
                IF params_n_digits < params_max_digits THEN
                    #params_number = #params_number * 10 + params_key
                    params_n_digits = params_n_digits + 1
                    PRINT AT params_input_pos COLOR BLACK, <.3>#params_number
                    GOSUB play_sound_click
                END IF
            ELSEIF params_key = KEY_CLEAR THEN
                #params_number = 0
                params_n_digits = 0
                PRINT AT params_input_pos COLOR BLACK, "   "
                GOSUB play_sound_click
            ELSEIF params_key = KEY_ENTER THEN
                params_entered = 1
            END IF

            params_last_key = params_key
        END IF
    LOOP WHILE params_entered = 0
END

'PROCEDURE get_params_key_press: gets the key pressed on either controller's keypad (the original game takes input from either)
'PRECONDITIONS:
'   none
'PARAMETERS:
'   none
'RETURNS:
'   params_key: 0-9 for numbers, 10=clear, 11=enter, 12=nothing pressed
get_params_key_press:   PROCEDURE
    params_key = CONT1.key
    IF params_key = KEY_NOTHING THEN
        params_key = CONT2.key
    END IF
END
