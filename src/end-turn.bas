'********************************************
'*               end-turn.bas               *
'********************************************
'*                                          *
'*  the end of a turn, as in the original   *
'*  game's end of round (STAT_TIC at $53DD  *
'*  and L_59CD): gold, population and       *
'*  score are worked out, some crops are    *
'*  lost, rebels come or go by how the      *
'*  score did, the scores and totals are    *
'*  shown, and the game ends after the      *
'*  last turn of the term of office         *
'*                                          *
'********************************************

'the math is the original's, step by step, with its rounding (see divide_rounded) and its 16-bit products: like the
'original, (population / 10) * fertility can go past 32767 once there are more than about 5000 people, and then it
'comes out as fewer births, not more (deaths the same, with more people and factories still)

'gold (the original's AWARD_GOLD): it all counts as earned this turn (#gold_this_turn, for the GDP score), except the base
CONST END_TURN_GOLD_PER_FACTORY = 4
CONST END_TURN_GOLD_PER_FISHING_BOAT = 1
CONST END_TURN_MAX_BONUS_GOLD = 30 'the productivity bonus: factories * (schools + hospitals) + hospitals, up to this
CONST END_TURN_BASE_GOLD = 10 'every turn, not counted as earned

'population, in tenths of a percent of it per turn
CONST END_TURN_FERTILITY = 40 'to start with (the original's comment says 50, but its code has 40)
CONST END_TURN_FERTILITY_PER_CROP = 3 'and per hospital
CONST END_TURN_FERTILITY_PER_HOUSE = 1
CONST END_TURN_FERTILITY_PER_SCHOOL = 3 'less for each school
CONST END_TURN_MAX_FERTILITY = 64 'there's no minimum: it can go below 0, as in the original
CONST END_TURN_MORTALITY = 11 'to start with
CONST END_TURN_MORTALITY_PER_HOSPITAL = 3 'less for each hospital...
CONST END_TURN_MIN_MORTALITY = 2 '...but at least this, before the factories are added
CONST END_TURN_MORTALITY_PER_FACTORY = 1
'with FEATURE_POLLUTION (alternate scoring), a factory's mortality is by how close it is to the nearest crop, house or
'school, anyone's (diagonals count as 1 square away): see add_factory_pollution
CONST END_TURN_POLLUTION_NEXT_TO = 2 'one is in the 8 squares around it
CONST END_TURN_POLLUTION_2_AWAY = 1 'none of those, but one is in the ring of 16 squares around them
'(farther than that: 0)
CONST END_TURN_MAX_POPULATION = 9999

'score: housing, GDP and food are each up to 30; then 1 for each school and hospital; up to 100 a turn
CONST END_TURN_HOUSING_PER_HOUSE = 500 'housing: houses * 500 / (population / 100) / 3
CONST END_TURN_HOUSING_DIVISOR = 3
CONST END_TURN_GDP_PER_GOLD = 100 'GDP: gold earned * 100 / (population / 100) / 12
CONST END_TURN_GDP_DIVISOR = 12
CONST END_TURN_GDP_MAX_GOLD = 327 'the most gold earned that fits in a 16-bit signed number once multiplied by END_TURN_GDP_PER_GOLD
CONST END_TURN_FOOD_PER_FOOD = 500 'food: (fishing boats + crops) * 500 / (population / 100) / 3
CONST END_TURN_FOOD_DIVISOR = 3
'with FEATURE_FISH_CATCH_FOOD (alternate scoring), fishing boats don't count as food themselves: every 5 fish caught in
'the turn (each one is a gold bar, see add_fish_catch) count as one, like a crop
CONST END_TURN_FISH_PER_FOOD = 5
CONST END_TURN_MAX_FOOD = 65 'with it, food is counted up to this, so * 500 stays under 32768 (any more would be 30 anyway)
CONST END_TURN_MAX_SCORE_PART = 30
CONST END_TURN_MAX_SCORE = 100

'crops: each one, on either island, has a 1 in 3 chance of being lost
CONST END_TURN_CROP_LOSS_CHANCE = 3
'with FEATURE_BUILDING_ANIMS, lost crops crumble, in the destruction animation's slots: as many at once as there are free
'slots (N_DESTROY_BUILDING_ANIMS), so in batches, only during the chime (the count of the ones waiting is borrowed from
'move_cursor, see the top of this file). at most this many crumble (3 batches of 4: the chime is about 300 frames, and a
'batch takes 72); any more are just gone, as without the animations, and so are any still waiting when the chime ends
CONST END_TURN_MAX_LOST_CROP_ANIMS = 12
'a lost crop waiting for its turn to crumble is marked with bit 14 of its #backtab word, which the STIC doesn't use
'(it only looks at bits 0-13), so it still looks like a crop until then
CONST #LOST_CROP_PENDING = $4000
CONST #NEGATE_LOST_CROP_PENDING = $BFFF

