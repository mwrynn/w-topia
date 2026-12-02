'********************************************
'*                options.bas               *
'********************************************
'*                                          *
'*  options screen, shown before the        *
'*  parameters screen if 0 is pressed on    *
'*  the title screen: a list of features    *
'*  to turn on or off (#feature_flags) and  *
'*  settings to change, with submenus, and  *
'*  a help screen for each                  *
'*                                          *
'********************************************

'screen positions (row*20 + col)
CONST OPTIONS_POS_FIRST_ROW = 40 'row 2: the first option's row; each option is a row: cursor at col 0, name at col 2, value at col 17
CONST OPTIONS_POS_HINT = 221     'row 11, col 1
CONST OPTIONS_POS_HELP_TEXT = 40 'row 2: the help screen's text
CONST OPTIONS_POS_HELP_HINT = 221 'row 11, col 1
CONST OPTIONS_N_ROWS = 8 'how many options fit on the screen (rows 2-9); if there are more, the list scrolls
CONST OPTIONS_POS_SCROLL_UP = 29    'row 1, col 9: arrow shown when there are options above the top row
CONST OPTIONS_POS_SCROLL_DOWN = 209 'row 10, col 9: arrow shown when there are options below the bottom row

'the menus: the main one (OPTIONS), and its submenus. each is a run of options in the tables below; the last option in
'the main menu is DONE, which leaves the screen, and the last in a submenu is BACK, which goes back to the main menu
CONST OPTIONS_MENU_MAIN = 0
CONST OPTIONS_MENU_PLAYER_SETUP = 1
CONST OPTIONS_MENU_ANIMATIONS = 2
CONST OPTIONS_MENU_ALT_VICTORY = 3
options_menu_first: 'each menu's first option
    DATA 0, 12, 21, 24
options_menu_n: 'how many options each menu has
    DATA 12, 9, 3, 4

'the number settings
CONST OPTIONS_NUMBER_CURSOR_SPEED_1 = 0 'cursor_move_threshold(0): 1 to 16, cycling
CONST OPTIONS_NUMBER_CURSOR_SPEED_2 = 1 'cursor_move_threshold(1)
CONST OPTIONS_NUMBER_BOAT_SPEED_1 = 2   'boat_move_threshold(0): 1 to 16, cycling
CONST OPTIONS_NUMBER_BOAT_SPEED_2 = 3   'boat_move_threshold(1)
CONST OPTIONS_NUMBER_SCORE_TO_WIN = 4   'score_to_win: in 250s, 0 (off) to OPTIONS_SCORE_TO_WIN_MAX, cycling
CONST OPTIONS_NUMBER_BEST_OF = 5        'best_of_n_games: 0 (off), 3, 5, 7 or 9, cycling
'(for the 4 speeds, the player is the number AND 1, and it's a cursor speed if the number is less than 2)
CONST OPTIONS_SCORE_TO_WIN_MAX = 39   '39 * 250 = 9750, the most that fits in 4 digits

'what kind of value each option has
CONST OPTIONS_KIND_FLAG = 0    'a feature flag, YES or NO
CONST OPTIONS_KIND_PLAYER = 1  'a feature flag for whether a player is a human or the computer, HUM or CPU
CONST OPTIONS_KIND_COLOR = 2   'a player's color, shown as a block in that color
CONST OPTIONS_KIND_DONE = 3    'leaves the screen
CONST OPTIONS_KIND_NUMBER = 4  'a number setting (see OPTIONS_NUMBER_ below)
CONST OPTIONS_KIND_SUBMENU = 5 'opens a submenu, shown with an arrow
CONST OPTIONS_KIND_BACK = 6    'goes back to the main menu
options_kind:
    DATA OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_DONE, OPTIONS_KIND_PLAYER, OPTIONS_KIND_PLAYER, OPTIONS_KIND_COLOR
    DATA OPTIONS_KIND_COLOR, OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER
    DATA OPTIONS_KIND_BACK, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_BACK, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_BACK

'for a flag or player option, its feature flag bit (see the FEATURE_ constants in const-game-misc.bas); for a color
'option, its player; for a number option, which number (see OPTIONS_NUMBER_ below); for a submenu, its menu; 0 otherwise
options_value_info:
    DATA OPTIONS_MENU_PLAYER_SETUP, OPTIONS_MENU_ANIMATIONS, OPTIONS_MENU_ALT_VICTORY, FEATURE_RELAXED_TURNS
    DATA FEATURE_BUILDING_UPGRADES, FEATURE_WOMPUS, FEATURE_PIRATE_BOUNTY, FEATURE_SUPER_PIRATES
    DATA FEATURE_SPECIAL_EVENTS, FEATURE_DANGEROUS_COASTS, FEATURE_EXACT_LAND_EDGE, 0
    DATA FEATURE_PLAYER_1_CPU, FEATURE_PLAYER_2_CPU, 0, 1
    DATA OPTIONS_NUMBER_CURSOR_SPEED_1, OPTIONS_NUMBER_CURSOR_SPEED_2, OPTIONS_NUMBER_BOAT_SPEED_1, OPTIONS_NUMBER_BOAT_SPEED_2
    DATA 0, FEATURE_BUILDING_ANIMS, FEATURE_REBEL_ANIM, 0
    DATA FEATURE_PLAY_N_TURNS, OPTIONS_NUMBER_SCORE_TO_WIN, OPTIONS_NUMBER_BEST_OF, 0


'the colors a player can be, in the order they cycle through: all but blue and tan, since those are the sea and the land.
'(colors 8-15 work on the status bar through GRAM copies of the digits; see show_status_number)
CONST OPTIONS_N_COLORS = 14
options_colors:
    DATA BLACK, RED, DARK_GREEN, GREEN, YELLOW, WHITE
    DATA GRAY, CYAN, ORANGE, BROWN, PINK, LIGHT_BLUE, YELLOW_GREEN, PURPLE

