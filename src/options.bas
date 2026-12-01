'********************************************
'*                options.bas               *
'********************************************
'*                                          *
'*  options screen, shown before the        *
'*  parameters screen if 0 is pressed on    *
'*  the title screen: a list of features    *
'*  to turn on or off (#feature_flags),     *
'*  with a help screen for each             *
'*                                          *
'********************************************

'screen positions (row*20 + col)
CONST OPTIONS_POS_TITLE = 6      'row 0, col 6
CONST OPTIONS_POS_FIRST_ROW = 40 'row 2: the first option's row; each option is a row: cursor at col 0, name at col 2, value at col 17
CONST OPTIONS_POS_HINT = 221     'row 11, col 1
CONST OPTIONS_POS_HELP_TEXT = 40 'row 2: the help screen's text
CONST OPTIONS_POS_HELP_HINT = 221 'row 11, col 1
CONST OPTIONS_N_ROWS = 8 'how many options fit on the screen (rows 2-9); if there are more, the list scrolls
CONST OPTIONS_POS_SCROLL_UP = 29    'row 1, col 9: arrow shown when there are options above the top row
CONST OPTIONS_POS_SCROLL_DOWN = 209 'row 10, col 9: arrow shown when there are options below the bottom row

'the options, in order (each is a row; see draw_options). the last one, DONE, leaves the screen
CONST OPTIONS_N = 13
CONST OPTIONS_DONE = OPTIONS_N - 1

'what kind of value each option has
CONST OPTIONS_KIND_FLAG = 0   'a feature flag, YES or NO
CONST OPTIONS_KIND_PLAYER = 1 'a feature flag for whether a player is a human or the computer, HUM or CPU
CONST OPTIONS_KIND_COLOR = 2  'a player's color, shown as a block in that color
CONST OPTIONS_KIND_DONE = 3   'leaves the screen
options_kind:
    DATA OPTIONS_KIND_PLAYER, OPTIONS_KIND_PLAYER, OPTIONS_KIND_COLOR, OPTIONS_KIND_COLOR
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_DONE

'for a flag or player option, its feature flag bit (see the FEATURE_ constants in const-game-misc.bas); for a color
'option, its player; 0 for DONE
options_value_info:
    DATA FEATURE_PLAYER_1_CPU, FEATURE_PLAYER_2_CPU, 0, 1
    DATA FEATURE_RELAXED_TURNS, FEATURE_BUILDING_ANIMS, FEATURE_BUILDING_UPGRADES, FEATURE_WOMPUS, FEATURE_PIRATE_BOUNTY
    DATA FEATURE_SUPER_PIRATES, FEATURE_SPECIAL_EVENTS, FEATURE_DANGEROUS_COASTS, 0

'the colors a player can be, in the order they cycle through. only colors 0-7: the status bar shows each player's numbers in
'their color, and colors 8-15 don't work on GROM text in color stack mode; and boats' owners are found by the low 3 color
'bits (see get_boat_ownership). no blue or tan, since those are the sea and the land
CONST OPTIONS_N_COLORS = 6
options_colors:
    DATA BLACK, RED, DARK_GREEN, GREEN, YELLOW, WHITE

CONST OPTIONS_CARD_COLOR_BLOCK = 95 'GROM card 95 is a solid block, for showing a color

'input on the options screen (see get_options_input)
CONST OPTIONS_INPUT_NONE = 0
CONST OPTIONS_INPUT_UP = 1     'disc up: highlight the option above
CONST OPTIONS_INPUT_DOWN = 2   'disc down: highlight the option below
CONST OPTIONS_INPUT_TOGGLE = 3 'disc right or a side button: change the highlighted option (the next color, for a color), or leave, on DONE
CONST OPTIONS_INPUT_PREV = 4   'disc left: same, but the previous color, for a color
CONST OPTIONS_INPUT_HELP = 5   'CLEAR: the help screen for the highlighted option
CONST OPTIONS_INPUT_DONE = 6   'ENTER: leave, same as choosing DONE

