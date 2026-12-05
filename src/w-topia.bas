'Game of W-Topia

OPTION EXPLICIT ON
OPTION MAP 2 'the 42K static memory map, which works with JLP: the program's code and data go in its SEGMENTs (see below, and manual.txt)

'any procedure definitions in includes would get executed as any other code
'so jump to main to get right into our program flow without surprises
GOTO main

'note: cannot give INCLUDE a relative path, just a filename; so don't try to reorg into subdirs :)
'note: you also cannot have recursive includes,
'therefore we could not make for example a const-all.bas that includes all the const includes

'includes: const
INCLUDE "const-intv-color.bas"
INCLUDE "const-intv-sprite.bas"
INCLUDE "const-intv-cont.bas"
INCLUDE "const-intv-card.bas"
INCLUDE "const-game-screen.bas"
INCLUDE "const-game-player.bas"
INCLUDE "const-game-card.bas"
INCLUDE "const-game-sprite.bas"
INCLUDE "const-game-misc.bas"
INCLUDE "const-game-player-anim.bas"

'includes: bitmap
INCLUDE "bitmap-cursor.bas"
INCLUDE "bitmap-land.bas"
INCLUDE "bitmap-build.bas"
INCLUDE "bitmap-destroy-fishing-boat-anim.bas"
INCLUDE "bitmap-weather.bas"

'includes: other
INCLUDE "init.bas"
INCLUDE "sound.bas"
INCLUDE "move-cursor.bas"
INCLUDE "side-buttons.bas"
SEGMENT 4 'the files from here to anim.bas: segment 0 is full (see the segment list below)
INCLUDE "map.bas"
INCLUDE "cursor-move-data.bas"
INCLUDE "build.bas"
INCLUDE "num-keys.bas"
INCLUDE "status-bar.bas"
INCLUDE "anim.bas"
'the program is bigger than one ROM segment, so it's spread over OPTION MAP 2's segments (see manual.txt):
'   SEGMENT 0: $5000-$6FFF (the default, from the top of this file; IntyBASIC also puts its own epilogue here)
'   SEGMENT 1: $A000-$BFFF
'   SEGMENT 2: $C040-$FFFF ($C000-$C03F is skipped: the STIC's registers also show up there on a real console)
'   SEGMENT 3: $2100-$2FFF
'   SEGMENT 4: $7100-$7FFF (not $7000-$70FF, where the ECS add-on's ROM goes)
'   SEGMENT 5: $4810-$4FFF
'after each build, IntyBASIC shows how full each segment is: if one is too full, move an INCLUDE to another

'the maps' data tables
SEGMENT 3
INCLUDE "map-data.bas"

SEGMENT 1

INCLUDE "bitmap-destroy-building-anim.bas" 'here rather than with the other bitmaps, since the first ROM area is full
INCLUDE "bitmap-materialize-rebel-anim.bas"
INCLUDE "bitmap-digits.bas"
INCLUDE "destroy-building-anim.bas" 'before weather.bas and title.bas, which use it
INCLUDE "weather.bas" 'before title.bas, which uses it
INCLUDE "bitmap-sea.bas"
INCLUDE "sea.bas" 'after weather.bas, whose tic and animation timers it shares
INCLUDE "music-title.bas"
INCLUDE "title.bas"

SEGMENT 2
INCLUDE "options.bas"
INCLUDE "game-params.bas"
'INCLUDE "debug.bas"
INCLUDE "end-turn.bas"
INCLUDE "wompus.bas"

main:
    GOSUB init_sfx 'first, since sound effects are used from the parameters screen on
    GOSUB init_feature_flags 'before the options screen, which can change them
    GOSUB init_player_default_colors 'same
    GOSUB init_move_thresholds 'same
    GOSUB init_victory_settings 'same
    GOSUB title_screen
    GOSUB init_map_number 'after the title screen, which draws its island as a map; before the options screen, which can change it
    IF key_pressed(0) = 0 THEN 'the 0 key on the title screen: the options screen first
        GOSUB options_screen
    END IF
    GOSUB stop_title_music 'it plays through the options screen
    GOSUB game_params_screen
    GOSUB init
    GOSUB load_map 'its land cards, and the map itself
    GOSUB update_status_bar
    GOTO game_loop

