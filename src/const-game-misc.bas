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
CONST FEATURE_BUILDING_UPGRADES = $0004 'not used yet
CONST FEATURE_WOMPUS = $0008 'not used yet
CONST FEATURE_PIRATE_BOUNTY = $0010 'not used yet
CONST FEATURE_PLAYER_1_CPU = $0020 'player 1 is the computer instead of a human; not used yet
CONST FEATURE_PLAYER_2_CPU = $0040 'player 2 is the computer instead of a human; not used yet
CONST FEATURE_SUPER_PIRATES = $0080 'not used yet
CONST FEATURE_SPECIAL_EVENTS = $0100 'not used yet
CONST FEATURE_DANGEROUS_COASTS = $0200 'not used yet
CONST FEATURE_EXACT_LAND_EDGE = $0400 'boats vs. land use the console's own pixel collision detection; not used yet
CONST FEATURE_REBEL_ANIM = $0800 'a new rebel rises up out of the ground (see bitmap-materialize-rebel-anim.bas)
CONST FEATURE_PLAY_N_TURNS = $1000 'the game lasts a term of office (a number of turns); if off, the parameters screen doesn't ask for it (see game-params.bas)
CONST FEATURE_FLAGS_DEFAULT = FEATURE_PLAY_N_TURNS 'what's on until changed on the options screen

CONST NTSC_FRAMES_PER_SEC = 60
CONST PAL_FRAMES_PER_SEC = 50
CONST N_PLAYERS = 2 'note that although this project generally works with N_PLAYERS const instead of a hardcoded 2, currently there are many assumptions of two such as the player_sprite_index vs. other_sprite_index, as well as other "other_*" variables

bit_mask:
    DATA $0001, $0002, $0004, $0008, $0010, $0020, $0040, $0080