'options_bitmaps: the options screen's own GRAM cards (see CARD_NUM_COLOR_BLOCK, CARD_NUM_OPTIONS_ARROW and CARD_NUM_OPTIONS_BACK_ARROW)
options_bitmaps:
    'a solid block (like GROM card 95), in GRAM so it can show colors 8-15
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"

    'an arrow pointing right, for a submenu
    BITMAP "........"
    BITMAP "..X....."
    BITMAP "..XX...."
    BITMAP "..XXX..."
    BITMAP "..XXXX.."
    BITMAP "..XXX..."
    BITMAP "..XX...."
    BITMAP "..X....."

    'an arrow pointing left, next to a submenu's title: disc left goes back
    BITMAP "........"
    BITMAP ".....X.."
    BITMAP "....XX.."
    BITMAP "...XXX.."
    BITMAP "..XXXX.."
    BITMAP "...XXX.."
    BITMAP "....XX.."
    BITMAP ".....X.."

'the color preview: on a color option, after a while, the player's cursor and boats move back and forth in their color
'(see update_options_preview). x positions are sprite coordinates (8 more than the screen pixel)
CONST OPTIONS_PREVIEW_SPRITE = 0         'no sprites are in use before the game
CONST OPTIONS_PREVIEW_WAIT_FRAMES = 180  'about 3 seconds before it starts
CONST OPTIONS_PREVIEW_X_LEFT = 144       'lined up with the left of the value column (column 17), like the H of HUM
CONST OPTIONS_PREVIEW_X_RIGHT = 160      'lined up with the right of the value column (column 19), like the M of HUM
CONST OPTIONS_PREVIEW_X_OFF = 168        'off the right edge of the screen
CONST OPTIONS_PREVIEW_X_CENTER = 152     'the middle of the value column, where it poses
CONST OPTIONS_PREVIEW_POSE_FRAMES = 120  'about 2 seconds
CONST OPTIONS_PREVIEW_MOVE_POINTS = 2    'move points per frame, like holding the disc straight left or right (see direction_offset_x and move_cursor)
CONST OPTIONS_PREVIEW_NONE = 255         'for the previewed option: none
CONST OPTIONS_PREVIEW_WAITING = 0       'the preview's stage: waiting to start (or no preview)
CONST OPTIONS_PREVIEW_DANCING = 1       'the block slid off, and the cursor and boats take turns moving back and forth
CONST OPTIONS_PREVIEW_RETURNING = 2     'the option isn't highlighted anymore: the cursor or boat slides off to the right (moving right), then the block slides back in from there (moving left)
CONST OPTIONS_PREVIEW_POSING = 4        'the cursor or a boat stopped for a while in the middle of the dance (see options_preview_script_x)
CONST OPTIONS_PREVIEW_BLOCK = 3          'for which sprite is moving: the color block, sliding off to the right first (the others are the FORM_ constants)
CONST OPTIONS_PREVIEW_X_BLOCK = 152      'where the color block is (column 18)

'the dance each of the cursor and the boats does: where it slides to, one step after another (each step's direction is
'whichever way that is), and how long it poses there before the next step. it starts off the right edge, and the last
'step takes it off the right edge again, for the next one
CONST OPTIONS_PREVIEW_SCRIPT_N = 10
options_preview_script_x:
    DATA OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_CENTER, OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_CENTER
    DATA OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_OFF
options_preview_script_pose:
    DATA 0, OPTIONS_PREVIEW_POSE_FRAMES, 0, 0, OPTIONS_PREVIEW_POSE_FRAMES
    DATA 0, 0, 0, 0, 0

