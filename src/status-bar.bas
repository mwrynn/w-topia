'code pertaining to display bar; showing money, socre, etc.

'PROCEDURE show_status_number: shows a player's number on the status bar (5 digits, up to 65535, spaces on the left), in their color.
'   only redraws it if it's not the number already shown (PRINT is expensive). for colors 8-15 the digits are the GRAM
'   copies (see bitmap-digits.bas), written straight into #backtab: GROM cards can't use colors 8-15 in color stack mode,
'   and PRINTing first then changing the cards made the number flash, since the screen is drawn while the game runs
'PRECONDITIONS:
'   p is set
'PARAMETERS:
'   #status_number: the number (changed by this procedure)
'RETURNS:
'   nothing
'MODIFIES:
'   #backtab at the player's number; #last_status_number(p)
show_status_number: PROCEDURE
    IF #status_number = #last_status_number(p) THEN
        RETURN
    END IF
    #last_status_number(p) = #status_number

    IF player_color_high_bit(p) = 0 THEN 'colors 0-7 work with the GROM digits
        PRINT AT screen_status_pos_begin(p) COLOR player_color(p),<.5>#status_number
        RETURN
    END IF

    'right to left; tmp1 is the square, tmp2 is the digit
    FOR i = 0 TO (SCREEN_STATUS_NUMBER_DIGITS - 1)
        tmp1 = screen_status_pos_begin(p) + SCREEN_STATUS_NUMBER_DIGITS - 1 - i
        IF i > 0 AND #status_number = 0 THEN 'spaces on the left, like PRINT <.5>
            #backtab(tmp1) = 0
        ELSE
            tmp2 = #status_number % 10
            #backtab(tmp1) = CARD_BASELINE + $1000 + player_color_low_bits(p) + (CARD_NUM_DIGITS + tmp2) * CARD_MULT
        END IF
        #status_number = #status_number / 10
    NEXT i
END

show_score:  PROCEDURE
    #status_number = #score(p)
    GOSUB show_status_number
END

show_last_turns_score:  PROCEDURE
    #status_number = #last_turns_score(p) AND $FF 'the high byte is the turn's score before it (see score_turn)
    GOSUB show_status_number
END
    
'PROCEDURE update_status_bar: called once per frame: the number of the player whose turn it is (by the side buttons
'   they hold: population, score, last turn's score, or money if none; see PLAYER_TURN_PASSES), the turns left and the
'   time left, each redrawn only when it changed. the checks are kept cheap (one IF chain, and a GOSUB only to
'   redraw), since they run every frame
'PRECONDITIONS:
'   player_turn is set
'RETURNS:
'   the status bar on screen; #last_status_number, last_turns_left, last_seconds_left; p is player_turn
update_status_bar:  PROCEDURE
    p = player_turn
    IF absent_player <> p THEN 'solo play: an absent player's number stays blank (see absent_player)
        IF side_button_state(p) = SIDE_BUTTON_LEFT_BOTTOM THEN
            #status_number = #population(p)
        ELSEIF side_button_state(p) = SIDE_BUTTON_TOP THEN
            #status_number = #score(p)
        ELSEIF side_button_state(p) = SIDE_BUTTON_RIGHT_BOTTOM THEN
            #status_number = #last_turns_score(p) AND $FF 'the high byte is the turn's score before it (see score_turn)
        ELSE
            #status_number = #money(p)
        END IF
        IF #status_number <> #last_status_number(p) THEN '(show_status_number checks this too, but this saves the GOSUB)
            GOSUB show_status_number
        END IF
    END IF

    'show turns left, spaces on the left (support 3 digits)
    IF turns_left <> last_turns_left THEN
        PRINT AT SCREEN_STATUS_POS_TURNS_LEFT COLOR YELLOW,<.3>turns_left
        last_turns_left = turns_left
    END IF

    'show time left (seconds), spaces on the left (support 3 digits)
    IF seconds_left <> last_seconds_left THEN 'optimization - only print if seconds_left changed, PRINT is expensive
        PRINT AT SCREEN_STATUS_POS_TIME_LEFT COLOR YELLOW,<.3>seconds_left
        last_seconds_left = seconds_left
    END IF
END
