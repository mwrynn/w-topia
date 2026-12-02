'********************************************
'*                 title.bas                *
'********************************************
'*                                          *
'*  title screen shown before the game      *
'*  starts; modeled after the original      *
'*  game's (EXEC) title screen, but drawn   *
'*  like the game screen: an island in the  *
'*  sea, with the name on it, and weather   *
'*  moving over it like in the game, while  *
'*  music plays (see music-title.bas)       *
'*                                          *
'********************************************

'screen positions (row*20 + col) for each line of the title screen
CONST TITLE_POS_PRESENTER = 62 'row 3, col 2  "Mark W presents"
CONST TITLE_POS_GAME_NAME = 126 'row 6, col 6  "W-TOPIA", on the island
CONST TITLE_POS_AFTER_GAME_NAME = TITLE_POS_GAME_NAME + 7 'the land card right after "W-TOPIA"
CONST TITLE_POS_REMAKE    = 203 'row 10, col 3 "a 2026 remake"
CONST TITLE_POS_OPTIONS   = 224 'row 11, col 4 "0 = OPTIONS"

'colored bars along the top, like the original; left 4 use card 165, right 4 use card 164
CONST TITLE_COLOR_BAR_ROW_POS = 20 'row 1

'weather damages the letters of the name like it does items in the game (see title_weather_hit_letter); a destroyed letter comes back after a while
CONST TITLE_N_LETTERS = 7 '"W-TOPIA"
CONST TITLE_LETTER_RESPAWN_TIME = (480 - DESTROY_BUILDING_ANIM_TOTAL_FRAMES) / 2 'in units of 2 frames (so it fits in 8 bits); then the reverse destruction animation plays, so a letter is gone about 8 seconds (480 frames) in all

'title_name_cardnums: the GROM card of each letter of the name, "W-TOPIA" (a character's GROM card is its ASCII code - 32).
'the name is drawn from these, and destroyed letters are put back from them, so they don't need to be saved anywhere
title_name_cardnums:
    DATA 55, 13, 52, 47, 48, 41, 33 'W - T O P I A

'to save memory, the title screen borrows variables from the game that aren't in use yet (init sets them up for the game afterward):
'   weather_damage(0): the name's damage total, like a player's
'   seconds_left: time until the destroyed letters start coming back, in units of 2 frames; 0 if no letter is gone.
'       there's just this one timer: each letter destroyed starts it over, and when it's up, all the gone letters come back together

'title_cards: like map_cards, the cards for the whole screen: a sideways oval island in the middle of the sea,
'made of the same land cards as the game's islands. it's 5 rows tall and centered on column 9, so the name
'(row 6, columns 6-12) is in the middle of it. cards with a ragged edge only have water on that side; where there's
'land next to a card, that side is solid (e.g. only MM is used for the top edge, since its bottom is solid), so
'there are no gaps inside the island
title_cards:
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,AA,OO,GG,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,GG,MM,MM,XX,MM,XX,XX,MM,MM,MM,BB,OO,OO,OO,OO,OO
    DATA OO,OO,OO,GG,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,BB,OO,OO,OO,OO
    DATA OO,OO,OO,OO,EE,FF,XX,XX,XX,XX,XX,XX,XX,QQ,II,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,EE,FF,QQ,FF,XX,QQ,II,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,HH,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO

'title_color_bar_bitmap: same as GROM card 164 (right half filled). pastel colors (8-15) only work on GRAM cards in
'color stack mode; on a GROM card the high color bit (bit 12) switches the card to colored squares mode instead
title_color_bar_bitmap:
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"
    BITMAP "....XXXX"

