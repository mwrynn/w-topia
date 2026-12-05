'********************************************
'*               weather.bas                *
'********************************************
'*                                          *
'*  weather: rain clouds, storm clouds and  *
'*  hurricanes. spawning, movement and      *
'*  animation match the original game       *
'*  (see TICTSK in the original, and the    *
'*  EXEC's sprite motion/animation, which   *
'*  were measured with the jzintv debugger) *
'*                                          *
'********************************************

CONST N_WEATHER = 2 'original uses 2 sprites (MOBs) for weather

'weather types
CONST WEATHER_NONE      = 0
CONST WEATHER_RAIN      = 1
CONST WEATHER_STORM     = 2
CONST WEATHER_HURRICANE = 3

'timing, from the original: EXEC "tics" are every 3 frames (20 per second)
CONST WEATHER_FRAMES_PER_TIC = 3 'spawning, velocity changes and movement happen once per tic
CONST WEATHER_FRAMES_PER_ANIM = 4 'EXEC animation steps every 4 frames
CONST WEATHER_ANIM_STEP = 160 '$A0: each animation step adds this to the anim fraction; carrying past 255 moves to the next frame
CONST WEATHER_ANIM_START_FRAC = 2 'anim fraction starts at $02 (EXEC anim word starts at $0280)

'spawning, from the original
CONST WEATHER_SPAWN_CHANCE = 100 '1 in 100 chance per tic of trying to spawn
CONST WEATHER_TYPE_CHANCE = 12 'then RANDOM(12): 0 = hurricane, 1-3 = storm, 4-11 = rain
CONST WEATHER_START_X = 27 'all weather starts here
CONST WEATHER_START_Y = 0
CONST WEATHER_START_VEL_X = 5
CONST WEATHER_START_VEL_Y = 4

'movement, from the original
CONST WEATHER_VEL_CHANGE_CHANCE = 10 '1 in 10 chance per tic, for each weather, of nudging velocity by 1 in a random direction
'(one RANDOM(WEATHER_VEL_CHANGE_CHANCE) per tic picks which one, if any: each still has its 1 in 10 chance, but two
'aren't nudged in the same tic, as they could be in the original, about 1 tic in 100; RANDOM takes time, so this
'saves one per tic. see weather_nudge_index)
CONST WEATHER_VEL_MULT = 8 'each tic, position (in 1/256 of a pixel) changes by velocity * 8
CONST WEATHER_KILL_X = 168 'weather is removed once its x reaches this (off the right edge)
CONST WEATHER_KILL_Y = 104 'weather is removed once its y reaches this (off the bottom edge); going off the left or top wraps around to a large number, so it is removed then too

'effects, from the original (WTHR_V_LAND): once per tic, for each weather that touched something drawn in the
'background during that tic, the card under it (same math as the original's MOB_TO_CARD) is checked
CONST WEATHER_DAMAGE_RAIN      = 0 'damage added to the owner's damage total, per tic, while over one of their items
CONST WEATHER_DAMAGE_STORM     = 1
CONST WEATHER_DAMAGE_HURRICANE = 5
CONST WEATHER_DAMAGE_LIMIT = 125 'once a player's damage total reaches this, the item under the weather is destroyed
CONST WEATHER_CASUALTIES_CHANCE = 101 'RANDOM(101): a destroyed building, crop or rebel costs its owner 0 to 100 people
CONST WEATHER_CROP_RAIN_LIMIT = 12 'every 12th tic of weather over a player's crops (any weather) earns them a gold bar