game_loop:
    'IF DEBUG_PERF THEN
    '    GOSUB update_debug_perf 'first, so each pass is timed from the same point
    'END IF

    'the players' cursors (or boats), but not an absent player's in solo play (see absent_player)
    'a damaged PT boat (see pirate_bounty_tic) flashes: white, or black for a white player (WHITE AND a comparison is
    'white if it's true, 0 if not)
    IF absent_player <> 0 THEN
        IF pt_damaged(0) = PT_DAMAGED_STEERED AND (FRAME AND PT_DAMAGED_FLASH_FRAMES) <> 0 THEN
            SPRITE PLAYER_SPRITE_FIRST, cur_x(0) + CURSOR_X_PARAMS, cur_y(0) + Y_NORMAL_SCALE + (mirror_x(0) * Y_MIRROR_X), (#cur_f(0) AND #NEGATE_COLOR_BITS) OR (WHITE AND (player_color(0) <> WHITE))
        ELSE
            SPRITE PLAYER_SPRITE_FIRST, cur_x(0) + CURSOR_X_PARAMS, cur_y(0) + Y_NORMAL_SCALE + (mirror_x(0) * Y_MIRROR_X), #cur_f(0)
        END IF
    END IF
    IF absent_player <> 1 THEN
        IF pt_damaged(1) = PT_DAMAGED_STEERED AND (FRAME AND PT_DAMAGED_FLASH_FRAMES) <> 0 THEN
            SPRITE PLAYER_SPRITE_FIRST + 1, cur_x(1) + CURSOR_X_PARAMS, cur_y(1) + Y_NORMAL_SCALE + (mirror_x(1) * Y_MIRROR_X), (#cur_f(1) AND #NEGATE_COLOR_BITS) OR (WHITE AND (player_color(1) <> WHITE))
        ELSE
            SPRITE PLAYER_SPRITE_FIRST + 1, cur_x(1) + CURSOR_X_PARAMS, cur_y(1) + Y_NORMAL_SCALE + (mirror_x(1) * Y_MIRROR_X), #cur_f(1)
        END IF
    END IF

    GOSUB update_sfx 'before anything below can start a new sound effect this frame

    'capture input
    cont_input(0) = CONT1
    cont_input_key(0) = CONT1.key 'can't "reference" key later so must capture like this
    cont_input(1) = CONT2
    cont_input_key(1) = CONT2.key

    'capture collision state
    #col(0) = COL2 'player 0 is sprite PLAYER_SPRITE_FIRST
    #col(1) = COL3 'player 1 is sprite PLAYER_SPRITE_FIRST + 1

    'whose turn it is (see PLAYER_TURN_PASSES)
    player_turn = player_turn + 1
    IF player_turn = PLAYER_TURN_PASSES THEN
        player_turn = 0
    END IF

    'the player whose turn it is: moving, the hurricane check, and the keypad and side buttons
    p = player_turn
    other_p = p XOR 1
    IF absent_player <> p THEN 'an absent player's turn (solo play; see absent_player) does nothing
        'IF (DEBUG_SKIP AND DEBUG_SKIP_LAND_EDGE) = 0 THEN
        'only for a boat (a sinking boat doesn't move either); boat_edge_state is reset whenever the form changes to a
        'boat or back to the cursor (see BOAT_EDGE_WAIT), so it doesn't need doing for the cursor
        IF current_form(p) = FORM_PT_BOAT THEN
            GOSUB check_boat_land_edge 'before move_cursor, which it may let move again
        ELSEIF current_form(p) = FORM_FISHING_BOAT THEN
            GOSUB check_boat_land_edge
        END IF
        'END IF
        'IF (DEBUG_SKIP AND DEBUG_SKIP_MOVE) = 0 THEN
        GOSUB move_cursor
        'END IF
        'IF (DEBUG_SKIP AND DEBUG_SKIP_HURRICANE) = 0 THEN
        GOSUB check_boat_vs_hurricane
        'END IF
        'IF (DEBUG_SKIP AND DEBUG_SKIP_KEYS) = 0 THEN
        GOSUB get_side_button_state
        GOSUB get_num_key_press
        GOSUB process_key_press
        'END IF

    END IF

    'every frame for both players: the sinking animation counts frames
    'IF (DEBUG_SKIP AND DEBUG_SKIP_ANIM) = 0 THEN
    FOR p = 0 TO (N_PLAYERS-1)
        GOSUB update_anim_player
    NEXT p
    'END IF

    'IF (DEBUG_SKIP AND DEBUG_SKIP_ANIM) = 0 THEN
    GOSUB update_anim_global
    'END IF
    'IF (DEBUG_SKIP AND DEBUG_SKIP_WEATHER) = 0 THEN
    GOSUB update_weather
    'END IF
    'IF (DEBUG_SKIP AND DEBUG_SKIP_SEA) = 0 THEN
    IF #feature_flags AND FEATURE_PIRATE_BOUNTY THEN
        GOSUB update_bounty_damage 'before update_sea, which redraws the pirates it says to
    END IF
    GOSUB update_sea 'after update_weather, whose timers say when it's a tic
    IF #feature_flags AND FEATURE_WOMPUS THEN
        GOSUB update_wompus
    END IF
    'END IF
    GOSUB if_second_passed_dec_timer
    'IF (DEBUG_SKIP AND DEBUG_SKIP_STATUS_BAR) = 0 THEN
    GOSUB update_status_bar
    'END IF

    IF seconds_left = 0 THEN
        GOSUB end_turn
    END IF
     
    WAIT
    GOTO game_loop

if_second_passed_dec_timer:  PROCEDURE
    'tmp1 is the number of frames in a second
    IF NTSC THEN
        tmp1 = NTSC_FRAMES_PER_SEC
    ELSE
        tmp1 = PAL_FRAMES_PER_SEC
    END IF

    IF FRAME - #tmp_frame >= tmp1 THEN
        seconds_left = seconds_left - 1
        #tmp_frame = FRAME
        IF #feature_flags AND FEATURE_WOMPUS THEN
            GOSUB wompus_second 'maybe a Wompus comes
        END IF
    END IF
END