'input on the options screen (see get_options_input)
CONST OPTIONS_INPUT_NONE = 0
CONST OPTIONS_INPUT_UP = 1     'disc up: highlight the option above
CONST OPTIONS_INPUT_DOWN = 2   'disc down: highlight the option below
CONST OPTIONS_INPUT_TOGGLE = 3 'disc right or a side button: change the highlighted option (the next color, or the next number, for a color or number), open a submenu, go back, or leave on DONE
CONST OPTIONS_INPUT_PREV = 4   'disc left: in a submenu, go back to the main menu; in the main menu, same as OPTIONS_INPUT_TOGGLE, but the previous color or number
CONST OPTIONS_INPUT_HELP = 5   'CLEAR: the help screen for the highlighted option
CONST OPTIONS_INPUT_DONE = 6   'ENTER: leave the screen (in the main menu) or go back to it (in a submenu)
CONST OPTIONS_INPUT_DECREMENT = 7 'a side button held with disc left: same as OPTIONS_INPUT_PREV in the main menu, but in a submenu too (instead of going back); not mentioned on the screen
CONST OPTIONS_INPUT_JUMP = 10  'plus the key, for keys 1-9 (11-19): highlight the menu's 1st-9th option (each key is its own input, so they're each a new press)

'to save memory, this screen borrows variables from the game that aren't in use yet (init sets them all up for the game
'afterward), like the title and parameters screens do:
'   backtab_anim_frame: the highlighted option (its index in the tables above)
'   backtab_anim_frame_timer: the option on the top row (a menu with more than OPTIONS_N_ROWS options scrolls)
'   registered_command(1): the menu being shown
'   seconds_left: this frame's input (see get_options_input)
'   dying_boat_backtab_index: the frame before's input
'   registered_command(0): 1 once DONE is chosen
'   key_pressed(0): key pressed (see get_params_key_press)
'   for the color preview (see update_options_preview):
'   cur_y(0): the option being previewed, or OPTIONS_PREVIEW_NONE
'   anim_frame_timer(0): frames left before the preview starts; then its move points, like cur_x_move_points in the game;
'       while posing, frames left to pose
'   anim_frame_timer(1): OPTIONS_PREVIEW_WAITING, OPTIONS_PREVIEW_DANCING, OPTIONS_PREVIEW_POSING or OPTIONS_PREVIEW_RETURNING
'   current_form(0): which sprite is moving: OPTIONS_PREVIEW_BLOCK, FORM_CURSOR, FORM_FISHING_BOAT or FORM_PT_BOAT
'   cur_x(0): its x position
'   anim_frame(0): 1 if it's moving left, 0 if right
'   anim_frame(1): which step of the dance it's on (see options_preview_script_x); while the block returns, the option
'       that was highlighted when it started (if that changes, the block just appears)

'PROCEDURE options_screen: lets the player turn features on or off (see the FEATURE_ constants in const-game-misc.bas)
'   and change settings, in a main menu and its submenus. disc up and down move the highlight (the list scrolls if it
'   doesn't fit); disc right or a side button change the highlighted option or open its submenu, and so does disc left
'   in the main menu, but in a submenu it goes back; CLEAR shows what it does; ENTER, DONE or BACK leave the submenu or
'   the screen; keys 1-9 jump to the menu's 1st-9th option
'PRECONDITIONS:
'   #feature_flags, player_color, the move thresholds and the victory settings are set (see init_feature_flags,
'   init_player_default_colors, init_move_thresholds, init_victory_settings)
'PARAMETERS:
'   none
'RETURNS:
'   #feature_flags, player_color, cursor_move_threshold, boat_move_threshold, score_to_win, best_of_n_games
options_screen: PROCEDURE
    registered_command(1) = OPTIONS_MENU_MAIN
    cur_y(0) = OPTIONS_PREVIEW_NONE
    backtab_anim_frame = options_menu_first(OPTIONS_MENU_MAIN)
    backtab_anim_frame_timer = backtab_anim_frame
    GOSUB draw_options_screen

    GOSUB get_options_input
    dying_boat_backtab_index = seconds_left 'so that something still held (e.g. the 0 from the title screen) is not taken as a new press

    registered_command(0) = 0
    DO
        GOSUB update_sfx
        WAIT
        GOSUB get_options_input

        IF seconds_left = OPTIONS_INPUT_TOGGLE AND dying_boat_backtab_index = OPTIONS_INPUT_DECREMENT THEN 'letting go of disc left, still holding the side button, isn't a new press
            dying_boat_backtab_index = seconds_left
        END IF
        IF seconds_left <> dying_boat_backtab_index THEN 'only act on a new press
            IF seconds_left > OPTIONS_INPUT_JUMP THEN 'keys 1-9: the menu's 1st-9th option, if it has that many
                IF seconds_left - OPTIONS_INPUT_JUMP <= options_menu_n(registered_command(1)) THEN
                    backtab_anim_frame = options_menu_first(registered_command(1)) + seconds_left - OPTIONS_INPUT_JUMP - 1
                    IF backtab_anim_frame < backtab_anim_frame_timer THEN 'scroll up to it
                        backtab_anim_frame_timer = backtab_anim_frame
                    ELSEIF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scroll down to it
                        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_UP THEN
                IF backtab_anim_frame > options_menu_first(registered_command(1)) THEN
                    backtab_anim_frame = backtab_anim_frame - 1
                    IF backtab_anim_frame < backtab_anim_frame_timer THEN 'scroll up
                        backtab_anim_frame_timer = backtab_anim_frame
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_DOWN THEN
                IF backtab_anim_frame < options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) - 1 THEN
                    backtab_anim_frame = backtab_anim_frame + 1
                    IF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scroll down
                        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_DECREMENT THEN 'the previous value, in any menu
                IF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN
                    GOSUB change_player_color
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_NUMBER THEN
                    GOSUB change_options_number
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_FLAG OR options_kind(backtab_anim_frame) = OPTIONS_KIND_PLAYER THEN
                    #feature_flags = #feature_flags XOR options_value_info(backtab_anim_frame)
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_PREV AND registered_command(1) <> OPTIONS_MENU_MAIN THEN 'left always goes back from a submenu
                GOSUB options_back_to_main_menu
                GOSUB play_sound_click_over_music 'the title music is still playing
            ELSEIF seconds_left = OPTIONS_INPUT_TOGGLE OR seconds_left = OPTIONS_INPUT_PREV THEN
                IF options_kind(backtab_anim_frame) = OPTIONS_KIND_DONE THEN
                    registered_command(0) = 1
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_BACK THEN
                    GOSUB options_back_to_main_menu
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_SUBMENU THEN
                    IF seconds_left = OPTIONS_INPUT_TOGGLE THEN 'only right (or a side button) goes into a submenu, since left goes back out
                        registered_command(1) = options_value_info(backtab_anim_frame)
                        backtab_anim_frame = options_menu_first(registered_command(1))
                        backtab_anim_frame_timer = backtab_anim_frame
                        GOSUB draw_options_screen
                    END IF
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN
                    GOSUB change_player_color
                    GOSUB draw_options
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_NUMBER THEN
                    GOSUB change_options_number
                    GOSUB draw_options
                ELSE 'a flag or player option
                    #feature_flags = #feature_flags XOR options_value_info(backtab_anim_frame)
                    GOSUB draw_options
                END IF
                GOSUB play_sound_click_over_music 'the title music is still playing
            ELSEIF seconds_left = OPTIONS_INPUT_DONE THEN
                IF registered_command(1) = OPTIONS_MENU_MAIN THEN
                    registered_command(0) = 1
                ELSE
                    GOSUB options_back_to_main_menu
                END IF
                GOSUB play_sound_click_over_music 'the title music is still playing
            ELSEIF seconds_left = OPTIONS_INPUT_HELP THEN
                IF options_kind(backtab_anim_frame) <> OPTIONS_KIND_DONE AND options_kind(backtab_anim_frame) <> OPTIONS_KIND_BACK THEN
                    GOSUB play_sound_click_over_music 'the title music is still playing
                    GOSUB hide_options_preview 'it starts over after
                    GOSUB options_help_screen
                    GOSUB draw_options_screen
                    GOSUB get_options_input
                END IF
            END IF

            dying_boat_backtab_index = seconds_left
        END IF

        GOSUB update_options_preview
    LOOP WHILE registered_command(0) = 0

    GOSUB hide_options_preview