'PROCEDURE init_weather: initializes weather variables; no weather at start
'PRECONDITIONS:
'   none
'RETURNS:
'   all weather slots set to WEATHER_NONE
init_weather:   PROCEDURE
    DIM weather_type(N_WEATHER)
    DIM #weather_x(N_WEATHER) 'position in 1/256 of a pixel (integer pixel in the upper byte), like the original
    DIM #weather_y(N_WEATHER)
    DIM #weather_vel_x(N_WEATHER)
    DIM #weather_vel_y(N_WEATHER)
    DIM weather_anim_frame(N_WEATHER)
    DIM weather_anim_frac(N_WEATHER)
    DIM #weather_sprite_x(N_WEATHER) 'what gets passed to SPRITE, computed in update_weather_sprites
    DIM #weather_sprite_y(N_WEATHER)
    DIM #weather_sprite_a(N_WEATHER)
    DIM weather_tic_timer, weather_anim_timer
    DIM weather_bg_hit(N_WEATHER) '1 if the weather touched something drawn in the background during this tic
    DIM weather_damage(N_PLAYERS) 'damage total per player (TDMG in the original). weather_damage(0) is also borrowed by the title screen (see title.bas)
    DIM weather_crop_rain(N_PLAYERS) 'crop rain count per player (RCRP in the original)
    DIM weather_card, weather_owner 'for weather_hit_background
    DIM weather_damage_amount 'returned by get_weather_damage
    DIM weather_nudge_index 'which weather has its velocity nudged this tic, if it's a slot (see WEATHER_VEL_CHANGE_CHANCE)
    DIM weather_on_title '1 while the title screen is up: weather damages the letters of the name instead (see title_weather_hit_letter)

    weather_on_title = 0

    FOR i = 0 TO (N_WEATHER-1)
        weather_type(i) = WEATHER_NONE
        #weather_sprite_x(i) = 0 'not visible
        weather_bg_hit(i) = 0
    NEXT i

    FOR i = 0 TO (N_PLAYERS-1)
        weather_damage(i) = 0
        weather_crop_rain(i) = 0
    NEXT i

    weather_tic_timer = 0
    weather_anim_timer = 0
END

'PROCEDURE update_weather: called once per frame; handles spawning, movement and animation on the original game's schedule
'PRECONDITIONS:
'   init_weather has been called
'RETURNS:
'   all weather_* variables updated, including #weather_sprite_x/y/a for the SPRITE statements in game_loop
update_weather: PROCEDURE
    'background collisions build up over the frames of a tic, then get handled once per tic in weather_tic, like the original
    'COL0 and COL1 are the collision registers of sprites WEATHER_SPRITE_FIRST and WEATHER_SPRITE_FIRST + 1
    IF COL0 AND COL_HIT_BACKGROUND THEN
        weather_bg_hit(0) = 1
    END IF
    IF COL1 AND COL_HIT_BACKGROUND THEN
        weather_bg_hit(1) = 1
    END IF

    weather_tic_timer = weather_tic_timer + 1
    IF weather_tic_timer = WEATHER_FRAMES_PER_TIC THEN
        weather_tic_timer = 0
        GOSUB weather_tic
    END IF

    weather_anim_timer = weather_anim_timer + 1
    IF weather_anim_timer = WEATHER_FRAMES_PER_ANIM THEN
        weather_anim_timer = 0
        GOSUB weather_anim
    END IF

    'the sprites only change with a tic or an animation step; SPRITE's values stay put in between, so only then
    IF weather_tic_timer = 0 THEN
        GOSUB update_weather_sprites
        GOSUB show_weather_sprites
    ELSEIF weather_anim_timer = 0 THEN
        GOSUB update_weather_sprites
        GOSUB show_weather_sprites
    END IF
END

