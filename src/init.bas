'**********************************************
'*                 init.bas                   *
'**********************************************
'*                                            *
'*  initializes various variables such as     *
'*  colors, cursor positions, global data     *
'*  (turns, seconds per turn, etc.)           *
'*  Also initializes graphics.                *
'*                                            *
'*  The caller should just call the init proc *
'*  as the rest are "private"                 *
'*                                            *
'**********************************************

init:   PROCEDURE
    'init graphics
    CLS
    MODE 0, BLUE, TAN, BLUE, TAN
    WAIT
    DEFINE CARD_NUM_CURSOR, 1, cursor_bitmap 'define cursor as card 0; 1 means load just 1 card (can do multiple)
    WAIT 'cards will get garbled if no WAIT between DEFINEs
    DEFINE CARD_NUM_LAND, 16, land_bitmaps
    WAIT
    DEFINE CARD_NUM_LAND_2, 1, land_bitmaps_2 'second block of land cards, because limit of 16 cards loaded at a time
    WAIT
    DEFINE CARD_NUM_BUILD, 9, build_bitmaps
    WAIT
    DEFINE CARD_NUM_DESTROY_FISHING_BOAT_ANIM, 5, destroy_fishing_boat_anim_bitmaps
    WAIT
    DEFINE CARD_NUM_DESTROY_BUILDING_ANIM, 6, destroy_building_anim_bitmaps
    WAIT
    DEFINE CARD_NUM_MATERIALIZE_REBEL_ANIM, 4, materialize_rebel_anim_bitmaps
    WAIT
    DEFINE CARD_NUM_DIGITS, 10, digit_bitmaps
    WAIT

    DIM i, j 'for for loops
    DIM p, other_p 'player index
    DIM result 'shared return value for several yes/no procedures (see the RETURNS of has_building_or_rebel, is_dock_tile_occupied,
               'select_rebel_index, can_build_at_cursor, can_build_at_dock, can_select_boat_at_cursor, can_leave_boat_at_cursor).
               'CAREFUL: any procedure that sets result overwrites the value from any other one, so a caller must use result right
               'after the GOSUB that sets it, before any other GOSUB. before making a new procedure return result, check every
               'caller (and the callers' callers) to make sure it can't overwrite a result that's still needed
    DIM tmp1, tmp2, tmp3 'for reusable, temporary variable storage: the contract for usage is the variable's life must only be useful 1) within the scope of a single procedure 2) not cross over a GOSUB/GOTO 3) not be a "returned" or global var

    GOSUB init_player_colors
    GOSUB init_cursor
    GOSUB init_player_stats
    GOSUB init_game_stats
    GOSUB init_num_key_states
    GOSUB init_dock_map_indexes
    GOSUB init_misc
    GOSUB init_weather
    GOSUB init_destroy_building_anims
END

'PROCEDURE init_feature_flags: sets the feature flags to their defaults; called once at startup, before the title screen,
'   since the options screen (see options.bas) can change them before the game starts
'PRECONDITIONS:
'   none
'RETURNS:
'   #feature_flags
init_feature_flags: PROCEDURE
    DIM #feature_flags 'which optional features are on; each bit is one feature (see the FEATURE_ constants in const-game-misc.bas)
    #feature_flags = FEATURE_FLAGS_DEFAULT
END

'PROCEDURE init_move_thresholds: sets each player's cursor and boat speeds to the defaults; called once at startup, before
'   the title screen, since the options screen (see options.bas) can change them before the game starts
'PRECONDITIONS:
'   none
'RETURNS:
'   cursor_move_threshold, boat_move_threshold
init_move_thresholds:   PROCEDURE
    DIM cursor_move_threshold(N_PLAYERS) 'how many "move points" make each player's cursor move a pixel; higher is slower (see move_cursor)
    DIM boat_move_threshold(N_PLAYERS) 'same, for each player's boat
    FOR i = 0 TO (N_PLAYERS-1)
        cursor_move_threshold(i) = DEFAULT_CURSOR_MOVE_THRESHOLD
        boat_move_threshold(i) = DEFAULT_BOAT_MOVE_THRESHOLD
    NEXT i
END

'PROCEDURE init_victory_settings: sets the alternate victory settings to their defaults (off); called once at startup,
'   before the title screen, since the options screen (see options.bas) can change them before the game starts
'PRECONDITIONS:
'   none
'RETURNS:
'   score_to_win, best_of_n_games
init_victory_settings:  PROCEDURE
    DIM score_to_win 'the score that wins the game, in 250s (so it fits in 8 bits); 0 for none. not used yet
    DIM best_of_n_games 'how many games in a tournament: 0 (none), 3, 5, 7 or 9. not used yet
    score_to_win = 0
    best_of_n_games = 0
END

'PROCEDURE init_player_default_colors: sets each player's color to the default; called once at startup, before the title
'   screen, since the options screen (see options.bas) can change them before the game starts (init_player_colors then
'   sets up the rest of the color data from them)
'PRECONDITIONS:
'   none
'RETURNS:
'   player_color
init_player_default_colors: PROCEDURE
    DIM player_color(N_PLAYERS)
    FOR i = 0 TO (N_PLAYERS-1)
        player_color(i) = player_default_color(i)
    NEXT i
END

