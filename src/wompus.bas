'********************************************
'*                wompus.bas                *
'********************************************
'*                                          *
'*  the Wompus (FEATURE_WOMPUS; not in the  *
'*  original): an elusive sea creature, a   *
'*  black dot on the water. now and then    *
'*  one comes, and pops up here and there   *
'*  a second or so at a time, beeping    *
'*  each time (higher up, higher pitch),    *
'*  until it leaves or a fishing boat       *
'*  catches it, for gold                    *
'*                                          *
'********************************************

'how often one comes: each second with none out, a 1 in this many chance, so about every 3 minutes on average, though
'often sooner or later (a minute or less about a quarter of the time, 5 minutes or more about a fifth)
CONST WOMPUS_CHANCE = 180
'how long it stays in a spot: 1 to 3 seconds; then it's out of sight for 4 to 10 seconds before it pops up again.
'wompus_timer counts these in 7 bits, and its top bit says which: in a spot, in units of 4 frames; out of sight, in
'units of 8 frames (10 seconds in 4s wouldn't fit)
CONST WOMPUS_NTSC_MIN_TIME = 15
CONST WOMPUS_NTSC_TIME_RANGE = 31
CONST WOMPUS_PAL_MIN_TIME = 12
CONST WOMPUS_PAL_TIME_RANGE = 26
CONST WOMPUS_NTSC_MIN_GAP = 30 'in units of 8 frames
CONST WOMPUS_NTSC_GAP_RANGE = 46
CONST WOMPUS_PAL_MIN_GAP = 25
CONST WOMPUS_PAL_GAP_RANGE = 38
'if a moving fishing boat (one being steered, with the disc held) is within WOMPUS_SHY_DISTANCE squares while it's in a
'spot (when it pops up, or any time after), it's spooked: the time it had left there is cut in half, and next time it
'pops up, it's somewhere else 4 times out of 5 (WOMPUS_SPOOKED_MOVE_*); not spooked, it's in the same spot 3 times out of 4
'(WOMPUS_STAY_*). while it's in a spot, wompus_timer's time is under 64 (3 seconds is 45), so bit 6 marks that
CONST WOMPUS_SPOOKED_MOVE_OUT_OF = 5
CONST WOMPUS_SPOOKED_MOVE_IN = 4
CONST WOMPUS_SPOOKED = $40
CONST WOMPUS_SHY_CHECK_FRAMES = 3 'how often it looks for a moving boat near while in a spot: when FRAME AND this is 0, every 4 frames
CONST WOMPUS_TIME_BITS = $3F 'wompus_timer's time, while it's in a spot
CONST WOMPUS_HIDDEN = $80 'wompus_timer's top bit: out of sight, waiting to pop up again (at wompus_index)
'then: a 1 in this many chance it leaves for good; otherwise it pops up again: in the same spot 3 times out of 4, or, if
'a moving fishing boat came within WOMPUS_SHY_DISTANCE squares (diagonals count as 1) while it was there, somewhere
'else 4 times out of 5 (see WOMPUS_SPOOKED)
CONST WOMPUS_LEAVE_CHANCE = 6
CONST WOMPUS_STAY_OUT_OF = 4
CONST WOMPUS_STAY_IN = 3
CONST WOMPUS_SHY_DISTANCE = 2
'where it pops up: a random square of open water (not a dock), trying up to this many; it would rather not be under a
'school of fish, a pirate or a player's cursor or boat, but takes such a square if that's all it finds
CONST WOMPUS_TRIES = 20
CONST WOMPUS_MAP_SQUARES = 220 'rows 0-10: not the status bar
'what it looks like: GROM card 14 (the period: a 2x2 dot), in black. GRAM is full, and a GROM card costs none
CONST WOMPUS_CARD = 14 * CARD_MULT + BLACK
'where the dot is in its square: columns 3-4, rows 5-6 (from GROM's picture of the period); a fishing boat catches it
'only by touching one of those 4 pixels with one of its own (see wompus_touches_boat)
CONST WOMPUS_DOT_X = 3
CONST WOMPUS_DOT_Y = 5
'the fishing boat's picture, in build_bitmaps: 4 words a card, each 2 rows (the first in the low byte), and in each
'row byte the leftmost pixel is the top bit
CONST WOMPUS_FISHING_BOAT_BITMAP = (CARD_NUM_FISHING_BOAT - CARD_NUM_BUILD) * 4
'its song's pitch: the base tone period is this, plus this much for each row down (so higher up is higher pitched):
'about 1.9 kHz at the top to about 800 Hz at the bottom (NTSC), for its first note (see play_sfx_wompus_click)
CONST WOMPUS_CLICK_TONE_TOP = 60
CONST WOMPUS_CLICK_TONE_PER_ROW = 8
'catching it: 20 gold in the first quarter of the game, 40 in the second, 60 in the third, 80 in the fourth (see wompus_caught)
CONST WOMPUS_GOLD = 20
CONST WOMPUS_NONE = 255 'wompus_index when there's none out

