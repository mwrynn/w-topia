'********************************************
'*              move-cursor.bas             *
'********************************************
'*                                          *
'*  cursor movement related procedures      *
'*  also includes boat moving logic         *
'*                                          *
'********************************************

'FEATURE_EXACT_LAND_EDGE: boat_edge_state's bits (see check_boat_land_edge). they're set back to 0 (but for
'BOAT_EDGE_FACING_LEFT) whenever a player changes form to a boat or back to the cursor (see attempt_to_select_boat,
'attempt_to_switch_to_cursor and update_anim_player), since move_cursor uses them for any form, and
'check_boat_land_edge only runs for a boat
CONST BOAT_EDGE_WAIT = $03 'turns left until the frame with the boat's new position has been drawn and its collision bits read
CONST BOAT_EDGE_BLOCKED_RIGHT = $04 'the boat was moved back from land the last time it moved this way, so it doesn't try again
CONST BOAT_EDGE_BLOCKED_LEFT = $08 '(until it moves somewhere else)
CONST BOAT_EDGE_BLOCKED_DOWN = $10
CONST BOAT_EDGE_BLOCKED_UP = $20
'which way the boat faced when its position was last found clear (mirror_x 1, times this): turning around changes the
'boat's shape, so it can touch land without moving. so a turn is checked the same way as a move, and taken back (and
'that way blocked) if it touched land. otherwise a boat could turn into the land's notches and stay touching it, and
'then every move it tried would touch land too, and be taken back: it would be stuck
CONST BOAT_EDGE_FACING_LEFT = $40
'a diagonal move (sideways and up or down at once) that touches land isn't just taken back and blocked both ways:
'first just its sideways part is tried, then just its up or down part, each checked the same way, and the first that's
'clear stands; only if neither is, are both ways blocked. so a boat slides along the coast, and can get out of a bay,
'instead of stopping at every corner. while this bit is on, it's trying one part: with an up or down bit on, the
'sideways part (that bit says which way the up or down part goes, to try next); with a left or right bit on, the up or
'down part (that bit says which way the sideways part went, to block if this fails too)
CONST BOAT_EDGE_TRYING_PART = $80
'a move made in one frame is in SPRITE's values the next frame, which IntyBASIC's interrupt hands to the STIC at the
'frame after that; that frame is drawn, and its collision bits are saved at the following interrupt: so they're in #col
'3 frames after the move. check_boat_land_edge runs on the player's turns, every PLAYER_TURN_PASSES (2) frames (see
'game_loop): it notices the move at the next turn, 2 frames after it, and waits 1 more turn, to 4 frames after it
CONST BOAT_EDGE_LAG_TURNS = 1

'PROCEDURE move_cursor: updates cursor move points, and may move the cursor as well,
'   considering the player's threshold cursor_move_threshold (or boat_move_threshold for a boat). respects screen boundaries
'PRECONDITIONS:
'   set p
'   col must be set
'POSTCONDITIONS:
'   
'PARAMETERS:
'   cont_input: item-per-player array: input that will figure into how to adjust both x and y move points
'   #cur_x_move_points: item-per-player array: the current move points in the x dimension, will be updated acc. to cont_input
'   #cur_y_move_points: item-per-player array: the current move points in the y dimension, will be updated acc. to cont_input
'   cur_x: item-per-player array: the current position of the cursor, x dimension, will be updated acc. to whether #cur_x_move_points exceeds threshold
'   cur_y: item-per-player array: the current position of the cursor, y dimension, will be updated acc. to whether #cur_x_move_points exceeds threshold
'   last_cur_x: item-per-player array: "last" position of the cursor, x dimension, used to keep track of where to "bump" back to in case of boat collision with land or screen edge
'   last_cur_y: item-per-player array: "last" position of the cursor, y dimension, used to keep track of where to "bump" back to in case of boat collision with land or screen edge
'   mirror_x: item-per-player array: 0/1 for whether to mirror the sprite in the x dim
'   current_form item-per-player array: used to determine whether to use cursor vs. boat logic
'   anim_frame: item-per-player array: used only in case of fishing boat death (so far)
'   anim_frame_timer: item-per-player array: used only in case of fishing boat death (so far)
'RETURNS:
'   #cur_x_move_points: the updated move points in the x dimension (for current index of p)
'   #cur_y_move_points: the updated move points in the y dimension (for current index of p)
'   cur_x: the updated position of the cursor, x dimension (for current index of p; only updated if updated #cur_x_move_points exceeds threshold) 
'   cur_y: the updated position of the cursor, y dimension (for current index of p; only updated if updated #cur_y_move_points exceeds threshold) 
'   last_cur_x: updated to keep track of last position of cursor, x dimension (for current index of p)
'   last_cur_y: updated to keep track of last position of cursor, y dimension (for current index of p)
'   mirror_x: updated 0/1 for whether to mirror the sprite in the x dim (for current index of p)
'   anim_frame: set beginning of frame of animation only in case of fishing boat death (for current index of p)
'   anim_frame_timer: only in case of fishing boat death (so far) (for current index of p)

move_cursor:   PROCEDURE
    'this runs on each of the player's turns (see PLAYER_TURN_PASSES), so it reads the controller once into variables,
    'and does its tests one at a time (IntyBASIC works out every part of an OR or AND, even once the answer is known)

    'exit out quick if disc not pressed (tmp1 is the disc's direction, 0 if it isn't pressed)
    tmp1 = cont_input(p) AND $1F
    IF tmp1 = 0 THEN
        RETURN
    END IF
    'or if a key is pressed (magic from Óscar's book - intended to match original game's UI behavior). tmp2 is the
    'side button and keypad bits
    tmp2 = cont_input(p) AND $E0
    IF tmp2 = $80 THEN
        RETURN
    ELSEIF tmp2 = $40 THEN
        RETURN
    ELSEIF tmp2 = $20 THEN
        RETURN
    END IF

    IF current_form(p) = FORM_DYING_FISHING_BOAT THEN
        RETURN
    END IF

    'the 8-bit variables below are set before they're read, every time this runs, so the end of a turn borrows them
    '(see end-turn.bas): keep it that way, or give the end of turn its own
    DIM #cursor_backtab_overlaps
    DIM #cursor_moved '1 if the cursor (or boat) moved a pixel this turn
    DIM #cursor_dx, #cursor_dy 'the move points for the disc's direction, per frame (see direction_offset_x)
    DIM cursor_threshold 'the move threshold for this form (kept in a variable, since tmp1 doesn't last past the GOSUBs below)
    DIM #cursor_x_steps, #cursor_y_steps 'pixels to move this turn, each way (see below)

    #cursor_dx = direction_offset_x(tmp1)
    #cursor_dy = direction_offset_y(tmp1)

    IF current_form(p) = FORM_CURSOR THEN
        cursor_threshold = cursor_move_threshold(p)
    ELSE
        cursor_threshold = boat_move_threshold(p)
    END IF

    'a player's turn comes every PLAYER_TURN_PASSES passes (see game_loop), so the move points of that many frames are
    'added here, a frame at a time, the same way as when this ran every frame: every speed comes out the same, the
    'fastest included (a pixel each frame is 2 pixels a turn). #cursor_x_steps and #cursor_y_steps add up the pixels to
    'move. if one of the "right" directions is held long enough, it's a step right, and so on. the move points and the
    'boat's edge state are copied into plain variables for this, since an array element (with (p)) takes longer to
    'get at, and this does it several times
    'with FEATURE_EXACT_LAND_EDGE, a boat waiting to see whether its last move touched land (see check_boat_land_edge)
    'doesn't move yet, but keeps its move points, so it moves as soon as it can: at its usual speed, unless that's faster
    'than the wait. a way it's blocked doesn't move at all. tmp1 is 1 while it waits; that also starts as soon as it
    'moves, for the rest of the turn, as check_boat_land_edge would have started it before the next frame. tmp2 is the
    'boat's edge state (see BOAT_EDGE_WAIT), for the ways it's blocked
    DIM #cursor_x_points, #cursor_y_points '#cur_x_move_points(p) and #cur_y_move_points(p) while they're worked out
    #cursor_x_points = #cur_x_move_points(p)
    #cursor_y_points = #cur_y_move_points(p)
    tmp2 = boat_edge_state(p)
    tmp1 = tmp2 AND BOAT_EDGE_WAIT
    #cursor_x_steps = 0
    #cursor_y_steps = 0
    IF tmp1 THEN
        'a quick way for a boat that's waiting the whole turn (every other turn for a moving boat): no steps, it just
        'keeps the move points (the loop below would come out the same, a frame at a time)
        #cursor_x_points = #cursor_x_points + #cursor_dx * PLAYER_TURN_PASSES
        #cursor_y_points = #cursor_y_points + #cursor_dy * PLAYER_TURN_PASSES
    ELSE
        FOR j = 1 TO PLAYER_TURN_PASSES
            #cursor_x_points = #cursor_x_points + #cursor_dx
            #cursor_y_points = #cursor_y_points + #cursor_dy

            IF #cursor_x_points >= cursor_threshold THEN
                IF tmp1 THEN
                    'wait, keeping the move points
                ELSEIF tmp2 AND BOAT_EDGE_BLOCKED_RIGHT THEN
                    #cursor_x_points = 0
                ELSE
                    #cursor_x_points = 0
                    #cursor_x_steps = #cursor_x_steps + 1
                END IF
            ELSEIF #cursor_x_points <= -cursor_threshold THEN
                IF tmp1 THEN
                    'wait, keeping the move points
                ELSEIF tmp2 AND BOAT_EDGE_BLOCKED_LEFT THEN
                    #cursor_x_points = 0
                ELSE
                    #cursor_x_points = 0
                    #cursor_x_steps = #cursor_x_steps - 1
                END IF
            END IF

            IF #cursor_y_points >= cursor_threshold THEN
                IF tmp1 THEN
                    'wait, keeping the move points
                ELSEIF tmp2 AND BOAT_EDGE_BLOCKED_DOWN THEN
                    #cursor_y_points = 0
                ELSE
                    #cursor_y_points = 0
                    #cursor_y_steps = #cursor_y_steps + 1
                END IF
            ELSEIF #cursor_y_points <= -cursor_threshold THEN
                IF tmp1 THEN
                    'wait, keeping the move points
                ELSEIF tmp2 AND BOAT_EDGE_BLOCKED_UP THEN
                    #cursor_y_points = 0
                ELSE
                    #cursor_y_points = 0
                    #cursor_y_steps = #cursor_y_steps - 1
                END IF
            END IF

            'a boat with FEATURE_EXACT_LAND_EDGE that has moved waits for the rest of the turn (see above)
            IF tmp1 = 0 THEN
                IF #cursor_x_steps OR #cursor_y_steps THEN
                    IF current_form(p) <> FORM_CURSOR THEN
                        IF #feature_flags AND FEATURE_EXACT_LAND_EDGE THEN
                            tmp1 = 1
                        END IF
                    END IF
                END IF
            END IF
        NEXT j
    END IF
    #cur_x_move_points(p) = #cursor_x_points
    #cur_y_move_points(p) = #cursor_y_points

    'now move, with checks
    #cursor_moved = 0
    IF #cursor_x_steps THEN
        last_cur_x(p) = cur_x(p)
        cur_x(p) = cur_x(p) + #cursor_x_steps
        #cursor_moved = 1
        IF #cursor_x_steps > 0 THEN
            GOSUB keep_cur_in_bounds_x_max
        ELSE
            GOSUB keep_cur_in_bounds_x_min
        END IF
    END IF
    IF #cursor_y_steps THEN
        last_cur_y(p) = cur_y(p)
        cur_y(p) = cur_y(p) + #cursor_y_steps
        #cursor_moved = 1
        IF #cursor_y_steps > 0 THEN
            GOSUB keep_cur_in_bounds_y_max
        ELSE
            GOSUB keep_cur_in_bounds_y_min
        END IF
    END IF

    'boat handling
    IF current_form(p) <> FORM_CURSOR THEN
        'if change in x dim set facing accordingly (no change in x keeps the way it faces). with
        'FEATURE_EXACT_LAND_EDGE a turn is checked like a move (see BOAT_EDGE_FACING_LEFT): so not while it waits for a
        'check, nor toward a way that's blocked. tmp1 is the edge state (it's 0 without FEATURE_EXACT_LAND_EDGE)
        tmp1 = boat_edge_state(p)
        'IF DEBUG_SKIP AND DEBUG_SKIP_BOAT_TURN THEN
        '    'keep facing the same way (see const-game-misc.bas)
        'ELSEIF tmp1 AND BOAT_EDGE_WAIT THEN
        IF tmp1 AND BOAT_EDGE_WAIT THEN
            'keep facing the same way
        ELSEIF #cursor_dx < 0 THEN
            IF (tmp1 AND BOAT_EDGE_BLOCKED_LEFT) = 0 THEN
                mirror_x(p) = 1
            END IF
        ELSEIF #cursor_dx > 0 THEN
            IF (tmp1 AND BOAT_EDGE_BLOCKED_RIGHT) = 0 THEN
                mirror_x(p) = 0
            END IF
        END IF

        'if a boat, keep off the land! only needed when it moved a pixel, which (with the move points) is only every few
        'frames; the checks below of parked boats under it go with it, since they use its #cursor_backtab_overlaps
        IF #cursor_moved THEN
            GOSUB keep_boat_in_water
        END IF

        'handle active boat vs. parked boat collisions
        'logical case we care about:
            'if PT boat moves into opponent's parked fishing boat, parked fishing boat dies
            'all other "boats touching opponent's parked boat" scenarios mean nothing

        IF current_form(p) = FORM_PT_BOAT THEN
            'cursor_backtab_overlaps comes from keep_boat_in_water call above
            '
            '   #cursor_backtab_overlaps will look like:
            '       bit 0 (LSB): 1 if overlaps with land, else 0
            '       bit 1: 1 if overlaps with parked fishing boat belonging to opponent, else 0
            '       bit 2-9: if overlap with parked fishing boat, this is the backtab index of that boat; if no overlap then 00000000; if multiple collisiosn with parked fishing boats, an arbitrary one is chosen

            IF #cursor_moved THEN
            IF (#cursor_backtab_overlaps AND $0002) = $0002 THEN 'if collided with parked opposing fishing boat (I had $01FE and compared it to <> $0000 here before but I don't know why, which means 0000 0001 1111 1110)
                'boom
                'only one death animation a time. if already in progress, other card boats cannot die until finished! (original game's behavior)
                IF dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX THEN 'if death animation in progress already
                    dying_boat_backtab_index = (#cursor_backtab_overlaps / 4)
                    GOSUB play_sfx_sink
                END IF
            END IF
            END IF

            'if the current PT boat collided with a fishing boat sprite (as opposed to a parked fishing boat which is NOT a sprite)

            IF #col(p) AND bit_mask(other_sprite_index(p)) THEN
                IF other_current_form(p) = FORM_FISHING_BOAT THEN
                    'boom! so turn other sprite into dying fishing boat
                    other_current_form(p) = FORM_DYING_FISHING_BOAT
                    current_form(p XOR 1) = FORM_DYING_FISHING_BOAT
                    GOSUB play_sfx_sink
                END IF
            END IF
        ELSEIF current_form(p) = FORM_FISHING_BOAT THEN
            IF #col(p) AND bit_mask(other_sprite_index(p)) THEN 
                IF other_current_form(p) = FORM_PT_BOAT THEN 'need to check this way (fishing boat moving into PT boat) in addition to the above (PT boat moving into fishing boat) because this proc has a quick exit if disc not pressed; therefore if a fishing boat moves into a stationary PT boat, the above collision detection logic will miss it
                    current_form(p) = FORM_DYING_FISHING_BOAT
                    other_current_form(p XOR 1) = FORM_DYING_FISHING_BOAT
                    GOSUB play_sfx_sink
                END IF
            END IF
        END IF 
    END IF
END

'PROCEDURE keep_cur_in_bounds_x_min: used to validate that x position isn't less than its minimum possible (out of bounds) value.
'   if it IS out of bounds, adjusts it to minimum possible value, else it is not modified
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   none
'PARAMETERS:
'   cur_x: item-per-player array: is the x coordinate to validate/potentially adjust
'RETURNS:
'   cur_x: if within the minimum bounds in x dimension it remains the same, else it is set to minimum bounds in x dimension (for p index only)

keep_cur_in_bounds_x_min:   PROCEDURE
    IF cur_x(p) < X_MIN_BOUND THEN
        cur_x(p) = X_MIN_BOUND
    END IF
END

'PROCEDURE keep_cur_in_bounds_x_max: used to validate that x position isn't greater than its maximum possible (out of bounds) value.
'   if it IS out of bounds, adjusts it to maximum possible value, else it is not modified
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   none
'PARAMETERS:
'   cur_x: item-per-player array: is the x coordinate to validate/potentially adjust
'RETURNS:
'   cur_x: if within the maximum bounds in x dimension it remains the same, else it is set to maximum  bounds in x dimension (p index only)

keep_cur_in_bounds_x_max:   PROCEDURE
    IF cur_x(p) > X_MAX_BOUND THEN
    	cur_x(p) = X_MAX_BOUND
    END IF
END

'PROCEDURE keep_cur_in_bounds_y_min: used to validate that y position isn't less than its minimum possible (out of bounds) value.
'   if it IS out of bounds, adjusts it to minimum possible value, else it is not modified
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   none
'PARAMETERS:
'   cur_y: item-per-player array: is the x coordinate to validate/potentially adjust
'RETURNS:
'   cur_y: if within the minimum bounds in y dimension it remains the same, else it is set to minimum bounds in y dimension (p index only)

keep_cur_in_bounds_y_min:   PROCEDURE
    IF cur_y(p) < Y_MIN_BOUND THEN
    	cur_y(p) = Y_MIN_BOUND
    END IF
END

'PROCEDURE keep_cur_in_bounds_y_max: used to validate that y position isn't greater than its maximum possible (out of bounds) value.
'   if it IS out of bounds, adjusts it to maximum possible value, else it is not modified
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   none
'PARAMETERS:
'   cur_y (item-per-player array) is the y coordinate to validate/potentially adjust
'RETURNS:
'   cur_y: if within the maximum bounds in y dimension it remains the same, else it is set to maximum  bounds in y dimension (p index only)

keep_cur_in_bounds_y_max:   PROCEDURE
    IF cur_y(p) > Y_MAX_BOUND THEN 
        cur_y(p) = Y_MAX_BOUND
    END IF
END

''' 

'PROCEDURE keep_boat_in_water: used to validate that position is within the water, in other words not on land
'   if it IS on land, bumps x, y position back 
'PRECONDITIONS:
'   p is set
'POSTCONDITIONS:
'   none
'PARAMETERS:
'   cur_x (item-per-player array) is the x coordinate to validate/potentially adjust, represents upper left of boat sprite's card
'   cur_y (item-per-player array) is the y coordinate to validate/potentially adjust, represents upper left of boat sprite's card
'   last_cur_x (item-per-player array) is the previous x coordinate to fall back to if validation fails
'   last_cur_y (item-per-player array) is the previous y coordinate to fall back to if validation fails
'RETURNS:
'   cur_x: if cur_x not on land in x dimension it remains the same, else it is adjusted by one pixel 
'   cur_y: same as above but for y (p index)
'   #cursor_backtab_overlaps: 
'       bit 0 (LSB): 1 if overlaps with land, else 0
'       bit 1: 1 if overlaps with parked fishing boat belonging to opponent, else 0
'       bit 2-9: if overlap with parked fishing boat, this is the backtab index of that boat; if no overlap then 00000000; if multiple collisiosn with parked fishing boats, an arbitrary one is chosen

keep_boat_in_water:   PROCEDURE
    'remember (cur_x, cur_y) is the upper-left corner of the sprite controlled by the player
    'check if it overlaps with a map tile 

    IF #feature_flags AND FEATURE_EXACT_LAND_EDGE THEN 'check_boat_land_edge does it, by the land's pixels
        'so it's only needed for the PT boat vs. parked fishing boats check in move_cursor (it takes a while)
        IF current_form(p) = FORM_PT_BOAT THEN
            GOSUB get_cursor_backtab_overlaps
        END IF
        RETURN
    END IF

    GOSUB get_cursor_backtab_overlaps 'also for the PT boat vs. parked fishing boats check in move_cursor

    IF (#cursor_backtab_overlaps AND $0001) = $0001 THEN 'LSB "on" means colliding with land
        'bump back 
        cur_x(p) = last_cur_x(p)
        cur_y(p) = last_cur_y(p)
    END IF
END

'PROCEDURE check_boat_land_edge: for FEATURE_EXACT_LAND_EDGE: keeps a player's boat off the land by the land's actual
'   pixels, using the STIC's collision detection, instead of by squares (see keep_boat_in_water). the STIC only says
'   what a sprite touched once it's been drawn there, so after a boat moves it waits until the frame with its new
'   position has been drawn (BOAT_EDGE_LAG_TURNS), without moving again; then, if the boat touched something drawn in
'   the background and one of its corners is on a land square (so a parked boat or the like doesn't count), it goes back
'   to where it was, and doesn't try moving that way again until it has moved some other way
'PRECONDITIONS:
'   p is set, and player p is a boat (game_loop only calls this for one); #col(p) has been captured this frame
'RETURNS:
'   boat_edge_state(p); cur_x(p), cur_y(p), last_cur_x(p), last_cur_y(p) if the boat goes back, or its move is kept
check_boat_land_edge:   PROCEDURE
    IF (#feature_flags AND FEATURE_EXACT_LAND_EDGE) = 0 THEN
        RETURN
    END IF

    'tmp1 is the frames left to wait
    tmp1 = boat_edge_state(p) AND BOAT_EDGE_WAIT
    IF tmp1 = 0 THEN
        'if it moved or turned around last turn, wait to see where it is now (separate IFs, since OR doesn't
        'short-circuit). tmp1 is which way it faced when last clear (see BOAT_EDGE_FACING_LEFT)
        tmp1 = 0
        IF boat_edge_state(p) AND BOAT_EDGE_FACING_LEFT THEN
            tmp1 = 1
        END IF
        IF cur_x(p) <> last_cur_x(p) THEN
            boat_edge_state(p) = boat_edge_state(p) OR BOAT_EDGE_LAG_TURNS
        ELSEIF cur_y(p) <> last_cur_y(p) THEN
            boat_edge_state(p) = boat_edge_state(p) OR BOAT_EDGE_LAG_TURNS
        ELSEIF mirror_x(p) <> tmp1 THEN
            boat_edge_state(p) = boat_edge_state(p) OR BOAT_EDGE_LAG_TURNS
        END IF
        RETURN
    END IF

    tmp1 = tmp1 - 1
    boat_edge_state(p) = (boat_edge_state(p) AND (NOT BOAT_EDGE_WAIT)) OR tmp1
    IF tmp1 > 0 THEN
        RETURN
    END IF

    'the frame with its new position has been drawn
    IF #col(p) AND COL_HIT_BACKGROUND THEN
        GOSUB get_cursor_backtab_overlaps
        IF #cursor_backtab_overlaps AND $0001 THEN 'it touched land: go back, and don't try that way again for now
            'a diagonal move: try just one part of it, then the other (see BOAT_EDGE_TRYING_PART). each try waits a
            'turn longer than a move does, since it's set here, a turn before a move would be noticed
            tmp1 = boat_edge_state(p)
            IF tmp1 AND BOAT_EDGE_TRYING_PART THEN
                IF tmp1 AND (BOAT_EDGE_BLOCKED_DOWN OR BOAT_EDGE_BLOCKED_UP) THEN
                    'the sideways part touched land too: try the up or down part instead. tmp1 becomes which way the
                    'sideways part went
                    IF tmp1 AND BOAT_EDGE_BLOCKED_DOWN THEN
                        cur_y(p) = last_cur_y(p) + 1
                    ELSE
                        cur_y(p) = last_cur_y(p) - 1
                    END IF
                    IF cur_x(p) > last_cur_x(p) THEN
                        tmp1 = (tmp1 AND BOAT_EDGE_FACING_LEFT) OR BOAT_EDGE_BLOCKED_RIGHT
                    ELSE
                        tmp1 = (tmp1 AND BOAT_EDGE_FACING_LEFT) OR BOAT_EDGE_BLOCKED_LEFT
                    END IF
                    cur_x(p) = last_cur_x(p)
                    boat_edge_state(p) = tmp1 OR BOAT_EDGE_TRYING_PART OR (BOAT_EDGE_LAG_TURNS + 1)
                    RETURN
                END IF
                'the up or down part touched land too: both ways are blocked (below). the sideways part's way is
                'kept from tmp1, and the up or down part's is worked out below, from where it is
                tmp1 = tmp1 AND (BOAT_EDGE_FACING_LEFT OR BOAT_EDGE_BLOCKED_RIGHT OR BOAT_EDGE_BLOCKED_LEFT)
            ELSE
                IF cur_x(p) <> last_cur_x(p) THEN
                    IF cur_y(p) <> last_cur_y(p) THEN
                        'try just the sideways part: up or down back, and which way it went kept, to try next
                        IF cur_y(p) > last_cur_y(p) THEN
                            tmp1 = (tmp1 AND BOAT_EDGE_FACING_LEFT) OR BOAT_EDGE_BLOCKED_DOWN
                        ELSE
                            tmp1 = (tmp1 AND BOAT_EDGE_FACING_LEFT) OR BOAT_EDGE_BLOCKED_UP
                        END IF
                        cur_y(p) = last_cur_y(p)
                        boat_edge_state(p) = tmp1 OR BOAT_EDGE_TRYING_PART OR (BOAT_EDGE_LAG_TURNS + 1)
                        RETURN
                    END IF
                END IF
                tmp1 = tmp1 AND BOAT_EDGE_FACING_LEFT
            END IF

            'tmp1 gets the way it moved (or turned) too; it has which way it faced when last clear, which it faces again
            IF cur_x(p) > last_cur_x(p) THEN
                tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_RIGHT
            ELSEIF cur_x(p) < last_cur_x(p) THEN
                tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_LEFT
            ELSEIF mirror_x(p) THEN 'it turned to face left, without moving sideways
                IF (tmp1 AND BOAT_EDGE_FACING_LEFT) = 0 THEN
                    tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_LEFT
                END IF
            ELSE 'or to face right
                IF tmp1 AND BOAT_EDGE_FACING_LEFT THEN
                    tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_RIGHT
                END IF
            END IF
            IF cur_y(p) > last_cur_y(p) THEN
                tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_DOWN
            ELSEIF cur_y(p) < last_cur_y(p) THEN
                tmp1 = tmp1 OR BOAT_EDGE_BLOCKED_UP
            END IF
            boat_edge_state(p) = tmp1
            cur_x(p) = last_cur_x(p)
            cur_y(p) = last_cur_y(p)
            IF tmp1 AND BOAT_EDGE_FACING_LEFT THEN
                mirror_x(p) = 1
            ELSE
                mirror_x(p) = 0
            END IF
            RETURN
        END IF
    END IF

    'the move stands: it's clear to move any way again, and this is where and which way it faces when clear
    boat_edge_state(p) = mirror_x(p) * BOAT_EDGE_FACING_LEFT
    last_cur_x(p) = cur_x(p)
    last_cur_y(p) = cur_y(p)
END