'PROCEDURE weather_tic: once per tic: maybe spawn weather, maybe nudge velocities, then move weather (same order as the original)
weather_tic:    PROCEDURE
    'maybe spawn new weather; the chance is only rolled when there's a free slot, since a roll with none free does
    'nothing (and RANDOM takes time). tmp1 is 1 if there's a free slot
    tmp1 = 0
    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) = WEATHER_NONE THEN
            tmp1 = 1
        END IF
    NEXT i
    IF tmp1 THEN
        IF RANDOM(WEATHER_SPAWN_CHANCE) = 0 THEN
            GOSUB spawn_weather
        END IF
    END IF

    'which one, if any, has its velocity nudged (see WEATHER_VEL_CHANGE_CHANCE); values past the last slot are no nudge
    weather_nudge_index = RANDOM(WEATHER_VEL_CHANGE_CHANCE)

    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) <> WEATHER_NONE THEN
            'maybe nudge velocity by 1 in a random direction (3 = right, 2 = left, 1 = down, 0 = up; same as original)
            IF weather_nudge_index = i THEN
                tmp1 = RANDOM(4)
                IF tmp1 = 3 THEN
                    #weather_vel_x(i) = #weather_vel_x(i) + 1
                ELSEIF tmp1 = 2 THEN
                    #weather_vel_x(i) = #weather_vel_x(i) - 1
                ELSEIF tmp1 = 1 THEN
                    #weather_vel_y(i) = #weather_vel_y(i) + 1
                ELSE
                    #weather_vel_y(i) = #weather_vel_y(i) - 1
                END IF
            END IF

            'move
            #weather_x(i) = #weather_x(i) + #weather_vel_x(i) * WEATHER_VEL_MULT
            #weather_y(i) = #weather_y(i) + #weather_vel_y(i) * WEATHER_VEL_MULT

            'remove once off screen
            IF (#weather_x(i) / 256) >= WEATHER_KILL_X THEN
                weather_type(i) = WEATHER_NONE
            ELSEIF (#weather_y(i) / 256) >= WEATHER_KILL_Y THEN
                weather_type(i) = WEATHER_NONE
            END IF

            'effects on whatever is under it
            IF weather_type(i) <> WEATHER_NONE THEN
                IF weather_bg_hit(i) THEN
                    GOSUB weather_hit_background
                END IF
            END IF
        END IF

        weather_bg_hit(i) = 0
    NEXT i
END

'PROCEDURE spawn_weather: starts new weather in the first free slot, if there is one; type is random with the original's odds
'PRECONDITIONS:
'   none
'RETURNS:
'   the new weather's weather_* variables (nothing changes if both slots are in use)
spawn_weather:  PROCEDURE
    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) = WEATHER_NONE THEN
            tmp1 = RANDOM(WEATHER_TYPE_CHANCE)
            IF tmp1 = 0 THEN
                weather_type(i) = WEATHER_HURRICANE
            ELSEIF tmp1 <= 3 THEN
                weather_type(i) = WEATHER_STORM
            ELSE
                weather_type(i) = WEATHER_RAIN
            END IF

            #weather_x(i) = WEATHER_START_X * 256
            #weather_y(i) = WEATHER_START_Y * 256
            #weather_vel_x(i) = WEATHER_START_VEL_X
            #weather_vel_y(i) = WEATHER_START_VEL_Y
            weather_anim_frame(i) = 0
            weather_anim_frac(i) = WEATHER_ANIM_START_FRAC
            GOSUB load_weather_cards
            RETURN 'only spawn one
        END IF
    NEXT i
END

'PROCEDURE weather_hit_background: what weather i does to the card under it (the original's WTHR_V_LAND)
'   items (buildings, crops, rebels, parked boats) add the weather's damage to their owner's damage total;
'   once that reaches WEATHER_DAMAGE_LIMIT the item is destroyed. then, if it's a crop, rain on crops is counted
'PRECONDITIONS:
'   i is the weather slot, and the weather is active
'RETURNS:
'   weather_damage, weather_crop_rain, #population, #money and #gold_this_turn for the owner, as applicable
'MODIFIES:
'   #backtab if a building, crop or rebel is destroyed; dying_boat_backtab_index if a parked boat sinks
weather_hit_background: PROCEDURE
    'card under pixel (x + 4, y + 4) of the weather, same as the original's MOB_TO_CARD and get_map_index_at_cursor
    'tmp1 is the weather's x, then its map tile x; tmp2 is its y, then its map tile y
    tmp1 = #weather_x(i) / 256
    tmp2 = #weather_y(i) / 256
    IF tmp1 < 4 THEN 'off the left or top edge of the screen: nothing there
        RETURN
    END IF
    IF tmp2 < 4 THEN
        RETURN
    END IF
    tmp1 = (tmp1 - 4) / 8
    tmp2 = (tmp2 - 4) / 8
    IF tmp1 >= 20 THEN
        RETURN
    END IF
    IF tmp2 >= 12 THEN
        RETURN
    END IF
    map_index = (16 * tmp2 + 4 * tmp2) + tmp1

    'on the title screen there are no items, just the name
    IF weather_on_title THEN
        GOSUB title_weather_hit_letter
        RETURN
    END IF

    'only items count: building, crop or rebel cards (land), or parked boat cards (water). these are GRAM cards, so
    'status bar text (GROM) can't be mistaken for one; and sinking boat cards come after CARD_NUM_FISHING_BOAT, so they don't count
    IF (#backtab(map_index) AND CARD_BASELINE) = 0 THEN
        RETURN
    END IF
    weather_card = cardnum_from_backtab(#backtab(map_index))
    IF weather_card < CARD_NUM_FIRST_BUILDING THEN
        RETURN
    END IF
    IF weather_card > CARD_NUM_FISHING_BOAT THEN
        IF cardnum_is_upgraded(weather_card) = 0 THEN 'a level 2 building counts, though its card comes later
            RETURN
        END IF
    END IF

    'owner: a parked boat's color, or the land's owner
    IF weather_card >= CARD_NUM_PT_BOAT AND weather_card <= CARD_NUM_FISHING_BOAT THEN
        IF pt_damaged(0) = map_index THEN 'a damaged parked PT boat may be flashing its other color (see pirate_bounty_tic)
            weather_owner = 0
        ELSEIF pt_damaged(1) = map_index THEN
            weather_owner = 1
        ELSEIF color_from_backtab(#backtab(map_index)) = player_color(0) THEN
            weather_owner = 0
        ELSE
            weather_owner = 1
        END IF
    ELSE
        GOSUB get_map_ownership
        weather_owner = map_ownership_result
    END IF

    'add damage
    GOSUB get_weather_damage
    tmp2 = weather_damage(weather_owner) + weather_damage_amount 'tmp2 is the owner's new damage total

    IF tmp2 < WEATHER_DAMAGE_LIMIT THEN
        weather_damage(weather_owner) = tmp2
        GOSUB weather_rain_on_crops
        RETURN
    END IF

    'destroyed!
    IF weather_card >= CARD_NUM_PT_BOAT AND weather_card <= CARD_NUM_FISHING_BOAT THEN
        'parked boat sinks, with the same sinking animation as when a PT boat rams it. only one sinks at a time, so if one
        'is already sinking this boat survives. like the original, the damage total isn't updated when a boat sinks,
        'so the next item touched is destroyed right away
        IF dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
            dying_boat_backtab_index = map_index
            GOSUB play_sfx_sink
        END IF
        RETURN
    END IF

    'building, crop or rebel: back to plain land, and people die (population stops at 0; the original doesn't check, and wraps around)
    tmp1 = RANDOM(WEATHER_CASUALTIES_CHANCE)
    IF #population(weather_owner) > tmp1 THEN
        #population(weather_owner) = #population(weather_owner) - tmp1
    ELSE
        #population(weather_owner) = 0
    END IF
    IF #feature_flags AND FEATURE_BUILDING_ANIMS THEN
        destroy_building_anim_reverse_param = 0
        destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_REMOVE_BUILDING
        GOSUB start_destroy_building_anim 'it crumbles, then remove_building puts back the land
    ELSE
        GOSUB remove_building
    END IF
    weather_damage(weather_owner) = 0
    GOSUB play_sfx_smite
END

'PROCEDURE get_weather_damage: how much damage weather i does per tic to whatever it's over
'PRECONDITIONS:
'   i is the weather slot, and the weather is active
'RETURNS:
'   weather_damage_amount
get_weather_damage: PROCEDURE
    IF weather_type(i) = WEATHER_HURRICANE THEN
        weather_damage_amount = WEATHER_DAMAGE_HURRICANE
    ELSEIF weather_type(i) = WEATHER_STORM THEN
        weather_damage_amount = WEATHER_DAMAGE_STORM
    ELSE
        weather_damage_amount = WEATHER_DAMAGE_RAIN
    END IF
END

'PROCEDURE weather_rain_on_crops: counts weather over a crop (twice for a level 2 crop); every WEATHER_CROP_RAIN_LIMIT, the owner earns a gold bar
'PRECONDITIONS:
'   weather_card and weather_owner are set (see weather_hit_background)
weather_rain_on_crops:  PROCEDURE
    IF weather_card <> CARD_NUM_CROPS THEN
        IF weather_card <> CARD_NUM_CROPS_2 THEN 'a level 2 crop too
            RETURN
        END IF
    END IF

    'a level 2 crop (FEATURE_BUILDING_UPGRADES) counts each tic twice, so it earns twice the gold
    IF weather_card = CARD_NUM_CROPS_2 THEN
        weather_crop_rain(weather_owner) = weather_crop_rain(weather_owner) + 2
    ELSE
        weather_crop_rain(weather_owner) = weather_crop_rain(weather_owner) + 1
    END IF
    IF weather_crop_rain(weather_owner) >= WEATHER_CROP_RAIN_LIMIT THEN '>=: counting by 2 can step past it (WEATHER_CROP_RAIN_LIMIT is even, but a level 1 crop can make it odd first)
        weather_crop_rain(weather_owner) = weather_crop_rain(weather_owner) - WEATHER_CROP_RAIN_LIMIT 'what's past it carries over
        #money(weather_owner) = #money(weather_owner) + 1
        #gold_this_turn(weather_owner) = #gold_this_turn(weather_owner) + 1 'earned, for the GDP score (see end-turn.bas)
        GOSUB play_sfx_crop_rain
    END IF
END

'PROCEDURE check_boat_vs_hurricane: a hurricane sinks a boat that a player is controlling (rain and storm clouds don't)
'   PT boats sink with the same animation as fishing boats, as in the original
'PRECONDITIONS:
'   p is set
'   #col(p) has been captured this frame
'RETURNS:
'   current_form, other_current_form if the boat sinks
check_boat_vs_hurricane:    PROCEDURE
    IF current_form(p) <> FORM_PT_BOAT THEN
        IF current_form(p) <> FORM_FISHING_BOAT THEN
            RETURN
        END IF
    END IF
    IF (#col(p) AND WEATHER_COL_BITS) = 0 THEN 'not touching any weather (most of the time), so no need to look closer
        RETURN
    END IF

    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) = WEATHER_HURRICANE THEN
            IF #col(p) AND bit_mask(WEATHER_SPRITE_FIRST + i) THEN
                current_form(p) = FORM_DYING_FISHING_BOAT
                other_current_form(p XOR 1) = FORM_DYING_FISHING_BOAT
                GOSUB play_sfx_sink
                RETURN
            END IF
        END IF
    NEXT i
END

'PROCEDURE weather_anim: once per animation step, advance each weather's animation the way the EXEC does
weather_anim:   PROCEDURE
    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) <> WEATHER_NONE THEN
            IF weather_anim_frac(i) >= (256 - WEATHER_ANIM_STEP) THEN 'fraction is about to carry, so move to next frame
                weather_anim_frame(i) = weather_anim_frame(i) + 1

                IF weather_type(i) = WEATHER_HURRICANE THEN
                    IF weather_anim_frame(i) = HURRICANE_ANIM_N_FRAMES THEN
                        weather_anim_frame(i) = 0
                    END IF
                ELSE
                    IF weather_anim_frame(i) = RAIN_CLOUD_ANIM_N_FRAMES THEN
                        weather_anim_frame(i) = 0
                    END IF
                END IF
                GOSUB load_weather_cards
            END IF

            weather_anim_frac(i) = weather_anim_frac(i) + WEATHER_ANIM_STEP 'wraps past 255, keeping the remainder like the EXEC
        END IF
    NEXT i