END

'PROCEDURE options_back_to_main_menu: goes from a submenu back to the main menu, with its submenu option highlighted
'PRECONDITIONS:
'   registered_command(1) is a submenu (borrowed; see above)
'RETURNS:
'   registered_command(1), backtab_anim_frame, backtab_anim_frame_timer (borrowed; see above)
options_back_to_main_menu:  PROCEDURE
    'find the main menu's option for this submenu
    FOR i = options_menu_first(OPTIONS_MENU_MAIN) TO options_menu_first(OPTIONS_MENU_MAIN) + options_menu_n(OPTIONS_MENU_MAIN) - 1
        IF options_kind(i) = OPTIONS_KIND_SUBMENU AND options_value_info(i) = registered_command(1) THEN
            backtab_anim_frame = i
        END IF
    NEXT i
    registered_command(1) = OPTIONS_MENU_MAIN

    backtab_anim_frame_timer = options_menu_first(OPTIONS_MENU_MAIN)
    IF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scrolled down to it
        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
    END IF
    GOSUB draw_options_screen
END

'PROCEDURE draw_options_screen: draws the whole options screen, for the menu being shown
'PRECONDITIONS:
'   registered_command(1), backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options_screen:    PROCEDURE
    MODE 0, BLUE, BLUE, BLUE, BLUE 'same as the parameters screen
    WAIT 'MODE takes effect at the next frame, from IntyBASIC's _color variable, which PRINT COLOR changes right away; so wait before any PRINT
    DEFINE CARD_NUM_COLOR_BLOCK, 3, options_bitmaps
    WAIT
    DEFINE CARD_NUM_OPTIONS_PREVIEW, 1, cursor_bitmap 'for the color preview
    WAIT
    DEFINE CARD_NUM_OPTIONS_PREVIEW + 1, 2, VARPTR build_bitmaps((CARD_NUM_PT_BOAT - CARD_NUM_BUILD) * 4) 'the PT boat and the fishing boat (4 words a card)
    WAIT
    CLS

    'the menu's title, centered, and the hint, in tan like the land
    IF registered_command(1) = OPTIONS_MENU_MAIN THEN
        PRINT AT 6 COLOR TAN, "OPTIONS"
    ELSEIF registered_command(1) = OPTIONS_MENU_PLAYER_SETUP THEN
        PRINT AT 4 COLOR TAN, "PLAYER SETUP"
        #backtab(2) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSEIF registered_command(1) = OPTIONS_MENU_ANIMATIONS THEN
        PRINT AT 5 COLOR TAN, "ANIMATIONS"
        #backtab(3) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSE
        PRINT AT 4 COLOR TAN, "ALT VICTORY"
        #backtab(2) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    END IF
    IF registered_command(1) = OPTIONS_MENU_MAIN THEN
        PRINT AT OPTIONS_POS_HINT COLOR TAN, "CLR=HELP ENTR=DONE"
    ELSE
        PRINT AT OPTIONS_POS_HINT COLOR TAN, "CLR=HELP ENTR=BACK"
    END IF
    GOSUB draw_options
END

