'********************************************
'*         destroy-building-anim.bas        *
'********************************************
'*                                          *
'*  destruction animation: when something   *
'*  is destroyed, scattered pixels in its   *
'*  color crumble to the bottom of its      *
'*  square into a pile, then it's gone.     *
'*  can also play in reverse (pile to       *
'*  scattered pixels), for something        *
'*  coming back (title screen letters)      *
'*                                          *
'*  like the dying boat (see anim.bas),     *
'*  the square's card in #backtab is        *
'*  swapped for each frame, keeping its     *
'*  color and color stack bits. while it    *
'*  plays, the square still counts as a     *
'*  building (see has_building_or_rebel)    *
'*                                          *
'********************************************

CONST N_DESTROY_BUILDING_ANIMS = 4 'at most 4 at once; if all are in use, a new one skips straight to the end
CONST DESTROY_BUILDING_ANIM_FRAMES_PER_STEP = 8 'frames per animation step
CONST DESTROY_BUILDING_ANIM_PILE_STEPS = 3 'extra steps the pile stays before it's gone (or, in reverse, before it starts rising)
CONST DESTROY_BUILDING_ANIM_N_STEPS = DESTROY_BUILDING_ANIM_N_FRAMES + DESTROY_BUILDING_ANIM_PILE_STEPS
CONST DESTROY_BUILDING_ANIM_TOTAL_FRAMES = DESTROY_BUILDING_ANIM_N_STEPS * DESTROY_BUILDING_ANIM_FRAMES_PER_STEP '72 frames, about 1.2 seconds
CONST DESTROY_BUILDING_ANIM_FREE = 255 'destroy_building_anim_step value for a slot not in use
CONST DESTROY_BUILDING_ANIM_END_REMOVE_BUILDING = 255 'destroy_building_anim_end_param value: when done, remove_building puts back the land (see start_destroy_building_anim)
CONST DESTROY_BUILDING_ANIM_END_REBEL = 254 'destroy_building_anim_end_param value: when done, the rebel materializes there if FEATURE_REBEL_ANIM is on, or is just set (see update_destroy_building_anims)
CONST DESTROY_BUILDING_ANIM_END_SET_REBEL = 253 'destroy_building_anim_end_param value for a rebel materializing: plays the rebel's own frames (see bitmap-materialize-rebel-anim.bas) instead, then set_building puts the rebel there

'PROCEDURE init_destroy_building_anims: initializes destruction animation variables; no animations at start
'PRECONDITIONS:
'   none
'RETURNS:
'   all slots free
init_destroy_building_anims:  PROCEDURE
    'all 8-bit, since 16-bit variables are scarce
    DIM destroy_building_anim_step(N_DESTROY_BUILDING_ANIMS) 'current step, or DESTROY_BUILDING_ANIM_FREE
    DIM destroy_building_anim_timer(N_DESTROY_BUILDING_ANIMS) 'frames left in the current step
    DIM destroy_building_anim_reverse(N_DESTROY_BUILDING_ANIMS) '1 if playing in reverse
    DIM destroy_building_anim_index(N_DESTROY_BUILDING_ANIMS) '#backtab index of the square
    DIM destroy_building_anim_end(N_DESTROY_BUILDING_ANIMS) 'what's left when done (see start_destroy_building_anim)
    DIM destroy_building_anim_reverse_param, destroy_building_anim_end_param 'parameters for start_destroy_building_anim
    DIM destroy_building_anims_active 'how many slots are in use, so update_destroy_building_anims can skip its loop when none are

    FOR i = 0 TO (N_DESTROY_BUILDING_ANIMS-1)
        destroy_building_anim_step(i) = DESTROY_BUILDING_ANIM_FREE
    NEXT i
    destroy_building_anims_active = 0
END