END

'PROCEDURE load_weather_cards: loads weather i's current frame into its 2 GRAM cards (CARD_NUM_WEATHER + i * 2), so that
'   only the frames on screen take GRAM, instead of every frame of every kind of weather. the cards are copied at the
'   next frame. weather 0 uses DEFINE and weather 1 uses DEFINE ALTERNATE, so both can change in the same frame (if
'   anything else used DEFINE in the same frame, only the last one would be copied)
'PRECONDITIONS:
'   i is the weather slot, and the weather is active
'RETURNS:
'   nothing
load_weather_cards: PROCEDURE
    'a 16-row frame is 2 cards, which is 8 words of BITMAP data (2 rows per word)
    IF i = 0 THEN
        IF weather_type(0) = WEATHER_HURRICANE THEN
            DEFINE CARD_NUM_WEATHER, 2, VARPTR hurricane_bitmaps(weather_anim_frame(0) * 8)
        ELSE
            DEFINE CARD_NUM_WEATHER, 2, VARPTR rain_cloud_bitmaps(weather_anim_frame(0) * 8)
        END IF
    ELSE
        IF weather_type(1) = WEATHER_HURRICANE THEN
            DEFINE ALTERNATE CARD_NUM_WEATHER + 2, 2, VARPTR hurricane_bitmaps(weather_anim_frame(1) * 8)
        ELSE
            DEFINE ALTERNATE CARD_NUM_WEATHER + 2, 2, VARPTR rain_cloud_bitmaps(weather_anim_frame(1) * 8)
        END IF
    END IF