'PROCEDURE draw_options: draws the rows of the menu being shown, with the highlighted one in white and the cursor next
'   to it, and arrows above and below the list if it scrolls that way
'PRECONDITIONS:
'   registered_command(1), backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options:   PROCEDURE
    'scroll arrows, in tan like the title: GROM cards 96 and 97 side by side are a small triangle pointing up (at the bottom
    'of the cards, next to the list), and 98 and 99 one pointing down (at the top of the cards)
    IF backtab_anim_frame_timer > options_menu_first(registered_command(1)) THEN
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "\96\97"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "  "
    END IF
    IF backtab_anim_frame_timer + OPTIONS_N_ROWS < options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "\98\99"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "  "
    END IF

    FOR i = 0 TO (OPTIONS_N_ROWS - 1)
        'tmp1 is the option on this row; tmp2 is the row's screen position; tmp3 is its color
        tmp1 = backtab_anim_frame_timer + i
        tmp2 = OPTIONS_POS_FIRST_ROW + i * 20

        IF tmp1 >= options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN 'past the menu's last option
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
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER SETUP   "
            ELSEIF tmp1 = 1 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "ANIMATIONS     "
            ELSEIF tmp1 = 2 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "ALT VICTORY    "
            ELSEIF tmp1 = 3 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "RELAXED TURNS  "
            ELSEIF tmp1 = 4 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BLDG UPGRADES  "
            ELSEIF tmp1 = 5 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "WOMPUS         "
            ELSEIF tmp1 = 6 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PIRATE BOUNTY  "
            ELSEIF tmp1 = 7 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "SUPER PIRATES  "
            ELSEIF tmp1 = 8 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "SPECIAL EVENTS "
            ELSEIF tmp1 = 9 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "DANGER COASTS  "
            ELSEIF tmp1 = 10 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "EXACT LAND EDGE"
            ELSEIF tmp1 = 11 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "DONE           "
            ELSEIF tmp1 = 12 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 1       "
            ELSEIF tmp1 = 13 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 2       "
            ELSEIF tmp1 = 14 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 1 COLOR "
            ELSEIF tmp1 = 15 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAYER 2 COLOR "
            ELSEIF tmp1 = 16 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "P1 CURSOR SPEED"
            ELSEIF tmp1 = 17 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "P2 CURSOR SPEED"
            ELSEIF tmp1 = 18 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "P1 BOAT SPEED  "
            ELSEIF tmp1 = 19 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "P2 BOAT SPEED  "
            ELSEIF tmp1 = 20 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BACK           "
            ELSEIF tmp1 = 21 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BUILDING ANIMS "
            ELSEIF tmp1 = 22 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "REBEL RISE ANIM"
            ELSEIF tmp1 = 23 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BACK           "
            ELSEIF tmp1 = 24 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "PLAY N TURNS   "
            ELSEIF tmp1 = 25 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "SCORE TO WIN   "
            ELSEIF tmp1 = 26 THEN
                PRINT AT tmp2 + 2 COLOR tmp3, "BEST OF N GAMES"
            ELSE
                PRINT AT tmp2 + 2 COLOR tmp3, "BACK           "
            END IF

            'the value, in columns 17-19 (16-19 for a 4-digit score)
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
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_NUMBER THEN
                IF options_value_info(tmp1) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, <.3>cursor_move_threshold(options_value_info(tmp1) AND 1)
                ELSEIF options_value_info(tmp1) <= OPTIONS_NUMBER_BOAT_SPEED_2 THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, <.3>boat_move_threshold(options_value_info(tmp1) AND 1)
                ELSEIF options_value_info(tmp1) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
                    IF score_to_win = 0 THEN
                        PRINT AT tmp2 + 16 COLOR tmp3, " OFF"
                    ELSE
                        PRINT AT tmp2 + 16 COLOR tmp3, <.4>score_to_win * 250
                    END IF
                ELSE
                    IF best_of_n_games = 0 THEN
                        PRINT AT tmp2 + 17 COLOR tmp3, "OFF"
                    ELSE
                        PRINT AT tmp2 + 17 COLOR tmp3, <.3>best_of_n_games
                    END IF
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_COLOR AND tmp1 = cur_y(0) AND anim_frame_timer(1) <> OPTIONS_PREVIEW_WAITING THEN 'being previewed, or its block sliding back in: the sprite instead
                PRINT AT tmp2 + 17 COLOR BLACK, "   "
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_COLOR THEN
                PRINT AT tmp2 + 17 COLOR BLACK, "   "
                'a block in the player's color; colors 8-15 have their high bit in bit 12
                #backtab(tmp2 + 18) = CARD_BASELINE + CARD_NUM_COLOR_BLOCK * CARD_MULT + (player_color(options_value_info(tmp1)) AND 7)
                IF player_color(options_value_info(tmp1)) > 7 THEN
                    #backtab(tmp2 + 18) = #backtab(tmp2 + 18) OR $1000
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_SUBMENU THEN 'an arrow, in the row's color
                PRINT AT tmp2 + 17 COLOR tmp3, "   "
                #backtab(tmp2 + 18) = CARD_BASELINE + CARD_NUM_OPTIONS_ARROW * CARD_MULT + tmp3
            ELSE 'DONE and BACK have no value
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
        IF seconds_left = OPTIONS_INPUT_PREV OR seconds_left = OPTIONS_INPUT_DECREMENT THEN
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

'PROCEDURE update_options_preview: called once per frame on the options screen. on a color option, after
'   OPTIONS_PREVIEW_WAIT_FRAMES, the color block slides off the right edge, then the player's cursor moves in from there and
'   does a little dance back and forth in the value column (see options_preview_script_x), ending off the right edge; then
'   the fishing boat does the same, then the PT boat, then the cursor again. they move at the player's own cursor and boat speeds, the same way as in move_cursor,
'   and they're always in the player's current color, so changing it changes them right away. when the option isn't
'   highlighted anymore, its block slides back in from the right (or just appears, if that can't be seen)
'PRECONDITIONS:
'   the borrowed variables above are set (cur_y(0) is OPTIONS_PREVIEW_NONE to start)
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables; sprite OPTIONS_PREVIEW_SPRITE; the color block in #backtab
update_options_preview: PROCEDURE
    IF anim_frame_timer(1) = OPTIONS_PREVIEW_RETURNING THEN
        IF backtab_anim_frame <> anim_frame(1) THEN 'moved again: the block just appears, and on with the new option
            GOSUB end_options_preview
        ELSE
            GOSUB move_options_preview
            IF anim_frame(0) = 0 THEN 'the cursor or boat sliding off
                IF cur_x(0) = OPTIONS_PREVIEW_X_OFF THEN 'off: now the block slides in
                    current_form(0) = OPTIONS_PREVIEW_BLOCK
                    anim_frame(0) = 1
                    anim_frame_timer(0) = 0 'move points
                END IF
                GOSUB show_options_preview
            ELSEIF cur_x(0) = OPTIONS_PREVIEW_X_BLOCK THEN 'the block's back in place
                GOSUB end_options_preview
            ELSE
                GOSUB show_options_preview
            END IF
            RETURN
        END IF
    END IF

    IF options_kind(backtab_anim_frame) <> OPTIONS_KIND_COLOR OR backtab_anim_frame <> cur_y(0) THEN 'not on the previewed option (anymore)
        IF anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING OR anim_frame_timer(1) = OPTIONS_PREVIEW_POSING THEN
            GOSUB return_options_preview_block
            RETURN
        END IF
        IF cur_y(0) <> OPTIONS_PREVIEW_NONE THEN
            GOSUB hide_options_preview
        END IF
        IF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN 'newly highlighted: wait first
            cur_y(0) = backtab_anim_frame
            anim_frame_timer(0) = OPTIONS_PREVIEW_WAIT_FRAMES
        END IF
        RETURN
    END IF

    IF anim_frame_timer(1) = OPTIONS_PREVIEW_WAITING THEN
        anim_frame_timer(0) = anim_frame_timer(0) - 1
        IF anim_frame_timer(0) THEN
            RETURN
        END IF

        'start: the color block becomes the sprite, where it is, and slides off to the right (then the cursor moves in)
        anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING
        current_form(0) = OPTIONS_PREVIEW_BLOCK
        cur_x(0) = OPTIONS_PREVIEW_X_BLOCK
        anim_frame(0) = 0
        anim_frame(1) = 0 'the dance's first step, for the cursor after the block
        anim_frame_timer(0) = 0 'move points
        #backtab(OPTIONS_POS_FIRST_ROW + (backtab_anim_frame - backtab_anim_frame_timer) * 20 + 18) = 0
    END IF

    IF anim_frame_timer(1) = OPTIONS_PREVIEW_POSING THEN 'standing still for a while
        anim_frame_timer(0) = anim_frame_timer(0) - 1
        IF anim_frame_timer(0) = 0 THEN 'on with the dance (anim_frame_timer(0) is the move points again, from 0)
            anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING
        END IF
        GOSUB show_options_preview
        RETURN
    END IF

    GOSUB move_options_preview

    'tmp1 is where it's going: off the right edge for the block, or the dance's step
    IF current_form(0) = OPTIONS_PREVIEW_BLOCK THEN
        tmp1 = OPTIONS_PREVIEW_X_OFF
    ELSE
        tmp1 = options_preview_script_x(anim_frame(1))
    END IF

    IF cur_x(0) = tmp1 THEN 'got there
        IF tmp1 = OPTIONS_PREVIEW_X_OFF THEN 'off the right edge: the next one moves in, from the dance's first step
            IF current_form(0) = FORM_CURSOR THEN
                current_form(0) = FORM_FISHING_BOAT
            ELSEIF current_form(0) = FORM_FISHING_BOAT THEN
                current_form(0) = FORM_PT_BOAT
            ELSE 'after the PT boat, or the block at the start
                current_form(0) = FORM_CURSOR
            END IF
            anim_frame(1) = 0
        ELSE 'the next step, maybe after posing
            IF options_preview_script_pose(anim_frame(1)) THEN
                anim_frame_timer(1) = OPTIONS_PREVIEW_POSING
                anim_frame_timer(0) = options_preview_script_pose(anim_frame(1))
            END IF
            anim_frame(1) = anim_frame(1) + 1
        END IF

        'face the way the next step goes
        IF options_preview_script_x(anim_frame(1)) < cur_x(0) THEN
            anim_frame(0) = 1
        ELSE
            anim_frame(0) = 0
        END IF
    END IF
    GOSUB show_options_preview