'rebels (one at most, for each player, each turn): one comes if the score fell by 10 or more since the turn before, or
'else if it's under 30; one goes (the first one on the island, from the top left) if the score rose by 10 or more, or
'else if it's 70 or more
CONST END_TURN_REBEL_SCORE_CHANGE = 10
CONST END_TURN_REBEL_LOW_SCORE = 30
CONST END_TURN_REBEL_HIGH_SCORE = 70

'the working variables are move_cursor's (see move-cursor.bas), borrowed: it sets each of them before it reads it, every
'time it runs, so they're free while nothing moves, as during the end of a turn. what each one is here:
'   #cursor_dx: how many factories player p has (see count_buildings); with FEATURE_POLLUTION, once the gold is worked
'       out, each factory's mortality in turn (see add_factory_pollution)
'   #cursor_dy: crops
'   #cursor_x_steps: schools
'   #cursor_y_steps: hospitals
'   #cursor_x_points: houses
'   cursor_threshold: fishing boats (8-bit, so up to 255); then, after
'       the scores are worked out, how many lost crops are still waiting to crumble (see lose_crops)
'   #cursor_y_points: population / 100, while the score is worked out (see score_turn); before that, with
'       FEATURE_POLLUTION, a factory's row (see add_factory_pollution)
'   #cursor_moved: the divisor for divide_rounded; with FEATURE_POLLUTION, also a factory's column for a while

'PROCEDURE end_turn: called from game_loop when the turn's time is up; scores the turn, shows the scores and totals
'   with the chime, and starts the next turn, or ends the game after the last one (if FEATURE_PLAY_N_TURNS is on)
'PRECONDITIONS:
'   seconds_left is 0
'RETURNS:
'   seconds_left, turns_left; the status bar redrawn by update_status_bar from the next pass on
'MODIFIES:
'   the players' stats, #backtab (crops lost, rebels), #status_number, #tmp_frame, the borrowed variables (see the top of
'   this file)
end_turn:   PROCEDURE
    'the original scores the round first, then shows it (its chime starts just before, and plays on while it scores)
    'an absent player (solo play; see absent_player) isn't scored, gets no rebels, and has no numbers shown
    FOR p = 0 TO (N_PLAYERS-1)
        IF absent_player <> p THEN
            GOSUB score_turn
        END IF
    NEXT p
    GOSUB lose_crops
    FOR p = 0 TO (N_PLAYERS-1)
        IF absent_player <> p THEN
            GOSUB rebels_after_turn
        END IF
    NEXT p

    'do end of turn displays + sounds (bing bong bung)
    'bing: scores for this turn that is ending; says SCORES (one char to the left of right most turn number) in white
    PRINT AT SCREEN_STATUS_POS_END_TURN_LABEL COLOR WHITE,"SCORES"
    FOR p = 0 TO (N_PLAYERS-1)
        IF absent_player <> p THEN
            GOSUB show_last_turns_score
        END IF
    NEXT p
    GOSUB play_sound_bing

    'bong: total scores; says TOTALS in same location
    PRINT AT SCREEN_STATUS_POS_END_TURN_LABEL COLOR WHITE,"TOTALS"
    FOR p = 0 TO (N_PLAYERS-1)
        IF absent_player <> p THEN
            GOSUB show_score
        END IF
    NEXT p
    GOSUB play_sound_bong

    'SCORE TO WIN (an alternate victory, not in the original): the game ends, like at the end of the term of office,
    'once a player's total reaches score_to_win (checked here, when the totals are added up; if both get there on the
    'same turn, the totals on the status bar show who's ahead). an absent player (solo play) doesn't count
    IF score_to_win THEN
        'tmp1 is who got there: 1 for player 1, 2 for player 2, 3 for both
        tmp1 = 0
        FOR p = 0 TO (N_PLAYERS-1)
            IF absent_player <> p THEN
                IF #score(p) >= score_to_win * SCORE_TO_WIN_UNIT THEN
                    tmp1 = tmp1 OR (p + 1)
                END IF
            END IF
        NEXT p
        IF tmp1 THEN
            'p is the winner (borrowed: the players' loops are done): if both got there, the higher total; 2 for a tie
            IF tmp1 = 1 THEN
                p = 0
            ELSEIF tmp1 = 2 THEN
                p = 1
            ELSEIF #score(0) > #score(1) THEN
                p = 0
            ELSEIF #score(1) > #score(0) THEN
                p = 1
            ELSE
                p = 2
            END IF
            map_index = SCREEN_POS_WINNER - SCREEN_TEXT_BG_LEFT 'keep the background under the text (see save_text_bg)
            GOSUB save_text_bg
            IF p = 0 THEN
                PRINT AT SCREEN_POS_WINNER COLOR BLACK,"PLAYER 1 WINS"
            ELSEIF p = 1 THEN
                PRINT AT SCREEN_POS_WINNER COLOR BLACK,"PLAYER 2 WINS"
            ELSE
                PRINT AT SCREEN_POS_WINNER + 2 COLOR BLACK,"TIE GAME" 'centered under the same 13 columns
            END IF
            GOSUB restore_text_bg
            GOSUB end_game 'doesn't come back
        END IF
    END IF

    'the term of office: the original ends the game after the totals, which stay on the status bar
    IF #feature_flags AND FEATURE_PLAY_N_TURNS THEN
        turns_left = turns_left - 1
        IF turns_left = 0 THEN
            GOSUB end_game 'doesn't come back
        END IF
    END IF

    'bung: back to the game
    PRINT AT SCREEN_STATUS_POS_END_TURN_LABEL COLOR WHITE,"       "
    GOSUB play_sound_bung
    GOSUB remove_lost_crops_waiting 'before the game's move_cursor uses cursor_threshold again

    seconds_left = seconds_per_turn
    'the labels were over the turns and time left, so they're redrawn (anything other than what they are now)
    last_turns_left = turns_left XOR 1
    last_seconds_left = seconds_left XOR 1
    #tmp_frame = FRAME 'the next second starts now, not when the turn's time ran out (see if_second_passed_dec_timer)