'PROCEDURE init_wompus: none out at the start of the game
'PRECONDITIONS:
'   wompus_index has been DIM'd (see init_game_stats)
init_wompus:    PROCEDURE
    wompus_index = WOMPUS_NONE
END

'PROCEDURE wompus_second: called each second of the game (see if_second_passed_dec_timer): maybe a Wompus comes
'PRECONDITIONS:
'   FEATURE_WOMPUS is on
wompus_second:  PROCEDURE
    IF wompus_index <> WOMPUS_NONE THEN
        RETURN
    END IF
    IF RANDOM(WOMPUS_CHANCE) = 0 THEN
        GOSUB wompus_pick_spot
        IF map_index <> WOMPUS_NONE THEN
            wompus_index = map_index
            GOSUB wompus_show
        END IF
    END IF
END

'PROCEDURE update_wompus: called once per frame in the game: a fishing boat may catch it, and when its time in a spot
'   is up, it leaves for good, or pops up again
'PRECONDITIONS:
'   FEATURE_WOMPUS is on
'RETURNS:
'   wompus_index, wompus_timer; #backtab
update_wompus:  PROCEDURE
    IF wompus_index = WOMPUS_NONE THEN
        RETURN
    END IF

    'its time: out of sight between spots, counted every 8 frames; or in a spot, every 4
    IF wompus_timer AND WOMPUS_HIDDEN THEN
        IF FRAME AND 7 THEN
            RETURN
        END IF
        wompus_timer = wompus_timer - 1
        IF (wompus_timer AND NOT WOMPUS_HIDDEN) = 0 THEN 'it pops up again
            GOSUB wompus_show
        END IF
        RETURN
    END IF

    'caught? a player steering a fishing boat, one of whose pixels touches one of the dot's (see wompus_touches_boat)
    FOR p = 0 TO (N_PLAYERS-1)
        IF current_form(p) = FORM_FISHING_BOAT THEN 'an absent player (solo play) is always the cursor
            GOSUB wompus_touches_boat
            IF result THEN
                GOSUB wompus_caught
                p = player_turn 'game_loop set it to this, and its callers after this expect it
                RETURN
            END IF
        END IF
    NEXT p
    p = player_turn

    IF FRAME AND 3 THEN
        RETURN
    END IF
    'a moving fishing boat near, any time while it's in a spot: it's spooked (see wompus_spook).
    'wompus_boat_near is cheap (just the 2 players' boats), so it's looked at every WOMPUS_SHY_CHECK_FRAMES + 1 frames
    IF (FRAME AND WOMPUS_SHY_CHECK_FRAMES) = 0 THEN
    IF (wompus_timer AND WOMPUS_SPOOKED) = 0 THEN
        GOSUB wompus_boat_near
        IF result THEN
            GOSUB wompus_spook
        END IF
    END IF
    END IF
    wompus_timer = wompus_timer - 1
    IF wompus_timer AND WOMPUS_TIME_BITS THEN
        RETURN
    END IF

    'its time in this spot is up: out of sight, and either gone for good, or where it pops up next is decided now: if a
    'boat came near while it was here (WOMPUS_SPOOKED), somewhere else 4 times out of 5; if not, the same spot 3 times
    'out of 4
    GOSUB wompus_hide
    IF RANDOM(WOMPUS_LEAVE_CHANCE) = 0 THEN
        wompus_index = WOMPUS_NONE
        RETURN
    END IF
    IF wompus_timer AND WOMPUS_SPOOKED THEN
        IF RANDOM(WOMPUS_SPOOKED_MOVE_OUT_OF) < WOMPUS_SPOOKED_MOVE_IN THEN
            GOSUB wompus_pick_spot
        ELSE
            map_index = wompus_index
        END IF
    ELSEIF RANDOM(WOMPUS_STAY_OUT_OF) < WOMPUS_STAY_IN THEN
        map_index = wompus_index
    ELSE
        GOSUB wompus_pick_spot
    END IF
    IF map_index = WOMPUS_NONE THEN 'nowhere to go: gone
        wompus_index = WOMPUS_NONE
        RETURN
    END IF
    wompus_index = map_index
    IF NTSC THEN
        wompus_timer = WOMPUS_HIDDEN + WOMPUS_NTSC_MIN_GAP + RANDOM(WOMPUS_NTSC_GAP_RANGE)
    ELSE
        wompus_timer = WOMPUS_HIDDEN + WOMPUS_PAL_MIN_GAP + RANDOM(WOMPUS_PAL_GAP_RANGE)
    END IF