END

'PROCEDURE move_options_preview: moves the preview's sprite a pixel, left or right, once there are enough move points,
'   the same as move_cursor: the player's cursor speed for the block and the cursor, their boat speed for the boats
'PRECONDITIONS:
'   cur_y(0) is a color option; the preview's borrowed variables are set
'RETURNS:
'   cur_x(0)
move_options_preview:   PROCEDURE
    'tmp1 is the player, tmp2 is the threshold
    tmp1 = options_value_info(cur_y(0))
    IF current_form(0) = FORM_PT_BOAT OR current_form(0) = FORM_FISHING_BOAT THEN
        tmp2 = boat_move_threshold(tmp1)
    ELSE
        tmp2 = cursor_move_threshold(tmp1)
    END IF
    anim_frame_timer(0) = anim_frame_timer(0) + OPTIONS_PREVIEW_MOVE_POINTS
    IF anim_frame_timer(0) >= tmp2 THEN
        anim_frame_timer(0) = 0
        IF anim_frame(0) THEN
            cur_x(0) = cur_x(0) - 1
        ELSE
            cur_x(0) = cur_x(0) + 1
        END IF
    END IF
END

'PROCEDURE show_options_preview: puts the preview's sprite on its option's row, in the player's color (colors 8-15 have
'   their high bit in bit 12), facing the way it's moving like a boat in the game (see move_cursor)
'PRECONDITIONS:
'   cur_y(0) is a color option on the screen; the preview's borrowed variables are set
'RETURNS:
'   nothing
show_options_preview:   PROCEDURE
    'tmp1 is the player, tmp2 is the row's y, tmp3 is the card
    tmp1 = options_value_info(cur_y(0))
    tmp2 = (OPTIONS_POS_FIRST_ROW / 20 + cur_y(0) - backtab_anim_frame_timer) * 8 + 8
    IF current_form(0) = OPTIONS_PREVIEW_BLOCK THEN
        tmp3 = CARD_NUM_COLOR_BLOCK
    ELSE
        tmp3 = CARD_NUM_OPTIONS_PREVIEW + current_form(0)
    END IF
    IF player_color(tmp1) > 7 THEN
        SPRITE OPTIONS_PREVIEW_SPRITE, cur_x(0) + X_VISIBLE + X_NORMAL_SIZE, tmp2 + Y_NORMAL_SCALE + anim_frame(0) * Y_MIRROR_X, CARD_BASELINE + $1000 + (player_color(tmp1) AND 7) + tmp3 * CARD_MULT
    ELSE
        SPRITE OPTIONS_PREVIEW_SPRITE, cur_x(0) + X_VISIBLE + X_NORMAL_SIZE, tmp2 + Y_NORMAL_SCALE + anim_frame(0) * Y_MIRROR_X, CARD_BASELINE + player_color(tmp1) + tmp3 * CARD_MULT
    END IF
END

'PROCEDURE return_options_preview_block: the previewed option isn't highlighted anymore: whatever's on it (the cursor, a
'   boat, or the block) slides off to the right, then its block slides back in from off the right edge, if the option is
'   still on the screen (if not, the preview just ends)
'PRECONDITIONS:
'   the preview is dancing or posing
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables
return_options_preview_block:   PROCEDURE
    IF cur_y(0) < backtab_anim_frame_timer OR cur_y(0) >= backtab_anim_frame_timer + OPTIONS_N_ROWS OR cur_y(0) < options_menu_first(registered_command(1)) OR cur_y(0) >= options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN 'not on the screen
        GOSUB end_options_preview
        RETURN
    END IF

    anim_frame_timer(1) = OPTIONS_PREVIEW_RETURNING
    anim_frame(1) = backtab_anim_frame 'the option highlighted now
    anim_frame_timer(0) = 0 'move points
    IF cur_x(0) = OPTIONS_PREVIEW_X_OFF THEN 'already off (between one and the next): just the block, sliding in
        current_form(0) = OPTIONS_PREVIEW_BLOCK
        anim_frame(0) = 1
    ELSE 'it slides off to the right first, from where it is
        anim_frame(0) = 0
    END IF
    GOSUB show_options_preview
END

'PROCEDURE end_options_preview: ends the preview, and draws the options again, so the block is back in place
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
end_options_preview:    PROCEDURE
    GOSUB hide_options_preview
    GOSUB draw_options
END

'PROCEDURE hide_options_preview: stops the color preview and hides its sprite (the color block comes back when the
'   options are drawn again)
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables; sprite OPTIONS_PREVIEW_SPRITE
hide_options_preview:   PROCEDURE
    SPRITE OPTIONS_PREVIEW_SPRITE, 0, 0, 0
    anim_frame_timer(1) = OPTIONS_PREVIEW_WAITING
    cur_y(0) = OPTIONS_PREVIEW_NONE
END

'PROCEDURE change_options_number: changes the highlighted number option to its next value (or its previous, for
'   OPTIONS_INPUT_PREV), cycling (see the OPTIONS_NUMBER_ constants)
'PRECONDITIONS:
'   backtab_anim_frame is a number option and seconds_left is OPTIONS_INPUT_TOGGLE or OPTIONS_INPUT_PREV (borrowed; see above)
'RETURNS:
'   cursor_move_threshold, boat_move_threshold (for a player), score_to_win or best_of_n_games
change_options_number:  PROCEDURE
    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_BEST_OF THEN 'not 1 at a time: 0 (off), 3, 5, 7, 9
        IF seconds_left = OPTIONS_INPUT_PREV OR seconds_left = OPTIONS_INPUT_DECREMENT THEN
            IF best_of_n_games = 0 THEN
                best_of_n_games = 9
            ELSEIF best_of_n_games = 3 THEN
                best_of_n_games = 0
            ELSE
                best_of_n_games = best_of_n_games - 2
            END IF
        ELSE
            IF best_of_n_games = 9 THEN
                best_of_n_games = 0
            ELSEIF best_of_n_games = 0 THEN
                best_of_n_games = 3
            ELSE
                best_of_n_games = best_of_n_games + 2
            END IF
        END IF
        RETURN
    END IF

    'the rest go up or down by 1, from tmp1 to tmp2, cycling; tmp3 is the value
    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
        tmp1 = 0
        tmp2 = OPTIONS_SCORE_TO_WIN_MAX
        tmp3 = score_to_win
    ELSE
        tmp1 = MOVE_THRESHOLD_MIN
        tmp2 = MOVE_THRESHOLD_MAX
        IF options_value_info(backtab_anim_frame) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
            tmp3 = cursor_move_threshold(options_value_info(backtab_anim_frame) AND 1)
        ELSE
            tmp3 = boat_move_threshold(options_value_info(backtab_anim_frame) AND 1)
        END IF
    END IF

    IF seconds_left = OPTIONS_INPUT_PREV OR seconds_left = OPTIONS_INPUT_DECREMENT THEN
        IF tmp3 = tmp1 THEN
            tmp3 = tmp2
        ELSE
            tmp3 = tmp3 - 1
        END IF
    ELSE
        IF tmp3 = tmp2 THEN
            tmp3 = tmp1
        ELSE
            tmp3 = tmp3 + 1
        END IF
    END IF

    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
        score_to_win = tmp3
    ELSEIF options_value_info(backtab_anim_frame) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
        cursor_move_threshold(options_value_info(backtab_anim_frame) AND 1) = tmp3
    ELSE
        boat_move_threshold(options_value_info(backtab_anim_frame) AND 1) = tmp3
    END IF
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
    IF key_pressed(0) >= 1 AND key_pressed(0) <= 9 THEN
        seconds_left = OPTIONS_INPUT_JUMP + key_pressed(0)
        RETURN
    END IF
    seconds_left = OPTIONS_INPUT_NONE
    IF key_pressed(0) <> KEY_NOTHING THEN 'other keys (0) do nothing here
        RETURN
    END IF

    'tmp1 is both controllers' input
    tmp1 = CONT
    IF (tmp1 AND $E0) = SIDE_BUTTON_TOP OR (tmp1 AND $E0) = SIDE_BUTTON_LEFT_BOTTOM OR (tmp1 AND $E0) = SIDE_BUTTON_RIGHT_BOTTOM THEN
        IF direction_offset_x(tmp1 AND $1F) < 0 THEN 'with disc left: the previous value (a hidden trick; it doesn't go back)
            seconds_left = OPTIONS_INPUT_DECREMENT
        ELSE
            seconds_left = OPTIONS_INPUT_TOGGLE
        END IF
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
'   backtab_anim_frame is the highlighted option (borrowed; see above), not DONE or BACK
'RETURNS:
'   nothing
options_help_screen:    PROCEDURE
    CLS

    'each line fits in the screen's 20 columns
    IF backtab_anim_frame = 0 THEN
        PRINT AT 4 COLOR TAN, "PLAYER SETUP" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "For each player:"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "human or computer,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "color, and cursor"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "and boat speeds."
    ELSEIF backtab_anim_frame = 1 THEN
        PRINT AT 5 COLOR TAN, "ANIMATIONS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Extra animations for"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "destroyed buildings"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "and new rebels."
    ELSEIF backtab_anim_frame = 2 THEN
        PRINT AT 4 COLOR TAN, "ALT VICTORY" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Other ways to win,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "besides the best"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "score after the term"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "of office."
    ELSEIF backtab_anim_frame = 3 THEN
        PRINT AT 3 COLOR TAN, "RELAXED TURNS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Allows any term of"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "office and turn"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "length from 1 to"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "255, instead of the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "original limits"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "(1-50 turns of"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "30-120 seconds)."
    ELSEIF backtab_anim_frame = 4 THEN
        PRINT AT 3 COLOR TAN, "BLDG UPGRADES" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Building upgrades."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 5 THEN
        PRINT AT 7 COLOR TAN, "WOMPUS" 'centered
        'this one is 10 lines, so it starts a row higher than the others (row 1), to end before the hint on row 11
        PRINT AT OPTIONS_POS_HELP_TEXT - 20 COLOR WHITE, "Hunt the Wompus,"
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "an elusive sea"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "creature, in your"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "fishing boat. Listen"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "for its click."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "Higher pitch means"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "higher on the screen"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "and vice versa."
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "Earn $$$$ if you"
        PRINT AT OPTIONS_POS_HELP_TEXT + 160 COLOR WHITE, "catch it!"
    ELSEIF backtab_anim_frame = 6 THEN
        PRINT AT 3 COLOR TAN, "PIRATE BOUNTY" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "A bounty for sinking"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "pirates."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 7 THEN
        PRINT AT 3 COLOR TAN, "SUPER PIRATES" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Super pirates."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 8 THEN
        PRINT AT 3 COLOR TAN, "SPECIAL EVENTS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Special events."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 9 THEN
        PRINT AT 3 COLOR TAN, "DANGER COASTS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Dangerous coasts."
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 10 THEN
        PRINT AT 2 COLOR TAN, "EXACT LAND EDGE" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Boats stop right at"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "the land's edge,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "using the console's"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "own pixel-by-pixel"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "collision checks,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "instead of square"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "by square ones."
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 160 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 12 THEN
        PRINT AT 6 COLOR TAN, "PLAYER 1" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Whether player 1 is"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "a human (HUM) or the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "computer (CPU)."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 13 THEN
        PRINT AT 6 COLOR TAN, "PLAYER 2" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Whether player 2 is"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "a human (HUM) or the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "computer (CPU)."
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "does nothing yet."
    ELSEIF backtab_anim_frame = 14 THEN
        PRINT AT 3 COLOR TAN, "PLAYER 1 COLOR" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Player 1's color."
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "Not blue or tan,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "which are the sea"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "and the land, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "player 2's color."
    ELSEIF backtab_anim_frame = 15 THEN
        PRINT AT 3 COLOR TAN, "PLAYER 2 COLOR" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "Player 2's color."
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "Not blue or tan,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "which are the sea"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "and the land, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "player 1's color."
    ELSEIF backtab_anim_frame = 16 THEN
        PRINT AT 2 COLOR TAN, "P1 CURSOR SPEED" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "How fast player 1's"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "cursor moves, 1 to"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "16: lower is faster."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "Default is 7. Keep"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "both players the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "same to be fair, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "change one for a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "handicap."
    ELSEIF backtab_anim_frame = 17 THEN
        PRINT AT 2 COLOR TAN, "P2 CURSOR SPEED" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "How fast player 2's"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "cursor moves, 1 to"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "16: lower is faster."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "Default is 7. Keep"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "both players the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "same to be fair, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "change one for a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "handicap."
    ELSEIF backtab_anim_frame = 18 THEN
        PRINT AT 3 COLOR TAN, "P1 BOAT SPEED" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "How fast player 1's"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "boats move, 1 to 16:"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "lower is faster."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "Default is 7. Keep"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "both players the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "same to be fair, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "change one for a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "handicap."
    ELSEIF backtab_anim_frame = 19 THEN
        PRINT AT 3 COLOR TAN, "P2 BOAT SPEED" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "How fast player 2's"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "boats move, 1 to 16:"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "lower is faster."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "Default is 7. Keep"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "both players the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 100 COLOR WHITE, "same to be fair, or"
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "change one for a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "handicap."
    ELSEIF backtab_anim_frame = 21 THEN
        PRINT AT 3 COLOR TAN, "BUILDING ANIMS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "A destroyed building"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "crumbles to the"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "ground, instead of"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "disappearing right"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "away."
    ELSEIF backtab_anim_frame = 22 THEN
        PRINT AT 2 COLOR TAN, "REBEL RISE ANIM" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "A new rebel rises up"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "out of the ground,"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "instead of appearing"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "right away."
    ELSEIF backtab_anim_frame = 24 THEN
        PRINT AT 4 COLOR TAN, "PLAY N TURNS" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "The game lasts a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "term of office: a"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "number of turns."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "If NO, it isn't"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "asked for."
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "Coming soon: ending"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "the game without it."
    ELSEIF backtab_anim_frame = 25 THEN
        PRINT AT 4 COLOR TAN, "SCORE TO WIN" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "The first player to"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "reach this score"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "wins. Off if 0."
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "At least 1000 is"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "recommended."
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "does nothing yet."
    ELSE
        PRINT AT 2 COLOR TAN, "BEST OF N GAMES" 'centered
        PRINT AT OPTIONS_POS_HELP_TEXT COLOR WHITE, "A tournament: play"
        PRINT AT OPTIONS_POS_HELP_TEXT + 20 COLOR WHITE, "3, 5, 7 or 9 games"
        PRINT AT OPTIONS_POS_HELP_TEXT + 40 COLOR WHITE, "in a row. Whoever"
        PRINT AT OPTIONS_POS_HELP_TEXT + 60 COLOR WHITE, "wins the most games"
        PRINT AT OPTIONS_POS_HELP_TEXT + 80 COLOR WHITE, "wins it. Off if 0."
        PRINT AT OPTIONS_POS_HELP_TEXT + 120 COLOR WHITE, "Coming soon: this"
        PRINT AT OPTIONS_POS_HELP_TEXT + 140 COLOR WHITE, "does nothing yet."
    END IF
    PRINT AT OPTIONS_POS_HELP_HINT COLOR TAN, "Press any to return"

    'wait for the CLEAR to be let go, then for any input, then for that to be let go
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT = 0
    GOSUB play_sound_click_over_music 'the title music is still playing
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
END