'PROCEDURE title_screen: shows the title screen and waits for the player to press anything to continue
'PRECONDITIONS:
'   none
'PARAMETERS:
'   none
'RETURNS:
'   key_pressed(0) (borrowed; see game-params.bas): the key that was pressed to continue, or KEY_NOTHING if it wasn't a key
'NOTES:
'   init must be called afterward, since it does the CLS and MODE for the game screen
title_screen:   PROCEDURE
    CLS
    MODE 0, BLUE, TAN, BLUE, TAN 'same as the game screen (see init)
    WAIT
    DEFINE CARD_NUM_LAND, 16, land_bitmaps 'land cards, since init (which also loads them) hasn't run yet
    WAIT
    DEFINE CARD_NUM_LAND_2, 1, land_bitmaps_2
    WAIT
    DEFINE CARD_NUM_TITLE_COLOR_BAR, 1, title_color_bar_bitmap
    WAIT
    DEFINE CARD_NUM_DESTROY_BUILDING_ANIM, 6, destroy_building_anim_bitmaps
    WAIT
    GOSUB init_weather
    GOSUB init_destroy_building_anims

    SCREEN title_cards

    PRINT AT TITLE_POS_PRESENTER COLOR WHITE, "Mark W presents"
    PRINT AT TITLE_POS_REMAKE COLOR WHITE, "a 2026 remake"
    PRINT AT TITLE_POS_OPTIONS COLOR WHITE, "0 = OPTIONS"

    'name in black (color 0, so just the card) on the island, with no letter gone
    FOR i = 0 TO (TITLE_N_LETTERS-1)
        #backtab(TITLE_POS_GAME_NAME + i) = title_name_cardnums(i) * CARD_MULT
    NEXT i
    seconds_left = 0 '(borrowed; see above)
    'like a building (see set_building), the name's first card has the background bit on so the background switches to
    'tan, and the land card after it has the bit on to switch back to blue
    #backtab(TITLE_POS_GAME_NAME) = #backtab(TITLE_POS_GAME_NAME) OR #COLOR_STACK_BG_SHIFT
    #backtab(TITLE_POS_AFTER_GAME_NAME) = #backtab(TITLE_POS_AFTER_GAME_NAME) OR #COLOR_STACK_BG_SHIFT
    weather_damage(0) = 0 'init_weather already did this, but this makes it clear
    weather_on_title = 1

    'colored bars along the top
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 2 COLOR WHITE, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 4 COLOR YELLOW, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 6 COLOR GREEN, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 8 COLOR DARK_GREEN, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 11 COLOR TAN, "\164"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 13 COLOR RED, "\164"
    #backtab(TITLE_COLOR_BAR_ROW_POS + 15) = CARD_BASELINE + (PURPLE AND $7) + $1000 + CARD_NUM_TITLE_COLOR_BAR * CARD_MULT 'the original has blue here, but that disappears on the blue sea. high color bit goes in bit 12
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 17 COLOR BLACK, "\164"

    'music: 2 voices, so PLAY SIMPLE (2 channels) is enough
    PLAY SIMPLE
    PLAY VOLUME 15 'full volume; the IntyBASIC manual says volume starts at 0 (silence)
    PLAY title_music

    'wait for any input on either controller, with weather moving over the island like in the game
    DO
        GOSUB show_weather_sprites
        GOSUB update_weather
        GOSUB update_destroy_building_anims
        GOSUB update_title_letters
        WAIT
    LOOP WHILE CONT = 0

    'the music keeps playing, through the options screen if that's next (see main and stop_title_music)

    'wait for release so that the press doesn't carry over into the game, and meanwhile see which key it was, if it was one
    '(0 means the options screen; see main). IntyBASIC only updates CONT1.key and CONT2.key once a key has read the same for
    '3 WAITs in a row, so it isn't known yet on the frame the press is first seen in CONT
    last_num_key_pressed(0) = KEY_NOTHING '(borrowed; see game-params.bas) the key seen so far
    DO
        GOSUB show_weather_sprites
        GOSUB update_weather
        GOSUB update_destroy_building_anims
        GOSUB update_title_letters
        WAIT
        GOSUB get_params_key_press
        IF key_pressed(0) <> KEY_NOTHING THEN
            last_num_key_pressed(0) = key_pressed(0)
        END IF
    LOOP WHILE CONT <> 0
    key_pressed(0) = last_num_key_pressed(0)

    'take the weather off the screen, so it doesn't stay frozen over the next screen
    GOSUB init_weather
    GOSUB show_weather_sprites
