'Game of W-Topia

OPTION EXPLICIT ON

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
INCLUDE "map.bas"
INCLUDE "cursor-move-data.bas"
INCLUDE "build.bas"
INCLUDE "num-keys.bas"
INCLUDE "status-bar.bas"
INCLUDE "anim.bas"
'the program is now bigger than the first 8K ROM area ($5000-$6FFF), so the rest goes at $A000
'($7000-$7FFF can't be used for code: at power-up the EXEC runs whatever is at $7000, since that's where the ECS add-on's ROM goes)
ASM ORG $A000

INCLUDE "bitmap-destroy-building-anim.bas" 'here rather than with the other bitmaps, since the first ROM area is full
INCLUDE "bitmap-materialize-rebel-anim.bas"
INCLUDE "bitmap-digits.bas"
INCLUDE "destroy-building-anim.bas" 'before weather.bas and title.bas, which use it
INCLUDE "weather.bas" 'before title.bas, which uses it
INCLUDE "music-title.bas"
INCLUDE "title.bas"
INCLUDE "options.bas"
INCLUDE "game-params.bas"

main:
    GOSUB init_sfx 'first, since sound effects are used from the parameters screen on
    GOSUB init_feature_flags 'before the options screen, which can change them
    GOSUB init_player_default_colors 'same
    GOSUB init_move_thresholds 'same
    GOSUB init_victory_settings 'same
    GOSUB title_screen
    IF key_pressed(0) = 0 THEN 'the 0 key on the title screen: the options screen first
        GOSUB options_screen
    END IF
    GOSUB stop_title_music 'it plays through the options screen
    GOSUB game_params_screen
    GOSUB init
    SCREEN map_cards
    GOSUB update_status_bar
    GOTO game_loop

game_loop:
    SPRITE PLAYER_SPRITE_FIRST, cur_x(0) + CURSOR_X_PARAMS, cur_y(0) + Y_NORMAL_SCALE + (mirror_x(0) * Y_MIRROR_X), #cur_f(0)
    SPRITE PLAYER_SPRITE_FIRST + 1, cur_x(1) + CURSOR_X_PARAMS, cur_y(1) + Y_NORMAL_SCALE + (mirror_x(1) * Y_MIRROR_X), #cur_f(1)
    GOSUB show_weather_sprites

    GOSUB update_sfx 'before anything below can start a new sound effect this frame

    'capture input
    cont_input(0) = CONT1
    cont_input_key(0) = CONT1.key 'can't "reference" key later so must capture like this
    cont_input(1) = CONT2
    cont_input_key(1) = CONT2.key

    'capture collision state
    #col(0) = COL2 'player 0 is sprite PLAYER_SPRITE_FIRST
    #col(1) = COL3 'player 1 is sprite PLAYER_SPRITE_FIRST + 1

    'move cursor logic
    FOR p = 0 TO (N_PLAYERS-1)
        other_p = p XOR 1
        GOSUB move_cursor
        GOSUB check_boat_vs_hurricane
        GOSUB get_side_button_state
        GOSUB get_num_key_press
        GOSUB process_key_press
        GOSUB update_anim_player
    NEXT p

    GOSUB update_anim_global
    GOSUB update_weather
    GOSUB if_second_passed_dec_timer
    GOSUB update_status_bar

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
    END IF
END

end_turn:   PROCEDURE
    'do end of turn displays + sounds (bing bong bung)
    'bing: scores for this turn that is ending; says SCORES (one char to the left of right most turn number) in white
    PRINT AT 225 COLOR WHITE,"SCORES"
    p = 0 
    GOSUB show_last_turns_score
    p = 1
    GOSUB show_last_turns_score
    GOSUB play_sound_bing
    
    'bong: total scores; says TOTALS in same location
    PRINT AT 225 COLOR WHITE,"TOTALS"
    p = 0
    GOSUB show_score
    p = 1
    GOSUB show_score

    GOSUB play_sound_bong
    
    'bung: back to the game
    PRINT AT 225 COLOR WHITE,"       "
    GOSUB play_sound_bung

    seconds_left = seconds_per_turn
    turns_left = turns_left - 1
    'TODO: check if end of game after decrementing turns_left and handle that
END