'set up color data including high and low bits for both players; used in SPRITE call
init_player_colors: PROCEDURE
    DIM player_color_high_bit(N_PLAYERS)
    DIM player_color_low_bits(N_PLAYERS)
    DIM player_index_to_color(N_PLAYERS)
    DIM player_index_to_opponent_color(2)

    'player_color is already set: by init_player_default_colors, and maybe changed on the options screen
    FOR i = 0 TO (N_PLAYERS-1)
        IF player_color(i) > $7 THEN
            player_color_high_bit(i) = 1
            player_color_low_bits(i) = player_color(i) AND $7
        ELSE
            player_color_high_bit(i) = 0
            player_color_low_bits(i) = player_color(i)
        END IF

        player_index_to_color(i) = player_color(i)

        player_index_to_opponent_color(i) = player_color(i XOR 1)
    NEXT i
END
    
init_cursor:    PROCEDURE
    DIM cur_x(N_PLAYERS) 
    DIM cur_y(N_PLAYERS)
    DIM last_cur_x(N_PLAYERS)
    DIM last_cur_y(N_PLAYERS)
    DIM cur_x_move_points(N_PLAYERS)
    SIGNED cur_x_move_points
    DIM cur_y_move_points(N_PLAYERS)
    SIGNED cur_y_move_points
    DIM #cur_f(N_PLAYERS)
    DIM mirror_x(N_PLAYERS)
    DIM current_form(N_PLAYERS)
    DIM other_current_form(N_PLAYERS)

    FOR i = 0 TO (N_PLAYERS-1)
        cur_x(i) = cur_starting_x(i)
        cur_y(i) = cur_starting_y(i)

        #cur_f(i) = CARD_BASELINE + player_color_low_bits(i) + CARD_NUM_CURSOR * CARD_MULT

        IF player_color_high_bit(i) = 1 THEN 'to avoid using a 16-bit int just for high bit. ($1000 AND player_color_high_bit(i)) doesn't work
            #cur_f(i) = #cur_f(i) + $1000
        END IF

        current_form(i) = FORM_CURSOR
        other_current_form(i XOR 1) = FORM_CURSOR

        cur_x_move_points(i) = 0
        cur_y_move_points(i) = 0
    NEXT i
END


init_player_stats:  PROCEDURE
    DIM #money(N_PLAYERS)
    DIM #score(N_PLAYERS) 'also borrowed by the parameters screen (see game-params.bas)
    DIM #population(N_PLAYERS)
    DIM #last_turns_score(N_PLAYERS)
    DIM anim_frame(N_PLAYERS)
    DIM anim_frame_timer(N_PLAYERS)

    FOR i = 0 TO (N_PLAYERS-1)
        #money(i) = STARTING_MONEY
        #score(i) = 0
        #population(i) = STARTING_POPULATION
        #last_turns_score(i) = 0
        anim_frame(i) = 0
        anim_frame_timer(i) = 0
    NEXT i
END

init_game_stats:  PROCEDURE
    DIM turns_left
    DIM last_turns_left
    DIM seconds_per_turn
    DIM seconds_left 'also borrowed by the screens before the game (see title.bas, options.bas, game-params.bas)
    DIM last_seconds_left

    'turns_left and seconds_per_turn are set by game_params_screen
    seconds_left = seconds_per_turn
END

init_misc:  PROCEDURE
    CONST #COLOR_STACK_BG_SHIFT = &0010000000000000
    CONST #NEGATE_COLOR_STACK_BG_SHIFT = &1101111111111111
    DIM #tmp_frame
    UNSIGNED #tmp_frame
    #tmp_frame = 0
    CONST BACKTAB_OUT_OF_BOUNDS_INDEX = 240
    DIM dying_boat_backtab_index 'also borrowed by the options and parameters screens (see options.bas, game-params.bas)
    dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX
    DIM #status_number 'parameter for show_status_number
    DIM #last_status_number(N_PLAYERS) 'the number each player's status shows, so it's only redrawn when it changes
    FOR i = 0 TO (N_PLAYERS-1)
        #last_status_number(i) = $FFFF 'not a number that's shown, so the first one is drawn
    NEXT i
    DIM backtab_anim_frame, backtab_anim_frame_timer 'also borrowed by the options and parameters screens (see options.bas, game-params.bas)
    backtab_anim_frame = 0
    backtab_anim_frame_timer = 0
    
    DIM cont_input(N_PLAYERS)
    DIM cont_input_key(N_PLAYERS)
    DIM #col(N_PLAYERS) 'collision data
    DIM sprite_index(N_PLAYERS)
    DIM other_sprite_index(N_PLAYERS)
    DIM should_show_score(N_PLAYERS)
    DIM should_show_population(N_PLAYERS)
    DIM should_show_last_turns_score(N_PLAYERS)
    DIM side_button_state(N_PLAYERS)
    DIM last_num_key_pressed(N_PLAYERS) 'also borrowed by the title and parameters screens (see title.bas, game-params.bas)
    DIM registered_command(N_PLAYERS) 'also borrowed by the options and parameters screens (see options.bas, game-params.bas)
    DIM key_pressed(N_PLAYERS) 'also borrowed by the screens before the game (see title.bas, options.bas, game-params.bas)
    
    FOR i = 0 TO (N_PLAYERS-1)
        sprite_index(i) = PLAYER_SPRITE_FIRST + i
        other_sprite_index(i) = PLAYER_SPRITE_FIRST + (i XOR 1)
    NEXT i
END

init_dock_map_indexes:  PROCEDURE
    DIM dock_map_index(N_PLAYERS)

    FOR i = 0 TO (N_PLAYERS-1)
        dock_map_index(i) = 20*build_dock_y(i) + build_dock_x(i)
    NEXT i
END