END

'PROCEDURE end_game: the original's end of game (L_547E): "FINAL  SCORE" in the middle of the screen, the sprites gone,
'   and nothing more happens (the totals stay on the status bar) until the console is reset
'PRECONDITIONS:
'   the totals are on the status bar (see end_turn)
'RETURNS:
'   never
end_game:   PROCEDURE
    map_index = SCREEN_POS_FINAL_SCORE - SCREEN_TEXT_BG_LEFT 'keep the background under the text (see save_text_bg)
    GOSUB save_text_bg
    PRINT AT SCREEN_POS_FINAL_SCORE COLOR BLACK,"FINAL  SCORE"
    GOSUB restore_text_bg

    FOR i = 0 TO 7 'the original's X_KILL_MOBS
        SPRITE i, 0, 0, 0
    NEXT i

    GOSUB play_sound_bung 'the original's chime plays to the end

end_game_idle:
    GOSUB update_destroy_building_anims 'anything still crumbling finishes (see play_chime_note)
    GOSUB update_lost_crops
    WAIT
    GOTO end_game_idle
END

'PROCEDURE save_text_bg and restore_text_bg: PRINT doesn't keep the color stack bits of the squares it's on, and changing
'   one would change the background of every square after it. so before printing text on the map, save_text_bg keeps
'   the bits of the SCREEN_TEXT_BG_LEN squares from map_index on, in #status_number (borrowed: the status bar isn't
'   redrawn after the game ends), a bit for each square, the first square's highest; restore_text_bg puts them back
'PARAMETERS:
'   map_index: the first square (the same for both)
'RETURNS:
'   #status_number: the bits (save_text_bg); #backtab's bits put back (restore_text_bg)
save_text_bg:   PROCEDURE
    #status_number = 0
    FOR i = 0 TO (SCREEN_TEXT_BG_LEN-1)
        #status_number = #status_number * 2
        IF #backtab(map_index + i) AND #COLOR_STACK_BG_SHIFT THEN
            #status_number = #status_number + 1
        END IF
    NEXT i
END

restore_text_bg:    PROCEDURE
    FOR i = 0 TO (SCREEN_TEXT_BG_LEN-1) 'last square first
        IF #status_number AND 1 THEN
            #backtab(map_index + SCREEN_TEXT_BG_LEN - 1 - i) = #backtab(map_index + SCREEN_TEXT_BG_LEN - 1 - i) OR #COLOR_STACK_BG_SHIFT
        END IF
        #status_number = #status_number / 2
    NEXT i
END