END

'PROCEDURE show_weather_sprites: puts the weather sprites on screen (with the values from update_weather_sprites); called
'   by update_weather when they change
show_weather_sprites:   PROCEDURE
    SPRITE WEATHER_SPRITE_FIRST, #weather_sprite_x(0), #weather_sprite_y(0), #weather_sprite_a(0)
    SPRITE WEATHER_SPRITE_FIRST + 1, #weather_sprite_x(1), #weather_sprite_y(1), #weather_sprite_a(1)
END

'PROCEDURE update_weather_sprites: computes the x, y and card values that game_loop passes to SPRITE for each weather
'   rain and storm: double width, 16 rows at half height (2 cards wide, 1 card tall), like the original
'   hurricane: double width, 16 rows at double height (2 cards wide, 2 cards tall with its blank bottom half), like the original
update_weather_sprites: PROCEDURE
    FOR i = 0 TO (N_WEATHER-1)
        IF weather_type(i) = WEATHER_NONE THEN
            #weather_sprite_x(i) = 0 'not visible
        ELSE
            #weather_sprite_x(i) = (#weather_x(i) / 256) + X_VISIBLE + X_DOUBLE_SIZE + X_INTERACT

            IF weather_type(i) = WEATHER_HURRICANE THEN
                #weather_sprite_y(i) = (#weather_y(i) / 256) + Y_16_ROWS + Y_DOUBLE_SCALE
                #weather_sprite_a(i) = CARD_BASELINE + WHITE + (CARD_NUM_WEATHER + i * 2) * CARD_MULT 'its cards have its current frame (see load_weather_cards)
            ELSE
                #weather_sprite_y(i) = (#weather_y(i) / 256) + Y_16_ROWS + Y_HALF_SCALE

                IF weather_type(i) = WEATHER_STORM THEN
                    #weather_sprite_a(i) = CARD_BASELINE + BLACK + (CARD_NUM_WEATHER + i * 2) * CARD_MULT
                ELSE
                    'gray is color 8, so its high bit goes in bit 12, same as for player colors in init_cursor
                    #weather_sprite_a(i) = CARD_BASELINE + (GRAY AND $7) + $1000 + (CARD_NUM_WEATHER + i * 2) * CARD_MULT
                END IF
            END IF
        END IF
    NEXT i
END