'to save memory, this screen borrows variables from the game that aren't in use yet (init sets them all up for the game
'afterward), like the title and parameters screens do:
'   backtab_anim_frame: the highlighted option
'   backtab_anim_frame_timer: the option on the top row (more than OPTIONS_N_ROWS options scroll)
'   seconds_left: this frame's input (see get_options_input)
'   dying_boat_backtab_index: the frame before's input
'   registered_command(0): 1 once DONE is chosen
'   key_pressed(0): key pressed (see get_params_key_press)

'PROCEDURE options_screen: lets the player turn features on or off (see the FEATURE_ constants in const-game-misc.bas)
'   and choose each player's color. disc up and down move the highlight (the list scrolls if it doesn't fit); disc left
'   or right, or a side button, change the highlighted option; CLEAR shows what it does; ENTER or DONE leaves
'PRECONDITIONS:
'   #feature_flags and player_color are set (see init_feature_flags, init_player_default_colors)
'PARAMETERS:
'   none
'RETURNS:
'   #feature_flags, player_color
options_screen: PROCEDURE
    backtab_anim_frame = 0
    backtab_anim_frame_timer = 0
    GOSUB draw_options_screen

    GOSUB get_options_input
    dying_boat_backtab_index = seconds_left 'so that something still held (e.g. the 0 from the title screen) is not taken as a new press

    registered_command(0) = 0
    DO
        GOSUB update_sfx
        WAIT
        GOSUB get_options_input

        IF seconds_left <> dying_boat_backtab_index THEN 'only act on a new press
            IF seconds_left = OPTIONS_INPUT_UP THEN
                IF backtab_anim_frame > 0 THEN
                    backtab_anim_frame = backtab_anim_frame - 1
                    IF backtab_anim_frame < backtab_anim_frame_timer THEN 'scroll up
                        backtab_anim_frame_timer = backtab_anim_frame
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_DOWN THEN
                IF backtab_anim_frame < OPTIONS_DONE THEN
                    backtab_anim_frame = backtab_anim_frame + 1
                    IF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scroll down
                        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_TOGGLE OR seconds_left = OPTIONS_INPUT_PREV THEN
                IF options_kind(backtab_anim_frame) = OPTIONS_KIND_DONE THEN
                    registered_command(0) = 1
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN
                    GOSUB change_player_color
                    GOSUB draw_options
                ELSE 'a flag or player option
                    #feature_flags = #feature_flags XOR options_value_info(backtab_anim_frame)
                    GOSUB draw_options
                END IF
                GOSUB play_sound_click
            ELSEIF seconds_left = OPTIONS_INPUT_DONE THEN
                registered_command(0) = 1
                GOSUB play_sound_click
            ELSEIF seconds_left = OPTIONS_INPUT_HELP THEN
                IF backtab_anim_frame <> OPTIONS_DONE THEN
                    GOSUB play_sound_click
                    GOSUB options_help_screen
                    GOSUB draw_options_screen
                    GOSUB get_options_input
                END IF
            END IF

            dying_boat_backtab_index = seconds_left
        END IF
    LOOP WHILE registered_command(0) = 0
END

'PROCEDURE draw_options_screen: draws the whole options screen
'PRECONDITIONS:
'   backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options_screen:    PROCEDURE
    MODE 0, BLUE, BLUE, BLUE, BLUE 'same as the parameters screen
    WAIT 'MODE takes effect at the next frame, from IntyBASIC's _color variable, which PRINT COLOR changes right away; so wait before any PRINT
    CLS
    PRINT AT OPTIONS_POS_TITLE COLOR TAN, "OPTIONS" 'tan, like the land
    PRINT AT OPTIONS_POS_HINT COLOR TAN, "CLR=HELP ENTR=DONE"
    GOSUB draw_options
END

'PROCEDURE draw_options: draws the rows of options, with the highlighted one in white and the cursor next to it, and
'   arrows above and below the list if it scrolls that way
'PRECONDITIONS:
'   backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options:   PROCEDURE
    'scroll arrows, in tan like the title: GROM cards 96 and 97 side by side are a small triangle pointing up (at the bottom
    'of the cards, next to the list), and 98 and 99 one pointing down (at the top of the cards)
    IF backtab_anim_frame_timer > 0 THEN
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "\96\97"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "  "
    END IF
    IF backtab_anim_frame_timer + OPTIONS_N_ROWS < OPTIONS_N THEN
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "\98\99"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "  "
    END IF

    FOR i = 0 TO (OPTIONS_N_ROWS - 1)
        'tmp1 is the option on this row; tmp2 is the row's screen position; tmp3 is its color
        tmp1 = backtab_anim_frame_timer + i
        tmp2 = OPTIONS_POS_FIRST_ROW + i * 20

        IF tmp1 >= OPTIONS_N THEN 'past the last option
            PRINT AT tmp2 COLOR BLACK, "                    "
        ELSE
            IF tmp1 = backtab_anim_frame THEN
                tmp3 = WHITE
                PRINT AT tmp2 COLOR WHITE, ">"
            ELSE
                tmp3 = BLACK
                PRINT AT tmp2 COLOR BLACK, " "
            END IF

            'names are padded to 15 characters (columns 2-16), so a scrolled row doesn't keep the end of a longer name
            IF tmp1 = 0 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 1       "
            ELSEIF tmp1 = 1 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 2       "
            ELSEIF tmp1 = 2 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 1 COLOR "
            ELSEIF tmp1 = 3 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 2 COLOR "
            ELSEIF tmp1 = 4 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "RELAXED TURNS  "
            ELSEIF tmp1 = 5 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BUILDING ANIMS "
            ELSEIF tmp1 = 6 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BLDG UPGRADES  "
            ELSEIF tmp1 = 7 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "WOMPUS         "
            ELSEIF tmp1 = 8 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PIRATE BOUNTY  "
            ELSEIF tmp1 = 9 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "SUPER PIRATES  "
            ELSEIF tmp1 = 10 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "SPECIAL EVENTS "
            ELSEIF tmp1 = 11 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "DANGER COASTS  "
            ELSE
                PRINT AT tmp2 + 2 COLOR tmp3, "DONE           "
            END IF

            'the value, in columns 17-19
            IF options_kind(tmp1) = OPTIONS_KIND_FLAG THEN
                IF #feature_flags AND options_value_info(tmp1) THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, "YES"
                ELSE
                    PRINT AT tmp2 + 17 COLOR tmp3, "NO "
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_PLAYER THEN
                IF #feature_flags AND options_value_info(tmp1) THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, "CPU"
                ELSE
                    PRINT AT tmp2 + 17 COLOR tmp3, "HUM"
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_COLOR THEN
                PRINT AT tmp2 + 17 COLOR BLACK, "   "
                #backtab(tmp2 + 18) = OPTIONS_CARD_COLOR_BLOCK * CARD_MULT + player_color(options_value_info(tmp1)) 'a block in the player's color
            ELSE 'DONE has no value
                PRINT AT tmp2 + 17 COLOR tmp3, "   "
            END IF
        END IF
    NEXT i
END

'PROCEDURE change_player_color: changes the highlighted color option's player to the next color in options_colors (or the
'   previous, for OPTIONS_INPUT_PREV), skipping the other player's color, since boats' owners are found by their color
'PRECONDITIONS:
'   backtab_anim_frame is a color option and seconds_left is OPTIONS_INPUT_TOGGLE or OPTIONS_INPUT_PREV (borrowed; see above)
'RETURNS:
'   player_color for that player
change_player_color:    PROCEDURE
    'tmp1 is the player; tmp2 is the position of their color in options_colors
    tmp1 = options_value_info(backtab_anim_frame)
    tmp2 = 0
    FOR i = 0 TO (OPTIONS_N_COLORS - 1)
        IF options_colors(i) = player_color(tmp1) THEN
            tmp2 = i
        END IF
    NEXT i

    DO
        IF seconds_left = OPTIONS_INPUT_PREV THEN
            IF tmp2 = 0 THEN
                tmp2 = OPTIONS_N_COLORS - 1
            ELSE
                tmp2 = tmp2 - 1
            END IF
        ELSE
            IF tmp2 = OPTIONS_N_COLORS - 1 THEN
                tmp2 = 0
            ELSE
                tmp2 = tmp2 + 1
            END IF
        END IF
    LOOP WHILE options_colors(tmp2) = player_color(tmp1 XOR 1)

    player_color(tmp1) = options_colors(tmp2)
END

'PROCEDURE get_options_input: gets this frame's input on the options screen, from either controller
'   keypad keys are checked first, then side buttons, then the disc (same decoding as move_cursor)
'PRECONDITIONS:
'   none
'RETURNS:
'   seconds_left (borrowed; see above): one of the OPTIONS_INPUT_ constants
get_options_input:  PROCEDURE
    GOSUB get_params_key_press
    IF key_pressed(0) = KEY_ENTER THEN
        seconds_left = OPTIONS_INPUT_DONE
        RETURN
    END IF
    IF key_pressed(0) = KEY_CLEAR THEN
        seconds_left = OPTIONS_INPUT_HELP
        RETURN
    END IF
    seconds_left = OPTIONS_INPUT_NONE
    IF key_pressed(0) <> KEY_NOTHING THEN 'other keys do nothing here
        RETURN
    END IF

    'tmp1 is both controllers' input
    tmp1 = CONT
    IF (tmp1 AND $E0) = SIDE_BUTTON_TOP OR (tmp1 AND $E0) = SIDE_BUTTON_LEFT_BOTTOM OR (tmp1 AND $E0) = SIDE_BUTTON_RIGHT_BOTTOM THEN
        seconds_left = OPTIONS_INPUT_TOGGLE
    ELSEIF (tmp1 AND $E0) = 0 AND (tmp1 AND $1F) <> 0 THEN 'the disc
        IF direction_offset_y(tmp1 AND $1F) < 0 THEN
            seconds_left = OPTIONS_INPUT_UP
        ELSEIF direction_offset_y(tmp1 AND $1F) > 0 THEN
            seconds_left = OPTIONS_INPUT_DOWN
        ELSEIF direction_offset_x(tmp1 AND $1F) < 0 THEN
            seconds_left = OPTIONS_INPUT_PREV
        ELSEIF direction_offset_x(tmp1 AND $1F) > 0 THEN
            seconds_left = OPTIONS_INPUT_TOGGLE
        END IF
    END IF
END

'PROCEDURE options_help_screen: a full screen description of the highlighted option; any input goes back
'PRECONDITIONS:
'   backtab_anim_frame is the highlighted option (borrowed; see above), not DONE
'RETURNS:
'   nothing
options_help_screen:    PROCEDURE
    CLS

    'each line fits in the screen's 20 columns
    IF backtab_anim_frame = 0 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "PLAYER 1"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "WHETHER PLAYER 1 IS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "A HUMAN (HUM) OR THE"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMPUTER (CPU)."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR BLACK, "DOES NOTHING YET."
    ELSEIF backtab_anim_frame = 1 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "PLAYER 2"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "WHETHER PLAYER 2 IS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "A HUMAN (HUM) OR THE"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMPUTER (CPU)."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR BLACK, "DOES NOTHING YET."
    ELSEIF backtab_anim_frame = 2 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "PLAYER 1 COLOR"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "PLAYER 1'S COLOR."
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "NOT BLUE OR TAN,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "WHICH ARE THE SEA"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "AND THE LAND, OR"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "PLAYER 2'S COLOR."
    ELSEIF backtab_anim_frame = 3 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "PLAYER 2 COLOR"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "PLAYER 2'S COLOR."
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "NOT BLUE OR TAN,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "WHICH ARE THE SEA"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "AND THE LAND, OR"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "PLAYER 1'S COLOR."
    ELSEIF backtab_anim_frame = 4 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "RELAXED TURNS"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "ALLOWS ANY TERM OF"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "OFFICE AND TURN"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "LENGTH FROM 1 TO"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "255, INSTEAD OF THE"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "ORIGINAL LIMITS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR BLACK, "(1-50 TURNS OF"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR BLACK, "30-120 SECONDS)."
    ELSEIF backtab_anim_frame = 5 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "BUILDING ANIMS"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "A DESTROYED BUILDING"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "CRUMBLES, AND A NEW"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "REBEL MATERIALIZES,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "INSTEAD OF CHANGING"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "RIGHT AWAY."
    ELSEIF backtab_anim_frame = 6 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "BLDG UPGRADES"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "BUILDING UPGRADES."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "DOES NOTHING YET."
    ELSEIF backtab_anim_frame = 7 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "WOMPUS"
        'this one is 10 lines, so it starts a row higher than the others (row 1), to end before the hint on row 11
        PRINT AT OPTIONS_POS_HELP_TEXT - 20 COLOR BLACK, "HUNT THE WOMPUS,"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "AN ELUSIVE SEA"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "CREATURE, IN YOUR"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "FISHING BOAT. LISTEN"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "FOR ITS CLICK."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "HIGHER PITCH MEANS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR BLACK, "HIGHER ON THE SCREEN"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR BLACK, "AND VICE VERSA."
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR BLACK, "EARN $$$$ IF YOU"
        PRINT AT OPTIONS_POS_HELP_TEXT + 160 COLOR BLACK, "CATCH IT!"
    ELSEIF backtab_anim_frame = 8 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "PIRATE BOUNTY"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "A BOUNTY FOR SINKING"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR BLACK, "PIRATES."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR BLACK, "DOES NOTHING YET."
    ELSEIF backtab_anim_frame = 9 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "SUPER PIRATES"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "SUPER PIRATES."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "DOES NOTHING YET."
    ELSEIF backtab_anim_frame = 10 THEN
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "SPECIAL EVENTS"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "SPECIAL EVENTS."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "DOES NOTHING YET."
    ELSE
        PRINT AT OPTIONS_POS_TITLE COLOR WHITE, "DANGER COASTS"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR BLACK, "DANGEROUS COASTS."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR BLACK, "COMING SOON: THIS"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR BLACK, "DOES NOTHING YET."
    END IF
    PRINT AT OPTIONS_POS_HELP_HINT COLOR BLACK, "PRESS ANY TO RETURN"

    'wait for the CLEAR to be let go, then for any input, then for that to be let go
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT = 0
    GOSUB play_sound_click
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
END
