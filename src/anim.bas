update_anim_global: PROCEDURE
    'handle dying boat animation
    IF dying_boat_backtab_index <> BACKTAB_OUT_OF_BOUNDS_INDEX THEN
        IF backtab_anim_frame = 0 THEN
            #backtab(dying_boat_backtab_index) = #backtab(dying_boat_backtab_index) AND #NEGATE_CARDNUM_BITS OR (CARD_BASELINE + CARD_NUM_DESTROY_FISHING_BOAT_ANIM * CARD_MULT)
        END IF

        backtab_anim_frame_timer = backtab_anim_frame_timer + 1

        IF backtab_anim_frame_timer = DESTROY_FISHING_BOAT_ANIM_FRAMES_PER_STEP THEN
            backtab_anim_frame_timer = 0
            backtab_anim_frame = backtab_anim_frame + 1

            IF backtab_anim_frame > DESTROY_FISHING_BOAT_ANIM_FINAL_INDEX THEN 'done dying
                backtab_anim_frame = 0
                backtab_anim_frame_timer = 0
                'empty out
                '#backtab(dying_boat_backtab_index) = #backtab(dying_boat_backtab_index) AND #NEGATE_CARDNUM_BITS OR (CARD_BASELINE + OO)
                #backtab(dying_boat_backtab_index) = #backtab(dying_boat_backtab_index) AND #COLOR_STACK_BG_SHIFT 'water, keeping the background bit (see set_boat)
                dying_boat_backtab_index = BACKTAB_OUT_OF_BOUNDS_INDEX
            ELSE
                #backtab(dying_boat_backtab_index) = #backtab(dying_boat_backtab_index) AND #NEGATE_CARDNUM_BITS OR (CARD_BASELINE + (CARD_NUM_DESTROY_FISHING_BOAT_ANIM + backtab_anim_frame) * CARD_MULT)
            END IF
        END IF
    END IF

    'handle destroyed building animations (see destroy-building-anim.bas)
    GOSUB update_destroy_building_anims
END

' update player-specific animations
' PRECONDITIONS:
    'p is set
update_anim_player: PROCEDURE
    'case of player's active fishing boat dying
    IF current_form(p) = FORM_DYING_FISHING_BOAT THEN

        IF anim_frame(p) = 0 THEN 'hacky case for first death frame
            #cur_f(p) = (#cur_f(p) AND #NEGATE_CARDNUM_BITS) OR ((CARD_NUM_DESTROY_FISHING_BOAT_ANIM + anim_frame(p)) * CARD_MULT) 'keeps the color, including bit 12 for colors 8-15
        END IF

        anim_frame_timer(p) = anim_frame_timer(p) + 1

        IF anim_frame_timer(p) = DESTROY_FISHING_BOAT_ANIM_FRAMES_PER_STEP THEN
            anim_frame_timer(p) = 0
            anim_frame(p) = anim_frame(p) + 1

            IF anim_frame(p) > DESTROY_FISHING_BOAT_ANIM_FINAL_INDEX THEN 'done dying
                current_form(p) = FORM_CURSOR
                other_current_form(p XOR 1) = FORM_CURSOR
                boat_edge_state(p) = 0 'the cursor isn't waiting or blocked (see check_boat_land_edge)
                anim_frame(p) = 0
                anim_frame_timer(p) = 0
                #cur_f(p) = (#cur_f(p) AND #NEGATE_CARDNUM_BITS) OR (CARD_NUM_CURSOR * CARD_MULT) 'keeps the color, including bit 12 for colors 8-15
            ELSE
                #cur_f(p) = (#cur_f(p) AND #NEGATE_CARDNUM_BITS) OR ((CARD_NUM_DESTROY_FISHING_BOAT_ANIM + anim_frame(p)) * CARD_MULT) 'keeps the color, including bit 12 for colors 8-15
            END IF
        END IF
    END IF
END