END

'PROCEDURE wompus_touches_boat: whether player p's fishing boat touches the Wompus, pixel for pixel: one of the dot's
'   4 pixels is one of the boat's, from its picture (mirrored when it faces left). this is what the console's own
'   collision detection would say, but right away, and it can't be mistaken for touching land
'PRECONDITIONS:
'   p is set, and steering a fishing boat; the Wompus can be seen, at wompus_index
'RETURNS:
'   result: 1 if it touches, 0 if not (the shared result variable; see init.bas)
'MODIFIES:
'   i, j
wompus_touches_boat:    PROCEDURE
    result = 0
    'tmp1 and tmp2: the Wompus's square's top-left pixel, in the boat's coordinates (cur_x and cur_y are its sprite's
    'top-left pixel, plus 8). then a pixel of the dot is in the boat's picture at column tmp1 + WOMPUS_DOT_X + j - cur_x
    'and row tmp2 + WOMPUS_DOT_Y + i - cur_y, if those are 0-7 (8 bits: one that would be below 0 is 248 or more)
    tmp1 = (wompus_index % MAP_COLS) * 8 + 8
    tmp2 = (wompus_index / MAP_COLS) * 8 + 8
    FOR i = 0 TO 1 'the dot's 2 rows
        tmp3 = tmp2 + WOMPUS_DOT_Y + i - cur_y(p) 'the boat's row there
        IF tmp3 < 8 THEN
            'tmp3 is now that row of the boat's picture: the low byte of its word for an even row, the high for an odd
            IF tmp3 AND 1 THEN
                tmp3 = build_bitmaps(WOMPUS_FISHING_BOAT_BITMAP + tmp3 / 2) / 256
            ELSE
                tmp3 = build_bitmaps(WOMPUS_FISHING_BOAT_BITMAP + tmp3 / 2) AND $FF
            END IF
            FOR j = 0 TO 1 'the dot's 2 columns
                IF ((tmp1 + WOMPUS_DOT_X + j - cur_x(p)) AND $FF) < 8 THEN 'the boat's column there is in its picture
                    IF mirror_x(p) THEN 'mirrored: the picture's column 7 - that one, so its bit is that column's
                        IF tmp3 AND bit_mask((tmp1 + WOMPUS_DOT_X + j - cur_x(p)) AND $FF) THEN
                            result = 1
                            RETURN
                        END IF
                    ELSEIF tmp3 AND bit_mask(7 - ((tmp1 + WOMPUS_DOT_X + j - cur_x(p)) AND $FF)) THEN 'the leftmost pixel is the top bit
                        result = 1
                        RETURN
                    END IF
                END IF
            NEXT j
        END IF
    NEXT i
END

'PROCEDURE wompus_show: puts it on its square, for a new spell of 1 to 3 seconds, with its song (spooked right away if a
'   moving fishing boat is near already; see wompus_spook)
'PRECONDITIONS:
'   wompus_index is the square: open water (if it was out of sight, something may have gone there since: then it picks
'   another square, or it's gone if there's none)
wompus_show:    PROCEDURE
    IF (#backtab(wompus_index) AND #NEGATE_COLOR_STACK_BG_SHIFT) <> 0 THEN 'not the plain sea anymore (a parked boat)
        GOSUB wompus_pick_spot
        wompus_index = map_index
        IF map_index = WOMPUS_NONE THEN
            RETURN
        END IF
    END IF
    #backtab(wompus_index) = (#backtab(wompus_index) AND #COLOR_STACK_BG_SHIFT) OR WOMPUS_CARD 'water's background bit kept (see set_boat)
    IF NTSC THEN
        wompus_timer = WOMPUS_NTSC_MIN_TIME + RANDOM(WOMPUS_NTSC_TIME_RANGE)
    ELSE
        wompus_timer = WOMPUS_PAL_MIN_TIME + RANDOM(WOMPUS_PAL_TIME_RANGE)
    END IF
    GOSUB wompus_boat_near 'a moving fishing boat near already: it's spooked
    IF result THEN
        GOSUB wompus_spook
    END IF
    sfx_tone_a = WOMPUS_CLICK_TONE_TOP + (wompus_index / 20) * WOMPUS_CLICK_TONE_PER_ROW
    GOSUB play_sfx_wompus_click
END

'PROCEDURE wompus_spook: a moving fishing boat is near: the time it had left in this spot is cut in half (at least one
'   step of 4 frames), and it's marked WOMPUS_SPOOKED, so next time it pops up it's likely to be somewhere else (see
'   update_wompus). only once per spot: once spooked, it isn't looked at again until it pops up again
'PRECONDITIONS:
'   it's in a spot (wompus_timer's time, not WOMPUS_HIDDEN), not spooked yet
wompus_spook:   PROCEDURE
    wompus_timer = wompus_timer / 2 'its time; WOMPUS_SPOOKED isn't set yet, so it's just the time
    IF wompus_timer = 0 THEN
        wompus_timer = 1
    END IF
    wompus_timer = wompus_timer OR WOMPUS_SPOOKED
END

'PROCEDURE wompus_hide: takes it off its square (the water again, with its background bit), if it's still there: a
'   parked PT boat may have gone on top of it
wompus_hide:    PROCEDURE
    IF (#backtab(wompus_index) AND #NEGATE_COLOR_STACK_BG_SHIFT) = WOMPUS_CARD THEN
        #backtab(wompus_index) = #backtab(wompus_index) AND #COLOR_STACK_BG_SHIFT
    END IF
END

'PROCEDURE wompus_caught: player p's fishing boat caught it: it's gone, and they earn gold by how far into the game it
'   is: 20 in the first quarter, 40 in the second, 60 in the third, 80 in the fourth. by the term of office (how many of
'   its turns are gone), or by SCORE TO WIN (the higher total, against the target), whichever is further along; in a
'   game with neither, a quarter at random
'PRECONDITIONS:
'   p is set
'RETURNS:
'   #money(p), #gold_this_turn(p) (earned, for the GDP score); wompus_index
wompus_caught:  PROCEDURE
    GOSUB wompus_hide
    wompus_index = WOMPUS_NONE

    'tmp1 is the quarter (0-3); tmp2 is 1 once something says which it is
    tmp1 = 0
    tmp2 = 0
    IF #feature_flags AND FEATURE_PLAY_N_TURNS THEN
        tmp2 = 1
        tmp1 = ((turns_in_term - turns_left) * 4) / turns_in_term 'quarters of the term gone
    END IF
    IF score_to_win THEN
        tmp2 = 1
        'tmp3 is the quarter by the higher total (an absent player's doesn't count)
        IF absent_player = 0 THEN
            tmp3 = (#score(1) * 4) / (score_to_win * SCORE_TO_WIN_UNIT)
        ELSEIF absent_player = 1 THEN
            tmp3 = (#score(0) * 4) / (score_to_win * SCORE_TO_WIN_UNIT)
        ELSEIF #score(0) > #score(1) THEN
            tmp3 = (#score(0) * 4) / (score_to_win * SCORE_TO_WIN_UNIT)
        ELSE
            tmp3 = (#score(1) * 4) / (score_to_win * SCORE_TO_WIN_UNIT)
        END IF
        IF tmp3 > tmp1 THEN 'whichever is further along
            tmp1 = tmp3
        END IF
    END IF
    IF tmp2 = 0 THEN
        tmp1 = RANDOM(4)
    END IF
    IF tmp1 > 3 THEN 'past the end (a total over the target, before the game ends)
        tmp1 = 3
    END IF

    tmp2 = WOMPUS_GOLD + tmp1 * WOMPUS_GOLD 'the gold: 20, 40, 60 or 80
    #money(p) = #money(p) + tmp2
    #gold_this_turn(p) = #gold_this_turn(p) + tmp2
    GOSUB play_sfx_wompus_caught
END

'PROCEDURE wompus_boat_near: whether a fishing boat that's moving is within WOMPUS_SHY_DISTANCE squares of the
'   Wompus's square (diagonals count as 1). only one being steered, with the disc held, counts: a boat sitting still,
'   or parked, doesn't scare it
'PRECONDITIONS:
'   wompus_index is its square
'RETURNS:
'   result: 1 if one is, 0 if not (the shared result variable; see init.bas)
'MODIFIES:
'   i
wompus_boat_near:   PROCEDURE
    result = 1
    'its square (see get_map_index_at_cursor), against the Wompus's row (tmp1) and column (tmp2)
    tmp1 = wompus_index / MAP_COLS
    tmp2 = wompus_index % MAP_COLS
    FOR i = 0 TO (N_PLAYERS-1)
        IF current_form(i) = FORM_FISHING_BOAT THEN
        IF cont_input(i) AND $1F THEN 'the disc is held: it's moving (or trying to)
            tmp3 = (cur_y(i) - 4) / 8 'its row
            IF tmp3 + WOMPUS_SHY_DISTANCE >= tmp1 THEN
            IF tmp3 <= tmp1 + WOMPUS_SHY_DISTANCE THEN
                tmp3 = (cur_x(i) - 4) / 8 'its column
                IF tmp3 + WOMPUS_SHY_DISTANCE >= tmp2 THEN
                IF tmp3 <= tmp2 + WOMPUS_SHY_DISTANCE THEN
                    RETURN
                END IF
                END IF
            END IF
            END IF
        END IF
        END IF
    NEXT i
    result = 0
END

'PROCEDURE wompus_pick_spot: a random square for it to pop up on: open water (the plain sea card, so not land, a boat,
'   or where it already is), not a dock; and if it can, not under a school of fish, a pirate, or a player's cursor or
'   boat. up to WOMPUS_TRIES tries; the first open water square found is kept in case nothing better turns up
'RETURNS:
'   map_index: the square, or WOMPUS_NONE if no open water was found at all
'MODIFIES:
'   i, tmp3 (the first open water found, or WOMPUS_NONE)
wompus_pick_spot:   PROCEDURE
    tmp3 = WOMPUS_NONE
    FOR j = 1 TO WOMPUS_TRIES
        map_index = RANDOM(WOMPUS_MAP_SQUARES)
        IF (#backtab(map_index) AND #NEGATE_COLOR_STACK_BG_SHIFT) = 0 THEN 'the plain sea
        IF map_index <> dock_map_index(0) THEN
        IF map_index <> dock_map_index(1) THEN
            IF tmp3 = WOMPUS_NONE THEN
                tmp3 = map_index
            END IF
            'nothing over it? result is 1 if something is
            result = 0
            FOR i = 0 TO (N_SEA-1)
                IF sea_active(i) THEN
                    IF sea_map_index(i) = map_index THEN
                        result = 1
                    END IF
                END IF
            NEXT i
            FOR i = 0 TO (N_PLAYERS-1)
                IF absent_player <> i THEN
                    IF ((cur_y(i) - 4) / 8) * MAP_COLS + (cur_x(i) - 4) / 8 = map_index THEN 'its square (see get_map_index_at_cursor)
                        result = 1
                    END IF
                END IF
            NEXT i
            IF result = 0 THEN
                RETURN
            END IF
        END IF
        END IF
        END IF
    NEXT j
    map_index = tmp3
END
