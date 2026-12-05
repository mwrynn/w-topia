'**********************************************
'*            const-game-misc.bas             *
'**********************************************
'*                                            *
'*     catch-all for other game constants     *
'*                                            *
'**********************************************

'the following should eventually be user definable (therefore not consts)
CONST HARDCODED_TURNS_LEFT = 30
CONST HARDCODED_SECONDS_PER_TURN = 120

'feature flags: bits of #feature_flags (see init_feature_flags), set on the options screen (see options.bas)
CONST FEATURE_RELAXED_TURNS = $0001 'the parameters screen allows any term of office and turn length from 1 to 255 (see game-params.bas)
CONST FEATURE_BUILDING_ANIMS = $0002 'the crumbling animation when a building, crop or rebel is destroyed (see destroy-building-anim.bas)
CONST FEATURE_BUILDING_UPGRADES = $0004 'a crop or house can be upgraded to level 2, by building the same thing on it (see upgrade_at_cursor in num-keys.bas)
CONST FEATURE_WOMPUS = $0008 'the Wompus, an elusive sea creature to catch with a fishing boat (see wompus.bas)
CONST FEATURE_PIRATE_BOUNTY = $0010 'a PT boat on top of a pirate heats it up until it sinks, for a bounty (see pirate_bounty_tic in sea.bas)
CONST FEATURE_PLAYER_1_CPU = $0020 'player 1 is the computer instead of a human; not used yet (a player who doesn't play at all is absent_player instead)
CONST FEATURE_PLAYER_2_CPU = $0040 'player 2 is the computer instead of a human; not used yet
CONST FEATURE_SUPER_PIRATES = $0080 'not used yet
CONST FEATURE_SPECIAL_EVENTS = $0100 'not used yet
CONST FEATURE_DANGEROUS_COASTS = $0200 'not used yet
CONST FEATURE_EXACT_LAND_EDGE = $0400 'the players' boats vs. land use the console's own pixel collision detection (see check_boat_land_edge)
CONST FEATURE_REBEL_ANIM = $0800 'a new rebel rises up out of the ground (see bitmap-materialize-rebel-anim.bas)
CONST FEATURE_PLAY_N_TURNS = $1000 'the game lasts a term of office (a number of turns); if off, the parameters screen doesn't ask for it (see game-params.bas)
CONST FEATURE_DOCKS = $8000 'players can build docks: more places to build boats at, e.g. to get around a blockade of PT boats; not used yet (the last free bit)
CONST FEATURE_POLLUTION = $4000 'alternate scoring: a factory adds to deaths by how close it is to crops, houses and schools, anyone's: +2 if next to one, +1 if 2 squares away, 0 if farther (see add_factory_pollution in end-turn.bas)
CONST FEATURE_FISH_CATCH_FOOD = $2000 'alternate scoring: fishing boats count as food by the fish they catch in a turn, not by how many there are (see score_turn in end-turn.bas)
'the presets (see PRESETS on the options screen, and apply_options_preset in options.bas)
CONST FEATURE_FLAGS_ORIGINAL = FEATURE_PLAY_N_TURNS 'like the original game: none of W-Topia's own features
CONST FEATURE_FLAGS_W_TOPIA = FEATURE_FLAGS_ORIGINAL OR FEATURE_BUILDING_ANIMS OR FEATURE_REBEL_ANIM OR FEATURE_BUILDING_UPGRADES OR FEATURE_EXACT_LAND_EDGE OR FEATURE_FISH_CATCH_FOOD OR FEATURE_POLLUTION 'W-Topia's defaults
CONST FEATURE_FLAGS_DEFAULT = FEATURE_FLAGS_W_TOPIA 'what's on until changed on the options screen

'debugging (see debug.bas): set at build time, not on the options screen. leave them all 0 for a real build
'all commented out for now. to debug again, uncomment these, INCLUDE "debug.bas" in w-topia.bas, GOSUB init_debug_perf in
'init.bas, and the 'IF (DEBUG_...) lines with their 'END IF (and 'ELSEIF) lines in w-topia.bas, move-cursor.bas and sea.bas
' CONST DEBUG_PERF = 1 '1: the status bar shows how many passes of game_loop run per second, and the longest one (see debug.bas)
' CONST DEBUG_SKIP_LAND_EDGE = $01 'check_boat_land_edge (with FEATURE_EXACT_LAND_EDGE on, boats then go onto land)
' CONST DEBUG_SKIP_WEATHER = $02 'update_weather (the sea runs on the weather's timers, so this stops the pirates and fish too)
' CONST DEBUG_SKIP_SEA = $04 'update_sea (no pirates or fish)
' CONST DEBUG_SKIP_ANIM = $08 'update_anim_player and update_anim_global
' CONST DEBUG_SKIP_STATUS_BAR = $10 'update_status_bar
' CONST DEBUG_SKIP_MOVE = $20 'move_cursor (nothing moves)
' CONST DEBUG_SKIP_HURRICANE = $40 'check_boat_vs_hurricane
' CONST DEBUG_SKIP_KEYS = $80 'get_side_button_state, get_num_key_press and process_key_press (the buttons and keypad do nothing)
' CONST DEBUG_SKIP_SEA_MOVE = $100 'in the sea's tic, move_sea (pirates and fish stay where they spawn)
' CONST DEBUG_SKIP_SEA_INTERACT = $200 'in the sea's tic, pirate_interactions and fish_interactions
' CONST DEBUG_SKIP_SEA_SPRITES = $400 'show_sea_sprites (pirates and fish aren't drawn, though they still move and interact)
' CONST DEBUG_SKIP_BOAT_TURN = $800 'in move_cursor, a boat turning to face the way it moves (boats always face the way they faced)
' CONST DEBUG_SKIP = 0 'any of the DEBUG_SKIP_ bits above (more than one with OR, e.g. DEBUG_SKIP_SEA OR DEBUG_SKIP_ANIM): game_loop doesn't do those parts, to see how much time they take

CONST NTSC_FRAMES_PER_SEC = 60
CONST PAL_FRAMES_PER_SEC = 50
CONST SCORE_TO_WIN_UNIT = 250 'score_to_win is in these (see init_victory_settings)
CONST NO_ABSENT_PLAYER = 255 'absent_player when both players play (see init_feature_flags)
CONST N_PLAYERS = 2 'note that although this project generally works with N_PLAYERS const instead of a hardcoded 2, currently there are many assumptions of two such as the player_sprite_index vs. other_sprite_index, as well as other "other_*" variables
'the players take turns, one pass of game_loop each, for the work that doesn't need doing every frame (moving, the
'keypad and side buttons, the hurricane check, their number on the status bar), so it's half as much per frame. so a
'player's turn comes every PLAYER_TURN_PASSES passes; move_cursor adds that many frames' worth of move points, so the
'speeds stay the same (see move_cursor and player_turn). here, after N_PLAYERS, since a CONST can only use ones before it
CONST PLAYER_TURN_PASSES = N_PLAYERS

bit_mask:
    DATA $0001, $0002, $0004, $0008, $0010, $0020, $0040, $0080