'PROCEDURE start_destroy_building_anim: starts a destruction animation on the square at map_index, in the first free slot
'PRECONDITIONS:
'   the card at map_index has the color the animation should be (its color and color stack bits are kept)
'PARAMETERS:
'   map_index: the square
'   destroy_building_anim_reverse_param: 1 to play in reverse (pile to scattered pixels), 0 for normal
'   destroy_building_anim_end_param: what's left on the square when done: DESTROY_BUILDING_ANIM_END_REMOVE_BUILDING for the game (the land
'       is put back by remove_building, which also fixes the color stack bits), DESTROY_BUILDING_ANIM_END_REBEL for a rebel
'       landing on a building (then the rebel materializes), DESTROY_BUILDING_ANIM_END_SET_REBEL for just the rebel
'       materializing (see start_rebel_materialize_anim), or a GROM card number, in black, keeping
'       the color stack bit (for the title screen: 0 for a blank, or a letter)
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab at map_index (and at map_index + 1, if all slots are in use and it skips straight to the end)
start_destroy_building_anim:  PROCEDURE
    FOR j = 0 TO (N_DESTROY_BUILDING_ANIMS-1) 'j, since weather_hit_background calls this from inside a loop on i
        IF destroy_building_anim_step(j) = DESTROY_BUILDING_ANIM_FREE THEN
            destroy_building_anim_step(j) = 0
            destroy_building_anims_active = destroy_building_anims_active + 1
            destroy_building_anim_timer(j) = DESTROY_BUILDING_ANIM_FRAMES_PER_STEP
            destroy_building_anim_reverse(j) = destroy_building_anim_reverse_param
            destroy_building_anim_index(j) = map_index
            destroy_building_anim_end(j) = destroy_building_anim_end_param
            GOSUB set_destroy_building_anim_card
            RETURN 'only one
        END IF
    NEXT j

    'all slots in use: no animation, just the end
    GOSUB end_destroy_building_anim
END

'PROCEDURE start_rebel_destroy_building_anim: starts the animation for a rebel landing on a building at map_index: it
'   crumbles, then the rebel materializes (if FEATURE_REBEL_ANIM is on), and set_building puts the rebel there when it's done
'   (a procedure of its own so num-keys.bas can use it: num-keys.bas comes before this file, so it can't use the
'   variables and constants here, only GOSUB to its procedures)
'PRECONDITIONS:
'   none
'PARAMETERS:
'   map_index: the square
'RETURNS:
'   nothing
start_rebel_destroy_building_anim:  PROCEDURE
    destroy_building_anim_reverse_param = 0
    destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_REBEL
    GOSUB start_destroy_building_anim
END

'PROCEDURE start_rebel_materialize_anim: starts the animation for a rebel landing on an empty square at map_index: it
'   materializes (see bitmap-materialize-rebel-anim.bas)
'   (a procedure of its own so num-keys.bas can use it; see start_rebel_destroy_building_anim)
'PRECONDITIONS:
'   the rebel is already set at map_index (by set_building), so the square has the rebel's color and color stack bit
'PARAMETERS:
'   map_index: the square
'RETURNS:
'   nothing
start_rebel_materialize_anim:  PROCEDURE
    destroy_building_anim_reverse_param = 0
    destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_SET_REBEL
    GOSUB start_destroy_building_anim
END

'PROCEDURE update_destroy_building_anims: called once per frame (from update_anim_global in the game); advances the animations,
'   and finishes the ones that are done
'PRECONDITIONS:
'   init_destroy_building_anims has been called
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab; map_index
update_destroy_building_anims:    PROCEDURE
    IF destroy_building_anims_active = 0 THEN 'nothing to do (the loop below takes time even when no slot is in use)
        RETURN
    END IF
    FOR j = 0 TO (N_DESTROY_BUILDING_ANIMS-1)
        IF destroy_building_anim_step(j) <> DESTROY_BUILDING_ANIM_FREE THEN
            destroy_building_anim_timer(j) = destroy_building_anim_timer(j) - 1
            IF destroy_building_anim_timer(j) = 0 THEN
                destroy_building_anim_step(j) = destroy_building_anim_step(j) + 1
                'tmp1 is the number of steps: a rebel materializing has its own frames, and no pile
                tmp1 = DESTROY_BUILDING_ANIM_N_STEPS
                IF destroy_building_anim_end(j) = DESTROY_BUILDING_ANIM_END_SET_REBEL THEN
                    tmp1 = MATERIALIZE_REBEL_ANIM_N_FRAMES
                END IF

                IF destroy_building_anim_step(j) = tmp1 AND destroy_building_anim_end(j) = DESTROY_BUILDING_ANIM_END_REBEL AND (#feature_flags AND FEATURE_REBEL_ANIM) <> 0 THEN
                    'crumbled under a rebel: now the same slot plays the rebel materializing, in black (the rebel's color)
                    #backtab(destroy_building_anim_index(j)) = #backtab(destroy_building_anim_index(j)) AND #NEGATE_COLOR_BITS
                    destroy_building_anim_step(j) = 0
                    destroy_building_anim_timer(j) = DESTROY_BUILDING_ANIM_FRAMES_PER_STEP
                    destroy_building_anim_end(j) = DESTROY_BUILDING_ANIM_END_SET_REBEL
                    GOSUB set_destroy_building_anim_card
                ELSEIF destroy_building_anim_step(j) = tmp1 THEN 'done (for END_REBEL without FEATURE_REBEL_ANIM, end_destroy_building_anim sets the rebel right away)
                    map_index = destroy_building_anim_index(j)
                    destroy_building_anim_end_param = destroy_building_anim_end(j)
                    destroy_building_anim_step(j) = DESTROY_BUILDING_ANIM_FREE
                    destroy_building_anims_active = destroy_building_anims_active - 1
                    GOSUB end_destroy_building_anim
                ELSE
                    destroy_building_anim_timer(j) = DESTROY_BUILDING_ANIM_FRAMES_PER_STEP
                    GOSUB set_destroy_building_anim_card
                END IF
            END IF
        END IF
    NEXT j
END

'PROCEDURE set_destroy_building_anim_card: puts slot j's current frame on its square
'   normal: the frames in order, then the last frame (the pile) stays for DESTROY_BUILDING_ANIM_PILE_STEPS steps;
'   reverse: the same steps backward
'PRECONDITIONS:
'   j is an active slot
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab at the slot's square
set_destroy_building_anim_card:    PROCEDURE
    IF destroy_building_anim_end(j) = DESTROY_BUILDING_ANIM_END_SET_REBEL THEN 'a rebel materializing: its own frames, in order
        #backtab(destroy_building_anim_index(j)) = #backtab(destroy_building_anim_index(j)) AND #NEGATE_CARDNUM_BITS OR (CARD_BASELINE + (CARD_NUM_MATERIALIZE_REBEL_ANIM + destroy_building_anim_step(j)) * CARD_MULT)
        RETURN
    END IF

    'tmp1 is the frame
    IF destroy_building_anim_reverse(j) THEN
        tmp1 = (DESTROY_BUILDING_ANIM_N_STEPS - 1) - destroy_building_anim_step(j)
    ELSE
        tmp1 = destroy_building_anim_step(j)
    END IF
    IF tmp1 >= DESTROY_BUILDING_ANIM_N_FRAMES THEN 'the pile
        tmp1 = DESTROY_BUILDING_ANIM_N_FRAMES - 1
    END IF

    'same as the dying boat: keep everything but the card number, and make it a GRAM card (title letters are GROM)
    #backtab(destroy_building_anim_index(j)) = #backtab(destroy_building_anim_index(j)) AND #NEGATE_CARDNUM_BITS OR (CARD_BASELINE + (CARD_NUM_DESTROY_BUILDING_ANIM + tmp1) * CARD_MULT)
END

'PROCEDURE end_destroy_building_anim: leaves what's supposed to be on the square once its animation is done
'PARAMETERS:
'   map_index: the square
'   destroy_building_anim_end_param: see start_destroy_building_anim
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab at map_index (and the cards after it, through remove_building or set_building); building_index for a rebel
end_destroy_building_anim:    PROCEDURE
    IF destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_REMOVE_BUILDING THEN
        GOSUB remove_building
    ELSEIF destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_REBEL OR destroy_building_anim_end_param = DESTROY_BUILDING_ANIM_END_SET_REBEL THEN
        'the rebel (END_REBEL only gets here if all slots were in use, so there was no animation)
        building_index = CARD_NUM_REBEL - CARD_NUM_BUILD
        GOSUB set_building
    ELSE
        #backtab(map_index) = (#backtab(map_index) AND #COLOR_STACK_BG_SHIFT) + destroy_building_anim_end_param * CARD_MULT
    END IF
END