END

'PROCEDURE title_weather_hit_letter: weather i is over the card at map_index on the title screen; if it's a letter of the
'   name, the weather's damage is added to the name's damage total (same amounts as in the game), and once that reaches
'   WEATHER_DAMAGE_LIMIT the letter crumbles (always, unlike in the game) and is gone for a while (see update_title_letters).
'   no sound for now, since the music uses the sound channels
'PRECONDITIONS:
'   i is the weather slot, and the weather is active
'   map_index is the card under the weather (see weather_hit_background)
'RETURNS:
'   weather_damage(0) (the name's damage total)
'MODIFIES:
'   #backtab (through start_destroy_building_anim) and seconds_left (borrowed; see above) if a letter is destroyed
title_weather_hit_letter:   PROCEDURE
    IF map_index < TITLE_POS_GAME_NAME THEN
        RETURN
    END IF
    IF map_index >= TITLE_POS_AFTER_GAME_NAME THEN
        RETURN
    END IF
    'only the letter itself: not while it's crumbling, gone, or coming back. compares the whole card (not just the
    'card number), since a GRAM animation card can have the same number as a GROM letter
    IF (#backtab(map_index) AND #NEGATE_COLOR_STACK_BG_SHIFT) <> title_name_cardnums(map_index - TITLE_POS_GAME_NAME) * CARD_MULT THEN
        RETURN
    END IF

    GOSUB get_weather_damage
    weather_damage(0) = weather_damage(0) + weather_damage_amount
    IF weather_damage(0) < WEATHER_DAMAGE_LIMIT THEN
        RETURN
    END IF

    'destroyed! it crumbles, leaving a blank card (GROM card 0, the space); the color stack bit is kept, so the background stays tan
    weather_damage(0) = 0
    destroy_building_anim_reverse_param = 0
    destroy_building_anim_end_param = 0
    GOSUB start_destroy_building_anim
    seconds_left = TITLE_LETTER_RESPAWN_TIME 'starts over, even if another letter is already gone, so they come back together
END

'PROCEDURE update_title_letters: called once per frame on the title screen; when the time is up, all the destroyed letters
'   come back together, each with the destruction animation in reverse (if more are gone than there are animation slots,
'   the rest just reappear; see start_destroy_building_anim)
'PRECONDITIONS:
'   title_screen has drawn the name
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab (through start_destroy_building_anim) and seconds_left (borrowed; see above); map_index
update_title_letters:   PROCEDURE
    IF FRAME AND 1 THEN 'the time counts in units of 2 frames
        RETURN
    END IF
    IF seconds_left = 0 THEN 'no letter is gone
        RETURN
    END IF

    seconds_left = seconds_left - 1
    IF seconds_left THEN
        RETURN
    END IF

    'time's up: un-crumble the gone letters, which are the ones that are blank cards (since the timer starts over with
    'each letter destroyed, their crumbling all finished long ago); each letter is put back when its animation is done
    FOR i = 0 TO (TITLE_N_LETTERS-1)
        IF (#backtab(TITLE_POS_GAME_NAME + i) AND #NEGATE_COLOR_STACK_BG_SHIFT) = 0 THEN
            map_index = TITLE_POS_GAME_NAME + i
            destroy_building_anim_reverse_param = 1
            destroy_building_anim_end_param = title_name_cardnums(i)
            GOSUB start_destroy_building_anim
        END IF
    NEXT i
END

'PROCEDURE stop_title_music: stops the title music (which keeps playing through the options screen), and turns off the
'   sound channels as the IntyBASIC manual says to, so the next screens' sounds work normally
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
stop_title_music:   PROCEDURE
    PLAY NONE
    SOUND SOUND_CHANNEL_A, 1, 0
    SOUND SOUND_CHANNEL_B, 1, 0
    SOUND SOUND_CHANNEL_C, 1, 0
    SOUND SOUND_NOISE_AND_MIX_REGISTER, 1, SOUND_MIX_ALL_TONES
END