'PROCEDURE score_turn: the original's L_59CD for player p: gold, then population, then the turn's score
'PRECONDITIONS:
'   p is set
'RETURNS:
'   #money(p), #population(p), #score(p), #last_turns_score(p) (this turn's score in the low byte, the one before in the
'   high byte); #gold_this_turn(p) and fish_caught_this_turn(p) are 0 again
'MODIFIES:
'   the borrowed variables (see the top of this file), #status_number, #tmp_frame (borrowed: end_turn sets it again at
'   the end)
score_turn: PROCEDURE
    GOSUB count_buildings

    'gold: 4 a factory, 1 a fishing boat, the productivity bonus, then the base
    '#cursor_dx is factories, #cursor_x_steps schools, #cursor_y_steps hospitals (borrowed; see the top of this file);
    '#status_number (borrowed) is the bonus, then all the gold earned
    #status_number = #cursor_dx * (#cursor_x_steps + #cursor_y_steps) + #cursor_y_steps
    IF #status_number > END_TURN_MAX_BONUS_GOLD THEN
        #status_number = END_TURN_MAX_BONUS_GOLD
    END IF
    '#cursor_dx is factories, cursor_threshold fishing boats
    #status_number = #status_number + #cursor_dx * END_TURN_GOLD_PER_FACTORY + cursor_threshold * END_TURN_GOLD_PER_FISHING_BOAT
    #gold_this_turn(p) = #gold_this_turn(p) + #status_number '16 bits, where the original's is 8 (see init.bas)
    #money(p) = #money(p) + #status_number + END_TURN_BASE_GOLD

    'population: births and deaths are each (population / 10) * their rate / 100, rounded; #tmp_frame is population / 10
    #status_number = #population(p)
    #cursor_moved = 10 '#cursor_moved is the divisor (borrowed; see the top of this file)
    GOSUB divide_rounded
    #tmp_frame = #status_number '#tmp_frame (borrowed) is population / 10

    'fertility: #cursor_dy is crops, #cursor_y_steps hospitals, #cursor_x_points houses, #cursor_x_steps schools
    #status_number = END_TURN_FERTILITY + (#cursor_dy + #cursor_y_steps) * END_TURN_FERTILITY_PER_CROP + #cursor_x_points * END_TURN_FERTILITY_PER_HOUSE - #cursor_x_steps * END_TURN_FERTILITY_PER_SCHOOL
    IF #status_number > END_TURN_MAX_FERTILITY THEN
        #status_number = END_TURN_MAX_FERTILITY
    END IF
    #status_number = #status_number * #tmp_frame
    #cursor_moved = 100 '#cursor_moved is the divisor
    GOSUB divide_rounded
    #population(p) = #population(p) + #status_number 'births

    #status_number = END_TURN_MORTALITY - #cursor_y_steps * END_TURN_MORTALITY_PER_HOSPITAL 'mortality: #cursor_y_steps is hospitals
    IF #status_number < END_TURN_MIN_MORTALITY THEN
        #status_number = END_TURN_MIN_MORTALITY
    END IF
    IF #feature_flags AND FEATURE_POLLUTION THEN
        GOSUB add_factory_pollution 'adds each of player p's factories' mortality to #status_number
        #cursor_moved = 100 '#cursor_moved is the divisor again (add_factory_pollution borrows it)
        #status_number = #status_number * #tmp_frame '#tmp_frame is population / 10
    ELSE
        '#cursor_dx is factories; #tmp_frame is population / 10
        #status_number = (#status_number + #cursor_dx * END_TURN_MORTALITY_PER_FACTORY) * #tmp_frame
    END IF
    GOSUB divide_rounded
    #population(p) = #population(p) - #status_number 'deaths
    IF #population(p) > END_TURN_MAX_POPULATION THEN
        #population(p) = END_TURN_MAX_POPULATION
    END IF

    'the turn's score, added up in #tmp_frame; #cursor_y_points is population / 100 (whole hundreds: not rounded, as in
    'the original; under 100 people it's 0, and the original's division by 0 gives 0, so housing, GDP and food are 0)
    #cursor_y_points = #population(p) / 100 '#cursor_y_points is population / 100 (borrowed; see the top of this file)
    '#tmp_frame is the turn's score so far: general welfare, 1 for each school (#cursor_x_steps) and hospital
    '(#cursor_y_steps)
    #tmp_frame = #cursor_x_steps + #cursor_y_steps

    #status_number = #cursor_x_points * END_TURN_HOUSING_PER_HOUSE '#cursor_x_points is houses
    #cursor_moved = #cursor_y_points 'the divisor (#cursor_moved) is population / 100 (#cursor_y_points)
    GOSUB divide_rounded
    #cursor_moved = END_TURN_HOUSING_DIVISOR 'then the part's own divisor
    GOSUB divide_rounded
    GOSUB add_score_part

    'gold earned past END_TURN_GDP_MAX_GOLD would overflow #status_number once multiplied; that much always reaches the
    'part's cap (END_TURN_MAX_SCORE_PART) anyway while the population is under about 9,100 (above that, a turn with
    'more gold than this scores a little low)
    #status_number = #gold_this_turn(p)
    IF #status_number > END_TURN_GDP_MAX_GOLD THEN
        #status_number = END_TURN_GDP_MAX_GOLD
    END IF
    #status_number = #status_number * END_TURN_GDP_PER_GOLD
    #cursor_moved = #cursor_y_points 'the divisor (#cursor_moved) is population / 100 (#cursor_y_points)
    GOSUB divide_rounded
    #cursor_moved = END_TURN_GDP_DIVISOR 'then the part's own divisor
    GOSUB divide_rounded
    GOSUB add_score_part

    'fishing boats (or, with FEATURE_FISH_CATCH_FOOD, the fish they caught) and crops. the original's way can go past
    '32767 with more than 65, like the original; the alternate scoring's way doesn't need to (see END_TURN_MAX_FOOD)
    IF #feature_flags AND FEATURE_FISH_CATCH_FOOD THEN
        #status_number = fish_caught_this_turn(p) / END_TURN_FISH_PER_FOOD + #cursor_dy '#cursor_dy is crops
        IF #status_number > END_TURN_MAX_FOOD THEN
            #status_number = END_TURN_MAX_FOOD
        END IF
        #status_number = #status_number * END_TURN_FOOD_PER_FOOD
    ELSE
        #status_number = (cursor_threshold + #cursor_dy) * END_TURN_FOOD_PER_FOOD 'cursor_threshold is fishing boats, #cursor_dy crops
    END IF
    #cursor_moved = #cursor_y_points 'the divisor (#cursor_moved) is population / 100 (#cursor_y_points)
    GOSUB divide_rounded
    #cursor_moved = END_TURN_FOOD_DIVISOR 'then the part's own divisor
    GOSUB divide_rounded
    GOSUB add_score_part

    'in #status_number for the comparison, since #tmp_frame is UNSIGNED, and the original's is signed
    #status_number = #tmp_frame
    IF #status_number > END_TURN_MAX_SCORE THEN
        #status_number = END_TURN_MAX_SCORE
    END IF
    #score(p) = #score(p) + #status_number
    'this turn's score goes in the low byte of #last_turns_score(p), and the one before moves to the high byte (each is
    '8 bits in the original too, RSCO and PRSC; the total above gets all 16)
    #last_turns_score(p) = (#last_turns_score(p) AND $FF) * 256 + (#status_number AND $FF)

    #gold_this_turn(p) = 0
    fish_caught_this_turn(p) = 0
END

'PROCEDURE add_factory_pollution: with FEATURE_POLLUTION, adds to the mortality each of player p's factories causes:
'   END_TURN_POLLUTION_NEXT_TO if a crop, house or school (anyone's: a player can put a factory next to the other's
'   houses) is in the 8 squares around it, else END_TURN_POLLUTION_2_AWAY if one is in the 16 squares around those,
'   else 0. it looks at the 5 by 5 squares centered on the factory, leaving out any off the map (an island can be 1
'   square from the screen's edge) or on the status bar row
'PRECONDITIONS:
'   p is set; #backtab has the map
'PARAMETERS:
'   #status_number: the mortality so far (changed by this procedure)
'RETURNS:
'   #status_number: with the factories' mortality added
'MODIFIES:
'   map_index, i, j; these, borrowed (see the top of this file), which score_turn no longer needs at this point or sets
'   again: #cursor_y_points (the factory's row), #cursor_moved (the factory's column), #cursor_dx (the factory's mortality;
'   with this rule, the count of factories isn't needed for mortality)
add_factory_pollution:  PROCEDURE
    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_FACTORY * CARD_MULT) THEN
            GOSUB get_map_ownership 'before any tmp is used, since they don't last past a GOSUB
            IF map_ownership_result = p THEN
                #cursor_y_points = map_index / MAP_COLS 'the factory's row
                #cursor_moved = map_index - #cursor_y_points * MAP_COLS 'the factory's column
                #cursor_dx = 0 'the factory's mortality, so far
                'i and j go across the 5 by 5 squares: the row and column checked are the factory's, plus i - 2 and
                'j - 2. tmp2 is the row checked plus 2, and tmp3 the column plus 2 (so they're never below 0); tmp1 is
                'the card there
                FOR i = 0 TO 4
                    tmp2 = #cursor_y_points + i
                    IF tmp2 >= 2 THEN
                    IF tmp2 < MAP_ROWS + 1 THEN 'not past the last map row (row MAP_ROWS - 1 is the status bar)
                        FOR j = 0 TO 4
                            tmp3 = #cursor_moved + j
                            IF tmp3 >= 2 THEN
                            IF tmp3 < MAP_COLS + 2 THEN
                                tmp1 = cardnum_from_backtab(#backtab((tmp2 - 2) * MAP_COLS + tmp3 - 2))
                                IF tmp1 = CARD_NUM_CROPS OR tmp1 = CARD_NUM_HOUSE OR tmp1 = CARD_NUM_SCHOOL OR cardnum_is_upgraded(tmp1) THEN 'level 2 crops and houses too
                                    IF i >= 1 AND i <= 3 AND j >= 1 AND j <= 3 THEN 'in the 8 squares around it
                                        #cursor_dx = END_TURN_POLLUTION_NEXT_TO
                                    ELSEIF #cursor_dx = 0 THEN 'only 2 squares away, and nothing nearer found yet
                                        #cursor_dx = END_TURN_POLLUTION_2_AWAY
                                    END IF
                                END IF
                            END IF
                            END IF
                        NEXT j
                    END IF
                    END IF
                NEXT i
                #status_number = #status_number + #cursor_dx
            END IF
        END IF
    NEXT map_index
END

'PROCEDURE add_score_part: adds a part of the score (housing, GDP or food), already divided by population / 100 and then
'   by the part's own divisor (see score_turn), to the turn's score in #tmp_frame, up to 30. like the original, a part
'   that went past 32767 would come out below 0, and stay that way
'PRECONDITIONS:
'   none
'PARAMETERS:
'   #status_number (borrowed): the part (changed by this procedure)
'RETURNS:
'   #tmp_frame (borrowed): the turn's score so far, with this part added
add_score_part: PROCEDURE
    IF #status_number > END_TURN_MAX_SCORE_PART THEN '#status_number is the part
        #status_number = END_TURN_MAX_SCORE_PART
    END IF
    #tmp_frame = #tmp_frame + #status_number '#tmp_frame is the turn's score so far
END

'PROCEDURE divide_rounded: divides, rounding, the way the original's EXEC does (X_DIVR, which calls X_DIV): half the
'   divisor is added, then it divides toward 0, by the numbers without their signs, and puts the sign back. dividing
'   by 0 gives 0. IntyBASIC's / doesn't know about signs, so this does it by hand
'PRECONDITIONS:
'   none
'PARAMETERS:
'   #status_number (borrowed from the status bar): the number to divide (signed)
'   #cursor_moved (borrowed from move_cursor; see the top of this file): the divisor
'RETURNS:
'   #status_number: the result
divide_rounded: PROCEDURE
    IF #cursor_moved = 0 THEN '#cursor_moved is the divisor (borrowed; see the top of this file)
        #status_number = 0
        RETURN
    END IF
    #status_number = #status_number + #cursor_moved / 2
    IF #status_number < 0 THEN
        #status_number = -((-#status_number) / #cursor_moved)
    ELSE
        #status_number = #status_number / #cursor_moved
    END IF
END

'PROCEDURE count_buildings: counts what player p has, as the original keeps count as things are built and destroyed:
'   factories, crops, schools, hospitals and houses on their land, and fishing boats (parked ones, and the one they're
'   steering, but not one that's sinking)
'PRECONDITIONS:
'   p is set; #backtab has the map
'RETURNS:
'   #cursor_dx, #cursor_dy, #cursor_x_steps, #cursor_y_steps, #cursor_x_points, cursor_threshold
'MODIFIES:
'   map_index
count_buildings:    PROCEDURE
    #cursor_dx = 0 'factories (borrowed; see the top of this file)
    #cursor_dy = 0 'crops
    #cursor_x_steps = 0 'schools
    #cursor_y_steps = 0 'hospitals
    #cursor_x_points = 0 'houses
    cursor_threshold = 0 'fishing boats
    IF current_form(p) = FORM_FISHING_BOAT THEN
        cursor_threshold = 1 'fishing boats: the one they're steering
    END IF

    'GRAM cards only: the status bar's GROM text could have the same numbers. the owner is looked up first (it's a
    'GOSUB, and tmp1 doesn't last past one), and only used for a building: map_ownership_result is the land's owner,
    'which in solo play is the player who's playing, for both islands (see get_map_ownership). tmp1 is the card number
    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF #backtab(map_index) AND CARD_BASELINE THEN
            GOSUB get_map_ownership
            tmp1 = cardnum_from_backtab(#backtab(map_index))
            IF tmp1 = CARD_NUM_FISHING_BOAT THEN
                IF color_from_backtab(#backtab(map_index)) = player_color(p) THEN 'a boat's color is its owner's
                    cursor_threshold = cursor_threshold + 1 'fishing boats
                END IF
            ELSEIF tmp1 = CARD_NUM_CROPS_2 THEN 'a level 2 crop (FEATURE_BUILDING_UPGRADES) counts as 2 crops (before the range below: its card is past it, but >=)
                IF map_ownership_result = p THEN
                    #cursor_dy = #cursor_dy + 2 'crops
                END IF
            ELSEIF tmp1 = CARD_NUM_HOUSE_2 THEN 'a level 2 house counts as 2 houses: it houses twice as many people
                IF map_ownership_result = p THEN
                    #cursor_x_points = #cursor_x_points + 2 'houses
                END IF
            ELSEIF tmp1 >= CARD_NUM_FACTORY THEN
            IF tmp1 <= CARD_NUM_HOUSE THEN
            IF map_ownership_result = p THEN 'by the land it's on: a building's color is its own, not its owner's
                IF tmp1 = CARD_NUM_FACTORY THEN
                    #cursor_dx = #cursor_dx + 1 'factories
                ELSEIF tmp1 = CARD_NUM_CROPS THEN
                    #cursor_dy = #cursor_dy + 1 'crops
                ELSEIF tmp1 = CARD_NUM_SCHOOL THEN
                    #cursor_x_steps = #cursor_x_steps + 1 'schools
                ELSEIF tmp1 = CARD_NUM_HOSPITAL THEN
                    #cursor_y_steps = #cursor_y_steps + 1 'hospitals
                ELSE
                    #cursor_x_points = #cursor_x_points + 1 'houses
                END IF
            END IF
            END IF
            END IF
        END IF
    NEXT map_index
END

'PROCEDURE lose_crops: each crop, on either island, has a 1 in 3 chance of being lost. the original has no animation for
'   it, and no sound: the land comes back right away. with FEATURE_BUILDING_ANIMS, up to END_TURN_MAX_LOST_CROP_ANIMS of
'   them are marked to crumble instead, a batch at a time (see update_lost_crops), and the rest are gone right away
'PRECONDITIONS:
'   #backtab has the map
'RETURNS:
'   cursor_threshold: how many are waiting to crumble (borrowed; see the top of this file)
'MODIFIES:
'   #backtab; map_index
lose_crops: PROCEDURE
    cursor_threshold = 0 'none waiting yet (it was the fishing boats, done with now)
    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_CROPS * CARD_MULT) THEN
            IF RANDOM(END_TURN_CROP_LOSS_CHANCE) = 0 THEN
                tmp1 = 0 '1 if it's marked to crumble
                IF #feature_flags AND FEATURE_BUILDING_ANIMS THEN
                    'cursor_threshold is how many are waiting to crumble (borrowed; see the top of this file)
                    IF cursor_threshold < END_TURN_MAX_LOST_CROP_ANIMS THEN
                        #backtab(map_index) = #backtab(map_index) OR #LOST_CROP_PENDING
                        cursor_threshold = cursor_threshold + 1 'crops waiting
                        tmp1 = 1
                    END IF
                END IF
                IF tmp1 = 0 THEN
                    GOSUB remove_building 'puts map_index back
                END IF
            END IF
        ELSEIF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_CROPS_2 * CARD_MULT) THEN
            'a level 2 crop (FEATURE_BUILDING_UPGRADES) has the same chance, but loses only its upgrade: it's level 1 again
            IF RANDOM(END_TURN_CROP_LOSS_CHANCE) = 0 THEN
                #backtab(map_index) = (#backtab(map_index) AND #NEGATE_CARDNUM_BITS) OR (CARD_NUM_CROPS * CARD_MULT)
            END IF
        END IF
    NEXT map_index
