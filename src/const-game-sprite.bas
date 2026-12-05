CONST CURSOR_X_PARAMS = X_INTERACT + X_VISIBLE + X_NORMAL_SIZE

'hardware sprite numbers, same as the original game: lower numbered sprites draw on top, so weather is drawn over the players
CONST WEATHER_SPRITE_FIRST = 0 'weather uses sprites 0 and 1
CONST WEATHER_COL_BITS = $0003 'the bits for the weather's sprites in a sprite's collision bits (bit_mask of sprites 0 and 1)
CONST PLAYER_SPRITE_FIRST = 2 'players use sprites 2 and 3
CONST SEA_SPRITE_FIRST = 4 'pirates use sprites 4 and 5, and schools of fish 6 and 7 (see sea.bas)
