'********************************************
'*                 sea.bas                  *
'********************************************
'*                                          *
'*  pirates and schools of fish: spawning,  *
'*  movement, animation and what they do,   *
'*  matching the original game (see TICTSK, *
'*  the MOB tables at $5CF2-$5D07 and the   *
'*  handlers they point to, in the original)*
'*                                          *
'********************************************

'the sea's sprites, like the original's MOBs 4-7: slots 0 and 1 are pirates, 2 and 3 schools of fish (sprite SEA_SPRITE_FIRST + slot)
CONST N_SEA = 4
CONST SEA_FIRST_FISH = 2 'slots before this one are pirates

'pirate bounty (FEATURE_PIRATE_BOUNTY; not in the original): a PT boat on top of a pirate heats it up, black to red
'to yellow to white-hot, 4 seconds of contact each, and then it sinks, with a bounty for whoever's on it then (split if both
'players are). off it, it cools back down, a color a second. its heat is kept in #sea_anim's high byte (the slot's
'counter, which a pirate only uses while it's sinking; see sea_counter), so it needs no RAM of its own: contact adds 1
'every other tic of the pirate's (every 6 frames, so 40 is 4 seconds), and no contact takes away 2 every tic (40 a
'second)
CONST PIRATE_HEAT_PER_COLOR = 40
CONST PIRATE_HEAT_SINK = 160 '4 colors' worth: black, red, yellow, white, then it sinks
CONST PIRATE_HEAT_COOL = 2
CONST PIRATE_BOUNTY = 10 'gold, counted as earned (for the GDP score); split in half if both players are on it
'a parked PT boat under a pirate (the square under its middle) heats it up too, the same as one being steered; it
'doesn't hold the pirate still, though, as a steered one's contact does, so a nudge can carry it off
'PT boats can lose: each time a pirate gets hotter by a color, or sinks, each PT boat on it has a 3 in 40 (7.5%) chance
'of being damaged (one at a time per player; see pt_damaged): it flashes, and if it's still on a pirate that gets
'hotter again, or sinks, it's sunk. off every pirate, it's mended right away
CONST PT_DAMAGE_OUT_OF = 40
CONST PT_DAMAGE_IN = 3
pirate_heat_colors: 'a sprite's color by how hot it is (colors 8-15 would have their high bit in bit 12). orange was
'too close to red to tell apart, so the last one is white
    DATA BLACK, RED, YELLOW, WHITE

'spawning, from the original: once per tic, a 1 in 20 chance of a new school of fish and a 1 in 100 chance of a new
'pirate, in the first free slot. either starts near one of the corners: at the left edge moving right or the right
'edge moving left, at a random height near the top or the bottom
CONST SEA_FISH_SPAWN_CHANCE = 20
CONST SEA_PIRATE_SPAWN_CHANCE = 100
CONST SEA_START_X_LEFT = 0
CONST SEA_START_X_RIGHT = 167
CONST SEA_START_Y_TOP = 8 'plus RANDOM(SEA_START_Y_RANGE)
CONST SEA_START_Y_BOTTOM = 80
CONST SEA_START_Y_RANGE = 8
CONST SEA_START_VEL_X = 3 'slow, to the right from the left edge or to the left from the right edge; no y velocity

'movement, from the original: like weather, a 1 in 10 chance per tic, for each pirate and each school of fish, of nudging
'velocity by 1 in a random direction, and the same speed and offscreen limits (see weather.bas). as for weather, one
'RANDOM per pass picks which one, if any, of the slots done that pass (see SEA_TIC_PHASE_SPAWN and sea_nudge_slot)
CONST SEA_VEL_CHANGE_CHANCE = 10

'every slot's bit (see sea_sprites_changed)
CONST SEA_ALL_SLOTS = $0F

'their size on screen, for keeping them off the land (see sea_overlaps_land)
CONST PIRATE_HEIGHT = 4 'half height (see show_sea_sprites)
CONST FISH_HEIGHT = 8
'which corners sea_overlaps_land checks (sea_overlap_corners): a bit each for top left, top right, bottom left and bottom
'right (bit_mask(0) to bit_mask(3)). a move of a few pixels can only put the corners on the side it moves toward onto a
'new square, since the sprite is at most 8 pixels, so it spans at most 2 squares each way, and the other corners are on
'squares it was already on
CONST SEA_CORNERS_ALL = $0F
CONST SEA_CORNERS_RIGHT = $0A
CONST SEA_CORNERS_LEFT = $05
CONST SEA_CORNERS_DOWN = $0C
CONST SEA_CORNERS_UP = $03

'what they do, from the original
CONST FISH_CATCH_LIMIT = 50 'every 50 tics a school of fish is over or touching a player's fishing boat earns them a gold bar
CONST PIRATE_RAID_LIMIT = 20 'after 20 tics of pirates over a player's parked fishing boat, it sinks

'animation: a school of fish loops through its 4 frames on the EXEC's animation schedule, like weather (see weather_anim).
'the EXEC's animation step (at $1448 in the EXEC ROM) adds ((word >> 2) AND $FC) to the high byte of a MOB's animation
'word, and moves to the next frame when that carries. the original sets a school of fish's word to $D8C0, so its step
'is $30 (the weather's $0280 gives the $A0 measured for it), starting at $D8: a new frame about every 21 frames
CONST FISH_ANIM_N_FRAMES = 4
CONST FISH_ANIM_STEP = $30
CONST FISH_ANIM_START_FRAC = $D8

'when the sea's tic and animation step happen, as values of the weather's timers, which count passes of the game loop
'(see update_sea). a tic's work is spread over all three passes of a tic (WEATHER_FRAMES_PER_TIC), so no pass has
'much of it: spawning and slot 0 (a pirate) a pass after the weather's tic, slots 1 and 2 (a pirate and a school of
'fish) the pass after that, and slot 3 (a school of fish) with the weather's own tic. each one still moves once per tic
'(every 3 passes), in the original's order of slots, just not all on the same pass. (this assumes N_SEA is 4)
CONST SEA_TIC_PHASE_SPAWN = 1 'spawning, and slot 0
CONST SEA_TIC_PHASE_MIDDLE = 2 'slots 1 and 2
CONST SEA_TIC_PHASE_LAST = 0 'slot 3, with the weather's tic
CONST SEA_ANIM_PHASE = 2

'#sea_anim: what each slot is doing, in its low byte, and an 8-bit counter in its high byte: for a school of fish, its
'animation fraction (see FISH_ANIM_STEP); for a sinking pirate, the frames until its next sinking frame
CONST SEA_ANIM_FRAME = $0007 'a school of fish's animation frame, or a sinking pirate's frame (see bitmap-destroy-fishing-boat-anim.bas)
CONST SEA_ANIM_MIRROR = $0008 'facing left (moving left, or it was the last time it moved sideways)
CONST SEA_ANIM_SINKING = $0010 'a pirate sinking (a hurricane got it)
CONST SEA_ANIM_ACTIVE = $0020 'in use; #sea_anim is 0 for a free slot

'PROCEDURE init_sea: no pirates or fish at start
'PRECONDITIONS:
'   none
'RETURNS:
'   all sea slots free, fishing and raid counts at 0
init_sea:   PROCEDURE
    DIM #sea_x(N_SEA) 'position in 1/256 of a pixel (integer pixel in the upper byte), like weather
    DIM #sea_y(N_SEA)
    DIM #sea_anim(N_SEA) 'see SEA_ANIM_FRAME
    DIM #sea_vel_x(N_SEA)
    DIM #sea_vel_y(N_SEA)
    DIM fish_catch(N_PLAYERS) 'tics of fish at each player's fishing boats since their last gold bar (FISH in the original)
    DIM pirate_raid(N_PLAYERS) 'tics of pirates over each player's parked fishing boats since one last sank ($195 in the original)
    DIM sea_sprites_changed 'a bit per slot (bit_mask(i)): its sprite's position, picture or facing has changed (see update_sea)
    DIM sea_n_sinking 'how many pirates are sinking, so update_sea only looks for them when there are some
    DIM sea_overlap_corners 'parameter for sea_overlaps_land: which corners to check (SEA_CORNERS_)
    DIM sea_nudge_slot 'which slot has its velocity nudged this tic, if any (see SEA_VEL_CHANGE_CHANCE and sea_tic_slot)
    DIM sea_map_index(N_SEA) 'the square under the middle of each slot's sprite (see get_sea_map_index), kept so it's only
                             'worked out again when the sprite gets to a new pixel (see spawn_sea and move_sea)

    FOR i = 0 TO (N_SEA-1)
        #sea_anim(i) = 0
    NEXT i
    FOR i = 0 TO (N_PLAYERS-1)
        fish_catch(i) = 0
        pirate_raid(i) = 0
    NEXT i
    sea_sprites_changed = SEA_ALL_SLOTS 'so update_sea takes the sprites off the screen
    sea_n_sinking = 0
END

'helper macros for #sea_anim (after init_sea, which DIMs it)
DEF FN sea_active(slot) = (#sea_anim(slot) AND SEA_ANIM_ACTIVE) 'non-zero if slot is in use
DEF FN sea_counter(slot) = (#sea_anim(slot) / 256) 'slot's 8-bit counter (see SEA_ANIM_FRAME)

'PROCEDURE update_sea: called once per frame, after update_weather: the sea shares the weather's tic and animation
'   timers, since in the original the EXEC drives them all (see SEA_TIC_PHASE_SPAWN)
'PRECONDITIONS:
'   init_sea has been called; #col has been captured this frame
'RETURNS:
'   the sea_* variables updated
update_sea: PROCEDURE
    IF sea_n_sinking THEN 'only pirates sink
        FOR i = 0 TO (SEA_FIRST_FISH-1)
            IF #sea_anim(i) AND SEA_ANIM_SINKING THEN
                GOSUB sink_pirate_step
            END IF
        NEXT i
    END IF

    'the sea's tic is spread over the three passes of a tic, so no pass has much of it (which can make that pass run
    'long, so the game misses a frame; see SEA_TIC_PHASE_SPAWN); the animation step comes every 4 passes.
    'sea_nudge_slot: which of the slots done this pass has its velocity nudged, if any (see SEA_VEL_CHANGE_CHANCE): each
    'one's 1 in SEA_VEL_CHANGE_CHANCE, the same as one RANDOM each, but one RANDOM per pass (the pass's first slot plus
    'RANDOM: values past the pass's last slot are no nudge)
    IF weather_tic_timer = SEA_TIC_PHASE_SPAWN THEN
        GOSUB spawn_sea_maybe
        sea_nudge_slot = RANDOM(SEA_VEL_CHANGE_CHANCE)
        i = 0
        GOSUB sea_tic_slot
    ELSEIF weather_tic_timer = SEA_TIC_PHASE_MIDDLE THEN
        sea_nudge_slot = 1 + RANDOM(SEA_VEL_CHANGE_CHANCE)
        FOR i = 1 TO 2
            GOSUB sea_tic_slot
        NEXT i
    ELSEIF weather_tic_timer = SEA_TIC_PHASE_LAST THEN
        sea_nudge_slot = 3 + RANDOM(SEA_VEL_CHANGE_CHANCE)
        i = 3
        GOSUB sea_tic_slot
    END IF

    IF weather_anim_timer = SEA_ANIM_PHASE THEN
        GOSUB fish_anim
    END IF

    'the sprites only when something about them changed (a new pixel, frame or facing, or one appearing or going away),
    'since SPRITE's values stay put in between; and only the ones that changed (see show_sea_sprites)
    IF sea_sprites_changed THEN
        'IF (DEBUG_SKIP AND DEBUG_SKIP_SEA_SPRITES) = 0 THEN
        GOSUB show_sea_sprites 'it reads which ones changed
        'END IF
        sea_sprites_changed = 0
    END IF
END

'PROCEDURE spawn_sea_maybe: once per tic, before the slots' tic work (see sea_tic_slot): maybe spawns a school of fish
'   and a pirate (if there's a free slot for it), as the original does at the start of its tic
'RETURNS:
'   the new one's sea_* variables (see spawn_sea)
spawn_sea_maybe:    PROCEDURE
    'the chance is only rolled when there's a free slot for it, since a roll with none free does nothing (and RANDOM
    'takes time)
    'tmp1 is the first free school of fish slot, or N_SEA if there's none
    tmp1 = N_SEA
    FOR i = SEA_FIRST_FISH TO (N_SEA-1)
        IF sea_active(i) = 0 THEN
            tmp1 = i
            EXIT FOR
        END IF
    NEXT i
    IF tmp1 < N_SEA THEN
        IF RANDOM(SEA_FISH_SPAWN_CHANCE) = 0 THEN
            i = tmp1
            #sea_anim(i) = SEA_ANIM_ACTIVE + FISH_ANIM_START_FRAC * 256
            GOSUB spawn_sea
        END IF
    END IF

    'likewise for a pirate (tmp1 is the first free pirate slot, or N_SEA)
    tmp1 = N_SEA
    FOR i = 0 TO (SEA_FIRST_FISH-1)
        IF sea_active(i) = 0 THEN
            tmp1 = i
            EXIT FOR
        END IF
    NEXT i
    IF tmp1 < N_SEA THEN
        IF RANDOM(SEA_PIRATE_SPAWN_CHANCE) = 0 THEN
            i = tmp1
            #sea_anim(i) = SEA_ANIM_ACTIVE
            GOSUB spawn_sea
        END IF
    END IF
END

'PROCEDURE sea_tic_slot: once per tic for slot i (see update_sea): if it's active and not sinking, maybe
'   nudges its velocity, moves it (keeping it off the land), and sees what it's touching
'PRECONDITIONS:
'   i is the slot (not changed)
'RETURNS:
'   slot i's sea_* variables; sea_sprites_changed; and whatever its interactions change (see pirate_interactions,
'   fish_interactions)
sea_tic_slot:   PROCEDURE
    IF sea_active(i) = 0 THEN
        RETURN
    END IF
    IF #sea_anim(i) AND SEA_ANIM_SINKING THEN
        RETURN
    END IF

    'maybe nudge velocity by 1 in a random direction (3 = right, 2 = left, 1 = down, 0 = up; same as weather)
    IF sea_nudge_slot = i THEN '(see update_sea)
        tmp1 = RANDOM(4)
        IF tmp1 = 3 THEN
            #sea_vel_x(i) = #sea_vel_x(i) + 1
        ELSEIF tmp1 = 2 THEN
            #sea_vel_x(i) = #sea_vel_x(i) - 1
        ELSEIF tmp1 = 1 THEN
            #sea_vel_y(i) = #sea_vel_y(i) + 1
        ELSE
            #sea_vel_y(i) = #sea_vel_y(i) - 1
        END IF
    END IF

    'IF (DEBUG_SKIP AND DEBUG_SKIP_SEA_MOVE) = 0 THEN
    GOSUB move_sea
    'END IF

    'remove once off screen (going off the left or top wraps around to a large number, like weather)
    IF (#sea_x(i) / 256) >= WEATHER_KILL_X THEN
        #sea_anim(i) = 0
        sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
    ELSEIF (#sea_y(i) / 256) >= WEATHER_KILL_Y THEN
        #sea_anim(i) = 0
        sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
    'ELSEIF DEBUG_SKIP AND DEBUG_SKIP_SEA_INTERACT THEN
    ELSEIF i < SEA_FIRST_FISH THEN
        GOSUB pirate_interactions
    ELSEIF weather_on_title = 0 THEN 'there are no boats on the title screen for fish to fish with
        GOSUB fish_interactions
    END IF
END

'PROCEDURE spawn_sea: puts a new pirate or school of fish near one of the corners (the original's L_526A)
'PRECONDITIONS:
'   i is the slot, and #sea_anim(i) is already set up
'RETURNS:
'   #sea_x, #sea_y, #sea_vel_x, #sea_vel_y for slot i
spawn_sea:  PROCEDURE
    tmp1 = RANDOM(SEA_START_Y_RANGE)
    IF RANDOM(2) THEN
        #sea_y(i) = (SEA_START_Y_TOP + tmp1) * 256
    ELSE
        #sea_y(i) = (SEA_START_Y_BOTTOM + tmp1) * 256
    END IF

    IF RANDOM(2) THEN
        #sea_x(i) = SEA_START_X_RIGHT * 256
        #sea_vel_x(i) = -SEA_START_VEL_X
        #sea_anim(i) = #sea_anim(i) OR SEA_ANIM_MIRROR
    ELSE
        #sea_x(i) = SEA_START_X_LEFT * 256
        #sea_vel_x(i) = SEA_START_VEL_X
    END IF
    #sea_vel_y(i) = 0
    sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
    GOSUB get_sea_map_index
    sea_map_index(i) = map_index
END

'PROCEDURE get_sea_map_index: the square under the middle of slot i's sprite (the original's MOB_TO_CARD, same math
'   as weather_hit_background)
'PRECONDITIONS:
'   i is the slot
'RETURNS:
'   map_index: the square, or BACKTAB_OUT_OF_BOUNDS_INDEX if the middle of the sprite is off the screen
get_sea_map_index:  PROCEDURE
    'tmp1 is its x, then its map tile x; tmp2 is its y, then its map tile y
    map_index = BACKTAB_OUT_OF_BOUNDS_INDEX
    tmp1 = #sea_x(i) / 256
    tmp2 = #sea_y(i) / 256
    IF tmp1 < 4 THEN
        RETURN
    END IF
    IF tmp2 < 4 THEN
        RETURN
    END IF
    tmp1 = (tmp1 - 4) / 8
    tmp2 = (tmp2 - 4) / 8
    IF tmp1 >= MAP_COLS THEN
        RETURN
    END IF
    IF tmp2 >= MAP_ROWS THEN
        RETURN
    END IF
    map_index = (16 * tmp2 + 4 * tmp2) + tmp1
END

'PROCEDURE move_sea: moves slot i by its velocity, sideways and then up or down; a move that would put any part of it
'   on land (or the status bar) is taken back, and it stops that way. this is the same idea as the player's boats (see
'   keep_boat_in_water), rather than the original's look one square ahead, which lets pirates partly overlap the land.
'   also sets which way it faces
'PRECONDITIONS:
'   i is the slot, and it's active and not sinking
'RETURNS:
'   #sea_x, #sea_y, #sea_vel_x, #sea_vel_y, #sea_anim (SEA_ANIM_MIRROR) for slot i
move_sea:   PROCEDURE
    IF #sea_vel_x(i) < 0 THEN
        IF (#sea_anim(i) AND SEA_ANIM_MIRROR) = 0 THEN
            #sea_anim(i) = #sea_anim(i) OR SEA_ANIM_MIRROR
            sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
        END IF
    ELSEIF #sea_vel_x(i) > 0 THEN
        IF #sea_anim(i) AND SEA_ANIM_MIRROR THEN
            #sea_anim(i) = #sea_anim(i) AND (NOT SEA_ANIM_MIRROR)
            sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
        END IF
    END IF

    'sideways. the check is only needed when the move gets to a new pixel, which at these speeds is only every few tics
    '(tmp1 is the pixel it was at)
    IF #sea_vel_x(i) <> 0 THEN
        tmp1 = #sea_x(i) / 256
        #sea_x(i) = #sea_x(i) + #sea_vel_x(i) * WEATHER_VEL_MULT
        IF (#sea_x(i) / 256) <> tmp1 THEN
            sea_sprites_changed = sea_sprites_changed OR bit_mask(i) '(if it's taken back, it's still worth redrawing, rather than keeping track)
            'only the corners on the side it moved toward can be on a new square (see SEA_CORNERS_ALL), and only if a
            'one pixel step just took them across into one; otherwise they're on the squares they were on, which
            'didn't stop it before, so there's nothing to check (sea_overlap_corners 0). tmp2 is the new pixel
            tmp2 = #sea_x(i) / 256
            IF #sea_vel_x(i) > 0 THEN
                sea_overlap_corners = SEA_CORNERS_RIGHT
                IF tmp2 = tmp1 + 1 THEN
                    IF ((tmp2 + 7) AND 7) <> 0 THEN 'the right side (7 pixels over) isn't at the start of a square
                        sea_overlap_corners = 0
                    END IF
                END IF
            ELSE
                sea_overlap_corners = SEA_CORNERS_LEFT
                IF tmp2 + 1 = tmp1 THEN
                    IF (tmp2 AND 7) <> 7 THEN 'the left side isn't at the end of a square (squares start 8 pixels in)
                        sea_overlap_corners = 0
                    END IF
                END IF
            END IF
            result = 0
            IF sea_overlap_corners THEN
                GOSUB sea_overlaps_land
            END IF
            IF result THEN
                #sea_x(i) = #sea_x(i) - #sea_vel_x(i) * WEATHER_VEL_MULT 'take it back
                sea_overlap_corners = SEA_CORNERS_ALL 'all of them, to see whether it was already on land
                GOSUB sea_overlaps_land
                IF result THEN 'it was already on something in its way: map_index is the square (see sea_overlaps_land)
                    'land or a boat (e.g. a PT boat parked under it) isn't a way out: if it were, the pirate could go on
                    'straight through land, since each step would find it on land already
                    IF (#backtab(map_index) AND CARD_BASELINE) THEN
                        result = 0
                    END IF
                END IF
                IF result THEN 'it was already on text (title screen text it started under): let it move, so it can get clear
                    #sea_x(i) = #sea_x(i) + #sea_vel_x(i) * WEATHER_VEL_MULT
                ELSE
                    #sea_vel_x(i) = 0
                END IF
            END IF
        END IF
    END IF

    'up or down (likewise)
    IF #sea_vel_y(i) <> 0 THEN
        tmp1 = #sea_y(i) / 256
        #sea_y(i) = #sea_y(i) + #sea_vel_y(i) * WEATHER_VEL_MULT
        IF (#sea_y(i) / 256) <> tmp1 THEN
            sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
            'likewise (tmp2 is the new pixel; tmp3 is how far down the bottom is from the top)
            tmp2 = #sea_y(i) / 256
            IF i < SEA_FIRST_FISH THEN
                tmp3 = PIRATE_HEIGHT - 1
            ELSE
                tmp3 = FISH_HEIGHT - 1
            END IF
            IF #sea_vel_y(i) > 0 THEN
                sea_overlap_corners = SEA_CORNERS_DOWN
                IF tmp2 = tmp1 + 1 THEN
                    IF ((tmp2 + tmp3) AND 7) <> 0 THEN 'the bottom isn't at the start of a square
                        sea_overlap_corners = 0
                    END IF
                END IF
            ELSE
                sea_overlap_corners = SEA_CORNERS_UP
                IF tmp2 + 1 = tmp1 THEN
                    IF (tmp2 AND 7) <> 7 THEN 'the top isn't at the end of a square
                        sea_overlap_corners = 0
                    END IF
                END IF
            END IF
            result = 0
            IF sea_overlap_corners THEN
                GOSUB sea_overlaps_land
            END IF
            IF result THEN
                #sea_y(i) = #sea_y(i) - #sea_vel_y(i) * WEATHER_VEL_MULT
                sea_overlap_corners = SEA_CORNERS_ALL
                GOSUB sea_overlaps_land
                IF result THEN 'likewise: only text lets it through, not land or a boat
                    IF (#backtab(map_index) AND CARD_BASELINE) THEN
                        result = 0
                    END IF
                END IF
                IF result THEN
                    #sea_y(i) = #sea_y(i) + #sea_vel_y(i) * WEATHER_VEL_MULT
                ELSE
                    #sea_vel_y(i) = 0
                END IF
            END IF
        END IF
    END IF

    'the square under it, if it got to a new pixel (its bit in sea_sprites_changed then says so, as does a new facing,
    'or a new animation frame earlier this pass, which just means working it out once more than needed)
    IF sea_sprites_changed AND bit_mask(i) THEN
        GOSUB get_sea_map_index
        sea_map_index(i) = map_index
    END IF
END

'PROCEDURE sea_overlaps_land: whether any of slot i's corners that sea_overlap_corners asks for is on a square in its
'   way (see sea_square_blocks); corners off the screen don't count
'PRECONDITIONS:
'   i is the slot
'PARAMETERS:
'   sea_overlap_corners: which corners (SEA_CORNERS_ALL, or the side it just moved toward, e.g. SEA_CORNERS_RIGHT)
'RETURNS:
'   result: 1 if it overlaps, 0 if not (the shared result variable; see init.bas)
'MODIFIES:
'   j, map_index
sea_overlaps_land:  PROCEDURE
    FOR j = 0 TO 3 'top left, top right, bottom left, bottom right
        IF sea_overlap_corners AND bit_mask(j) THEN 'one the caller asked for
            'tmp1 is the corner's x, then its map tile x; tmp2 its y, then its map tile y (sprite coordinates are 8 more than the screen's)
            tmp1 = (#sea_x(i) / 256) + (j AND 1) * 7
            tmp2 = #sea_y(i) / 256
            IF j >= 2 THEN
                IF i < SEA_FIRST_FISH THEN
                    tmp2 = tmp2 + (PIRATE_HEIGHT - 1)
                ELSE
                    tmp2 = tmp2 + (FISH_HEIGHT - 1)
                END IF
            END IF
            IF tmp1 >= 8 THEN
                IF tmp2 >= 8 THEN
                    tmp1 = (tmp1 - 8) / 8
                    tmp2 = (tmp2 - 8) / 8
                    IF tmp1 < MAP_COLS THEN
                        IF tmp2 < MAP_ROWS THEN
                            map_index = (16 * tmp2 + 4 * tmp2) + tmp1
                            GOSUB sea_square_blocks
                            IF result THEN
                                RETURN
                            END IF
                        END IF
                    END IF
                END IF
            END IF
        END IF
    NEXT j
    result = 0
END

'PROCEDURE sea_square_blocks: whether a square is in the way of a pirate or school of fish: the sea (GROM card 0) isn't,
'   but other GROM cards are (the status bar). of the GRAM cards, parked fishing boats aren't, and neither are parked PT
'   boats for fish, though they are for pirates; everything else (land, buildings, a sinking boat) is
'PRECONDITIONS:
'   i is the slot
'PARAMETERS:
'   map_index: the square
'RETURNS:
'   result: 1 if it's in the way, 0 if not (the shared result variable; see init.bas)
sea_square_blocks:  PROCEDURE
    tmp1 = cardnum_from_backtab(#backtab(map_index))
    result = 1
    IF (#backtab(map_index) AND CARD_BASELINE) = 0 THEN 'GROM
        IF tmp1 = 0 THEN
            result = 0
        ELSEIF map_index = wompus_index THEN 'the Wompus (see wompus.bas) is on the water, and isn't in the way
            result = 0
        END IF
    ELSEIF tmp1 = CARD_NUM_FISHING_BOAT THEN
        result = 0
    ELSEIF tmp1 = CARD_NUM_PT_BOAT THEN
        IF i >= SEA_FIRST_FISH THEN
            result = 0
        END IF
    END IF
END

'PROCEDURE fish_interactions: a school of fish over a parked fishing boat (the original's PARK_FISH), or touching a
'   player's fishing boat (UNPARK_FISH), counts toward that player's next gold bar
'PRECONDITIONS:
'   i is a fish slot, and it's active
'RETURNS:
'   fish_catch, #money (see add_fish_catch)
fish_interactions:  PROCEDURE
    map_index = sea_map_index(i) '(see get_sea_map_index)
    IF map_index <> BACKTAB_OUT_OF_BOUNDS_INDEX THEN
        IF (#backtab(map_index) AND CARD_BASELINE) THEN 'GRAM
            IF cardnum_from_backtab(#backtab(map_index)) = CARD_NUM_FISHING_BOAT THEN
                'the owner, by the boat's color (all 4 bits; see set_boat)
                IF color_from_backtab(#backtab(map_index)) = player_color(1) THEN
                    p = 1
                ELSE
                    p = 0
                END IF
                GOSUB add_fish_catch
            END IF
        END IF
    END IF

    FOR p = 0 TO (N_PLAYERS-1)
        IF current_form(p) = FORM_FISHING_BOAT THEN
            IF #col(p) AND bit_mask(SEA_SPRITE_FIRST + i) THEN
                GOSUB add_fish_catch
            END IF
        END IF
    NEXT p
END

'PROCEDURE add_fish_catch: counts a tic of fishing for player p; every FISH_CATCH_LIMIT of them earns a gold bar
'PRECONDITIONS:
'   p is set
'RETURNS:
'   fish_catch(p), #money(p), #gold_this_turn(p), fish_caught_this_turn(p)
add_fish_catch: PROCEDURE
    fish_catch(p) = fish_catch(p) + 1
    IF fish_catch(p) = FISH_CATCH_LIMIT THEN
        fish_catch(p) = 0
        #money(p) = #money(p) + 1
        #gold_this_turn(p) = #gold_this_turn(p) + 1 'earned, for the GDP score (see end-turn.bas)
        IF fish_caught_this_turn(p) < 255 THEN 'a fish caught (for FEATURE_FISH_CATCH_FOOD, see end-turn.bas); 8 bits, so it stops at 255
            fish_caught_this_turn(p) = fish_caught_this_turn(p) + 1
        END IF
        GOSUB play_sfx_fish
    END IF
END

'PROCEDURE pirate_interactions: what a pirate does (the original's handlers in its MOB table, and the fishing and PT
'   boats' handlers for pirates):
'   - over a parked fishing boat: after PIRATE_RAID_LIMIT tics, it sinks, unless a fort of the boat's owner is next to
'     the pirate (only one boat sinks at a time, as everywhere else)
'   - touching a player's fishing boat: it sinks right away, unless any fort is next to the boat
'   - touching a player's PT boat: the pirate stops (until it's nudged again)
'   - touching a hurricane: the pirate sinks
'   (on the title screen, just the hurricane)
'PRECONDITIONS:
'   i is a pirate slot, and it's active and not sinking
'RETURNS:
'   pirate_raid, dying_boat_backtab_index, current_form, other_current_form, #sea_vel_x, #sea_vel_y, #sea_anim as above
pirate_interactions:    PROCEDURE
    IF weather_on_title = 0 THEN 'on the title screen there are no boats, just the hurricanes
        'over a parked fishing boat
        map_index = sea_map_index(i) '(see get_sea_map_index)
        IF map_index <> BACKTAB_OUT_OF_BOUNDS_INDEX THEN
            IF dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
                IF (#backtab(map_index) AND CARD_BASELINE) THEN 'GRAM
                    IF cardnum_from_backtab(#backtab(map_index)) = CARD_NUM_FISHING_BOAT THEN
                        GOSUB pirate_raid_parked_boat
                    END IF
                END IF
            END IF
        END IF

        FOR p = 0 TO (N_PLAYERS-1)
            IF #col(p) AND bit_mask(SEA_SPRITE_FIRST + i) THEN
                IF current_form(p) = FORM_FISHING_BOAT THEN
                    GOSUB get_map_index_at_cursor
                    GOSUB get_fort_near_owner
                    IF map_ownership_result = WW THEN 'no fort to protect it
                        current_form(p) = FORM_DYING_FISHING_BOAT
                        other_current_form(p XOR 1) = FORM_DYING_FISHING_BOAT
                        GOSUB play_sfx_sink
                    END IF
                ELSEIF current_form(p) = FORM_PT_BOAT THEN
                    #sea_vel_x(i) = 0
                    #sea_vel_y(i) = 0
                END IF
            END IF
        NEXT p

        IF #feature_flags AND FEATURE_PIRATE_BOUNTY THEN
            GOSUB pirate_bounty_tic
            IF #sea_anim(i) AND SEA_ANIM_SINKING THEN 'it sank
                RETURN
            END IF
        END IF
    END IF

    'a hurricane (COL4 and COL5 are the collision registers of the pirates' sprites, SEA_SPRITE_FIRST and SEA_SPRITE_FIRST + 1)
    IF i = 0 THEN
        tmp3 = COL4 AND (bit_mask(WEATHER_SPRITE_FIRST) OR bit_mask(WEATHER_SPRITE_FIRST + 1))
    ELSE
        tmp3 = COL5 AND (bit_mask(WEATHER_SPRITE_FIRST) OR bit_mask(WEATHER_SPRITE_FIRST + 1))
    END IF
    IF tmp3 AND bit_mask(WEATHER_SPRITE_FIRST) THEN
        IF weather_type(0) = WEATHER_HURRICANE THEN
            GOSUB start_sinking_pirate
            RETURN
        END IF
    END IF
    IF tmp3 AND bit_mask(WEATHER_SPRITE_FIRST + 1) THEN
        IF weather_type(1) = WEATHER_HURRICANE THEN
            GOSUB start_sinking_pirate
        END IF
    END IF
END

'PROCEDURE pirate_bounty_tic: with FEATURE_PIRATE_BOUNTY, on pirate i's tic: a PT boat on top of it (the console's
'   own sprite collision, as for stopping it), or parked under it, heats it up; none cools it down (see
'   PIRATE_HEAT_PER_COLOR). each time it gets hotter by a color, or sinks, the PT boats on it may be damaged, or sunk if
'   they already were (see PT_DAMAGE_OUT_OF). when it's hot enough, it sinks, like when a hurricane hits it, and
'   whoever's on it then gets the bounty, split if both are
'PRECONDITIONS:
'   i is a pirate slot, active and not sinking; #col has been captured
'RETURNS:
'   #sea_anim(i) (its heat, in the high byte); sea_sprites_changed when its color changes; #money and #gold_this_turn
'   for the bounty; pt_damaged, current_form, other_current_form, dying_boat_backtab_index, #backtab for PT boats
'MODIFIES:
'   p, map_index
pirate_bounty_tic:  PROCEDURE
    'tmp1 is who's on it: bit 0 for player 1's PT boat being steered, bit 1 for player 2's; bit 2 for a parked PT boat
    'of player 1's under it, bit 3 for player 2's. map_index is the square under its middle
    tmp1 = 0
    FOR p = 0 TO (N_PLAYERS-1)
        IF current_form(p) = FORM_PT_BOAT THEN
            IF #col(p) AND bit_mask(SEA_SPRITE_FIRST + i) THEN
                tmp1 = tmp1 OR bit_mask(p)
            END IF
        END IF
    NEXT p
    map_index = sea_map_index(i)
    IF map_index <> BACKTAB_OUT_OF_BOUNDS_INDEX THEN
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_PT_BOAT * CARD_MULT) THEN
            'its owner: by its square if it's damaged (it may be flashing its other color), else by its color
            IF pt_damaged(1) = map_index THEN
                tmp1 = tmp1 OR bit_mask(N_PLAYERS + 1)
            ELSEIF pt_damaged(0) = map_index THEN
                tmp1 = tmp1 OR bit_mask(N_PLAYERS)
            ELSEIF color_from_backtab(#backtab(map_index)) = player_color(1) THEN
                tmp1 = tmp1 OR bit_mask(N_PLAYERS + 1)
            ELSE
                tmp1 = tmp1 OR bit_mask(N_PLAYERS)
            END IF
        END IF
    END IF

    'tmp2 is its heat (#sea_anim's high byte; see PIRATE_HEAT_PER_COLOR), then its new heat; tmp3 its color before
    tmp2 = sea_counter(i)
    tmp3 = tmp2 / PIRATE_HEAT_PER_COLOR
    IF tmp1 THEN
        'hotter, every other tic: its tics come every 3 frames, an odd number, so FRAME's low bit alternates from one
        'to the next
        IF (FRAME AND 1) = 0 THEN
            tmp2 = tmp2 + 1
        END IF
    ELSEIF tmp2 > PIRATE_HEAT_COOL THEN
        tmp2 = tmp2 - PIRATE_HEAT_COOL
    ELSE
        tmp2 = 0
    END IF
    #sea_anim(i) = (#sea_anim(i) AND $00FF) OR (tmp2 * 256)

    IF tmp2 / PIRATE_HEAT_PER_COLOR <= tmp3 THEN 'no hotter by a color (and not sunk)
        IF tmp2 / PIRATE_HEAT_PER_COLOR <> tmp3 THEN 'cooler by one
            sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
        END IF
        RETURN
    END IF
    sea_sprites_changed = sea_sprites_changed OR bit_mask(i)

    'hotter by a color, or sunk: each PT boat on it may be damaged, or sunk if it already is. tmp3 is now 1 if one
    'sank, for its sound (played once, below)
    tmp3 = 0
    FOR p = 0 TO (N_PLAYERS-1)
        IF tmp1 AND bit_mask(p) THEN 'steered
            IF pt_damaged(p) = PT_DAMAGED_STEERED THEN 'sunk
                current_form(p) = FORM_DYING_FISHING_BOAT 'PT boats sink like fishing boats (see check_boat_vs_hurricane)
                other_current_form(p XOR 1) = FORM_DYING_FISHING_BOAT
                pt_damaged(p) = PT_DAMAGED_NONE
                tmp1 = tmp1 AND NOT bit_mask(p) 'no bounty for a boat that sank
                tmp3 = 1
            ELSEIF pt_damaged(p) = PT_DAMAGED_NONE THEN 'only one damaged at a time: another has to wait
                IF RANDOM(PT_DAMAGE_OUT_OF) < PT_DAMAGE_IN THEN
                    pt_damaged(p) = PT_DAMAGED_STEERED
                END IF
            END IF
        END IF
        IF tmp1 AND bit_mask(N_PLAYERS + p) THEN 'parked, at map_index
            IF pt_damaged(p) = map_index THEN 'sunk: the same sinking animation as when a pirate raids a fishing boat
                pt_damaged(p) = PT_DAMAGED_NONE
                IF dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
                    dying_boat_backtab_index = map_index
                ELSE 'one's already sinking (only one at a time): it's just gone
                    #backtab(map_index) = #backtab(map_index) AND #COLOR_STACK_BG_SHIFT 'water, keeping the background bit (see set_boat)
                END IF
                tmp1 = tmp1 AND NOT bit_mask(N_PLAYERS + p)
                tmp3 = 1
            ELSEIF pt_damaged(p) = PT_DAMAGED_NONE THEN
                IF RANDOM(PT_DAMAGE_OUT_OF) < PT_DAMAGE_IN THEN
                    pt_damaged(p) = map_index
                END IF
            END IF
        END IF
    NEXT p

    IF tmp2 >= PIRATE_HEAT_SINK THEN
        'sunk: the bounty (tmp2) to whoever's still on it, steered or parked (tmp1 is now which players), split if both
        'are (an absent player in solo play has no PT boat)
        tmp1 = (tmp1 OR (tmp1 / 4)) AND 3
        IF tmp1 = 3 THEN
            tmp2 = PIRATE_BOUNTY / 2
        ELSE
            tmp2 = PIRATE_BOUNTY
        END IF
        FOR p = 0 TO (N_PLAYERS-1)
            IF tmp1 AND bit_mask(p) THEN
                #money(p) = #money(p) + tmp2
                #gold_this_turn(p) = #gold_this_turn(p) + tmp2 'earned, for the GDP score (see end-turn.bas)
            END IF
        NEXT p
        GOSUB start_sinking_pirate 'its sound too (a PT boat sinking with it sounds the same); its counter is the sinking animation's from here on, so it sinks black
        RETURN
    END IF
    IF tmp3 THEN
        GOSUB play_sfx_sink
    END IF
END

'PROCEDURE update_bounty_damage: with FEATURE_PIRATE_BOUNTY, once per frame: a damaged PT boat off every pirate is
'   mended right away (see PT_DAMAGE_OUT_OF); a damaged parked one flashes (a steered one flashes in game_loop); and a
'   white-hot pirate's sprite is redrawn now and then, so it flashes (see show_sea_sprites)
'RETURNS:
'   pt_damaged; #backtab for a parked one's color; sea_sprites_changed
'MODIFIES:
'   p (game_loop sets it again), i, map_index
update_bounty_damage:   PROCEDURE
    FOR p = 0 TO (N_PLAYERS-1)
        IF pt_damaged(p) = PT_DAMAGED_STEERED THEN
            IF current_form(p) <> FORM_PT_BOAT THEN 'sunk some other way
                pt_damaged(p) = PT_DAMAGED_NONE
            ELSEIF (#col(p) AND (bit_mask(SEA_SPRITE_FIRST) OR bit_mask(SEA_SPRITE_FIRST + 1))) = 0 THEN 'off both pirates
                pt_damaged(p) = PT_DAMAGED_NONE
            END IF
        ELSEIF pt_damaged(p) <> PT_DAMAGED_NONE THEN 'parked, at that square
            map_index = pt_damaged(p)
            IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) <> (CARD_BASELINE + CARD_NUM_PT_BOAT * CARD_MULT) THEN 'gone some other way
                pt_damaged(p) = PT_DAMAGED_NONE
            ELSE
                'tmp1 is 1 if a pirate is still over it
                tmp1 = 0
                FOR i = 0 TO (SEA_FIRST_FISH-1)
                    IF sea_active(i) THEN
                    IF (#sea_anim(i) AND SEA_ANIM_SINKING) = 0 THEN
                        IF sea_map_index(i) = map_index THEN
                            tmp1 = 1
                        END IF
                    END IF
                    END IF
                NEXT i
                'its color: the player's, unless it's flashing (see game_loop's sprites for the other color)
                #backtab(map_index) = (#backtab(map_index) AND #NEGATE_COLOR_BITS) OR player_color_low_bits(p) OR (player_color_high_bit(p) * $1000)
                IF tmp1 = 0 THEN 'mended
                    pt_damaged(p) = PT_DAMAGED_NONE
                ELSEIF FRAME AND PT_DAMAGED_FLASH_FRAMES THEN
                    #backtab(map_index) = (#backtab(map_index) AND #NEGATE_COLOR_BITS) OR (WHITE AND (player_color(p) <> WHITE))
                END IF
            END IF
        END IF
    NEXT p
    p = player_turn

    'white-hot pirates: redrawn when their flashing turns on or off
    IF (FRAME AND (PT_DAMAGED_FLASH_FRAMES - 1)) = 0 THEN
        FOR i = 0 TO (SEA_FIRST_FISH-1)
            IF sea_active(i) THEN
            IF (#sea_anim(i) AND SEA_ANIM_SINKING) = 0 THEN
                IF sea_counter(i) >= PIRATE_HEAT_SINK - PIRATE_HEAT_PER_COLOR THEN
                    sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
                END IF
            END IF
            END IF
        NEXT i
    END IF
END

'PROCEDURE pirate_raid_parked_boat: pirate i is over a parked fishing boat: counts toward sinking it, unless a fort of
'   the boat's owner is next to the pirate (the original's L_54F8)
'PRECONDITIONS:
'   map_index is the parked fishing boat's square; no boat is sinking
'RETURNS:
'   pirate_raid, dying_boat_backtab_index
pirate_raid_parked_boat:    PROCEDURE
    GOSUB get_fort_near_owner 'map_ownership_result: the fort's owner, or WW
    'the boat's owner, by its color (all 4 bits; see set_boat)
    IF color_from_backtab(#backtab(map_index)) = player_color(1) THEN
        p = 1
    ELSE
        p = 0
    END IF
    IF map_ownership_result = p THEN 'their fort protects it
        RETURN
    END IF

    pirate_raid(p) = pirate_raid(p) + 1
    IF pirate_raid(p) >= PIRATE_RAID_LIMIT THEN
        pirate_raid(p) = 0
        dying_boat_backtab_index = map_index
        GOSUB play_sfx_sink
    END IF
END

'PROCEDURE get_fort_near_owner: looks for a fort in the 8 squares around a square, in the original's order (east,
'   southwest, south, southeast, then west, northeast, north, northwest), and gets the first one's owner
'   (the original's FORT_NEAR_MOB)
'PARAMETERS:
'   map_index: the square
'RETURNS:
'   map_ownership_result: the owner of the fort found (0 or 1), or WW if there's none
fort_near_offsets:
    DATA 1, 19, 20, 21

get_fort_near_owner:    PROCEDURE
    DIM fort_near_index 'the first fort's square, or BACKTAB_OUT_OF_BOUNDS_INDEX
    fort_near_index = BACKTAB_OUT_OF_BOUNDS_INDEX
    'tmp1 is the square looked at
    FOR j = 0 TO 3 'after the square
        IF map_index + fort_near_offsets(j) < MAP_N_CARDS THEN
            tmp1 = map_index + fort_near_offsets(j)
            IF backtab_item_not_fort(#backtab(tmp1)) = 0 THEN
                IF fort_near_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
                    fort_near_index = tmp1
                END IF
            END IF
        END IF
    NEXT j
    FOR j = 0 TO 3 'before the square
        IF map_index >= fort_near_offsets(j) THEN
            tmp1 = map_index - fort_near_offsets(j)
            IF backtab_item_not_fort(#backtab(tmp1)) = 0 THEN
                IF fort_near_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
                    fort_near_index = tmp1
                END IF
            END IF
        END IF
    NEXT j

    IF fort_near_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN
        map_ownership_result = WW
        RETURN
    END IF

    'get_map_ownership reads map_index, so swap the fort's square in, then back
    tmp1 = map_index
    map_index = fort_near_index
    fort_near_index = tmp1
    GOSUB get_map_ownership
    map_index = fort_near_index
END

'PROCEDURE start_sinking_pirate: pirate i sinks, with the same animation as a boat (see sink_pirate_step); it stops,
'   and is removed when it's done
start_sinking_pirate:   PROCEDURE
    #sea_anim(i) = (#sea_anim(i) AND SEA_ANIM_MIRROR) OR SEA_ANIM_ACTIVE OR SEA_ANIM_SINKING 'frame 0, counter 0
    sea_n_sinking = sea_n_sinking + 1
    #sea_vel_x(i) = 0
    #sea_vel_y(i) = 0
    sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
    IF weather_on_title = 0 THEN 'no sound on the title screen, since the music uses the sound channels (like the letters; see title_weather_hit_letter)
        GOSUB play_sfx_sink
    END IF
END

'PROCEDURE sink_pirate_step: once per frame for a sinking pirate: the next frame of the sinking animation every
'   DESTROY_FISHING_BOAT_ANIM_FRAMES_PER_STEP frames, the same timing as a sinking boat (see update_anim_player)
'PRECONDITIONS:
'   i is a sinking pirate's slot
sink_pirate_step:   PROCEDURE
    'tmp1 is the frame counter; tmp2 the low byte (the frame and flags)
    tmp1 = sea_counter(i) + 1
    tmp2 = #sea_anim(i) AND $00FF
    IF tmp1 = DESTROY_FISHING_BOAT_ANIM_FRAMES_PER_STEP THEN
        tmp1 = 0
        sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
        IF (tmp2 AND SEA_ANIM_FRAME) = DESTROY_FISHING_BOAT_ANIM_FINAL_INDEX THEN 'done
            #sea_anim(i) = 0
            sea_n_sinking = sea_n_sinking - 1
            RETURN
        END IF
        tmp2 = tmp2 + 1 'the next frame (the frame is the low bits)
    END IF
    #sea_anim(i) = tmp1 * 256 + tmp2
END

'PROCEDURE fish_anim: once per animation step, advances each school of fish's animation the way the EXEC does (see weather_anim)
fish_anim:  PROCEDURE
    FOR i = SEA_FIRST_FISH TO (N_SEA-1)
        IF sea_active(i) THEN
            'tmp1 is the fraction; tmp2 the low byte (the frame and flags)
            tmp1 = sea_counter(i)
            tmp2 = #sea_anim(i) AND $00FF
            IF tmp1 >= (256 - FISH_ANIM_STEP) THEN 'the fraction is about to carry, so the next frame
                tmp2 = (tmp2 AND (NOT SEA_ANIM_FRAME)) OR (((tmp2 AND SEA_ANIM_FRAME) + 1) AND (FISH_ANIM_N_FRAMES - 1))
                sea_sprites_changed = sea_sprites_changed OR bit_mask(i)
            END IF
            tmp1 = tmp1 + FISH_ANIM_STEP 'wraps past 255, keeping the remainder like the EXEC (tmp1 is 8 bits)
            #sea_anim(i) = tmp1 * 256 + tmp2
        END IF
    NEXT i
END

'PROCEDURE show_sea_sprites: puts the pirates and schools of fish on screen (called by update_sea when they change;
'   only the slots whose bit is set in sea_sprites_changed),
'   sized like the original's MOBs: pirates in black at half height (the original's pirate MOB doesn't have the
'   full-height flag that the fish have), sinking with the sinking boat frames; fish in dark green at full height,
'   behind the background
show_sea_sprites:   PROCEDURE
    FOR i = 0 TO (N_SEA-1)
        IF (sea_sprites_changed AND bit_mask(i)) = 0 THEN 'unchanged: SPRITE's values stay put
        ELSEIF sea_active(i) = 0 THEN
            SPRITE SEA_SPRITE_FIRST + i, 0, 0, 0
        ELSE
            'tmp1 is the card number
            IF i >= SEA_FIRST_FISH THEN
                tmp1 = CARD_NUM_FISH + (#sea_anim(i) AND SEA_ANIM_FRAME)
            ELSEIF #sea_anim(i) AND SEA_ANIM_SINKING THEN
                tmp1 = CARD_NUM_DESTROY_FISHING_BOAT_ANIM + (#sea_anim(i) AND SEA_ANIM_FRAME)
            ELSE
                tmp1 = CARD_NUM_PIRATE
            END IF

            'SEA_ANIM_MIRROR times $80 is Y_MIRROR_X
            IF i >= SEA_FIRST_FISH THEN
                SPRITE SEA_SPRITE_FIRST + i, (#sea_x(i) / 256) + X_VISIBLE + X_NORMAL_SIZE + X_INTERACT, (#sea_y(i) / 256) + Y_NORMAL_SCALE + (#sea_anim(i) AND SEA_ANIM_MIRROR) * $80, CARD_BASELINE + DARK_GREEN + A_BEHIND_BACKGROUND + tmp1 * CARD_MULT
            ELSE
                'its color, tmp2: by how hot it is (see PIRATE_HEAT_PER_COLOR), black unless FEATURE_PIRATE_BOUNTY heats it
                'up; sinking, black again, however it sank (its counter is the sinking animation's by then)
                IF #sea_anim(i) AND SEA_ANIM_SINKING THEN
                    tmp2 = BLACK
                ELSE
                    tmp2 = pirate_heat_colors(sea_counter(i) / PIRATE_HEAT_PER_COLOR)
                    IF sea_counter(i) >= PIRATE_HEAT_SINK - PIRATE_HEAT_PER_COLOR THEN 'white-hot: it flashes (see update_bounty_damage)
                        IF FRAME AND PT_DAMAGED_FLASH_FRAMES THEN
                            tmp2 = BLACK
                        END IF
                    END IF
                END IF
                SPRITE SEA_SPRITE_FIRST + i, (#sea_x(i) / 256) + X_VISIBLE + X_NORMAL_SIZE + X_INTERACT, (#sea_y(i) / 256) + Y_HALF_SCALE + (#sea_anim(i) AND SEA_ANIM_MIRROR) * $80, CARD_BASELINE + tmp2 + tmp1 * CARD_MULT
            END IF
        END IF
    NEXT i
END