END

'PROCEDURE update_lost_crops: called once per frame during the chime (see play_chime_note), and on the end screen (see
'   end_game), but not in the game, where move_cursor uses cursor_threshold: starts the lost crops marked by lose_crops
'   crumbling, from the top left, in whichever of the destruction animation's slots are free. they all take as long, so
'   they go in batches
'PRECONDITIONS:
'   init_destroy_building_anims has been called
'RETURNS:
'   cursor_threshold
'MODIFIES:
'   #backtab; map_index
update_lost_crops:  PROCEDURE
    IF cursor_threshold = 0 THEN 'cursor_threshold is how many lost crops are waiting to crumble (borrowed; see the top of this file)
        RETURN
    END IF
    IF destroy_building_anims_active >= N_DESTROY_BUILDING_ANIMS THEN 'no free slot
        RETURN
    END IF

    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF #backtab(map_index) AND #LOST_CROP_PENDING THEN
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_CROPS * CARD_MULT) THEN 'not if the weather already started it crumbling
            #backtab(map_index) = #backtab(map_index) AND #NEGATE_LOST_CROP_PENDING
            cursor_threshold = cursor_threshold - 1 'crops waiting
            destroy_building_anim_reverse_param = 0
            destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_REMOVE_BUILDING
            GOSUB start_destroy_building_anim
            IF cursor_threshold = 0 THEN 'none left waiting
                RETURN
            END IF
            IF destroy_building_anims_active >= N_DESTROY_BUILDING_ANIMS THEN
                RETURN
            END IF
        END IF
        END IF
    NEXT map_index

    'the rest weren't found: something else got to them first (a rebel landing on one, or the weather), and took the
    'mark away with it
    cursor_threshold = 0 'crops waiting: none
END

'PROCEDURE remove_lost_crops_waiting: at the end of the chime, any lost crops still waiting to crumble (see
'   update_lost_crops) are just gone, as without FEATURE_BUILDING_ANIMS, since the count of them is borrowed
'PRECONDITIONS:
'   cursor_threshold is how many are waiting (see lose_crops)
'RETURNS:
'   cursor_threshold is 0
'MODIFIES:
'   #backtab; map_index
remove_lost_crops_waiting:  PROCEDURE
    IF cursor_threshold = 0 THEN 'cursor_threshold is how many lost crops are waiting to crumble (borrowed; see the top of this file)
        RETURN
    END IF
    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF #backtab(map_index) AND #LOST_CROP_PENDING THEN
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_CROPS * CARD_MULT) THEN
            GOSUB remove_building 'the land, without the mark; puts map_index back
        END IF
        END IF
    NEXT map_index
    cursor_threshold = 0 'crops waiting: none
END

'PROCEDURE rebels_after_turn: a rebel comes to player p's island, or goes, by how their score did (see
'   END_TURN_REBEL_SCORE_CHANGE): a new one goes where a bought one could, but on their own island (see place_rebel),
'   and destroys a building if it lands on one
'PRECONDITIONS:
'   p is set; #last_turns_score(p) has this turn's score in its low byte and the one before in its high byte (see
'   score_turn)
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab; other_p (game_loop sets it again), map_index, building_index, result, #status_number
rebels_after_turn:  PROCEDURE
    'like the original, the two 8-bit scores are compared as numbers from 0 to 255; #status_number is the one before
    #status_number = (#last_turns_score(p) / 256) AND $FF
    IF #status_number >= (#last_turns_score(p) AND $FF) + END_TURN_REBEL_SCORE_CHANGE THEN
        GOSUB add_rebel_after_turn
    ELSEIF (#last_turns_score(p) AND $FF) >= #status_number + END_TURN_REBEL_SCORE_CHANGE THEN
        GOSUB remove_rebel_after_turn
    ELSEIF (#last_turns_score(p) AND $FF) < END_TURN_REBEL_LOW_SCORE THEN
        GOSUB add_rebel_after_turn
    ELSEIF (#last_turns_score(p) AND $FF) >= END_TURN_REBEL_HIGH_SCORE THEN
        GOSUB remove_rebel_after_turn
    END IF
END

'PROCEDURE add_rebel_after_turn: a rebel on player p's own island, if there's anywhere it can go (the original tries 250
'   random squares, and gives up if none of them will do)
add_rebel_after_turn:   PROCEDURE
    other_p = p 'place_rebel puts it on other_p's island, the opponent's for a bought one
    GOSUB place_rebel
END

'PROCEDURE remove_rebel_after_turn: the first rebel on player p's island (from the top left, as in the original) is
'   gone, and the land comes back
remove_rebel_after_turn:    PROCEDURE
    FOR map_index = 0 TO (MAP_N_CARDS-1)
        IF (#backtab(map_index) AND #CARDNUM_AND_GRAM_BITS) = (CARD_BASELINE + CARD_NUM_REBEL * CARD_MULT) THEN
            GOSUB get_map_ownership 'in solo play, all the land is the player who's playing
            IF map_ownership_result = p THEN
                GOSUB remove_building
                RETURN
            END IF
        END IF
    NEXT map_index
END
