'code pertaining to display bar; showing money, socre, etc.

'PRECONDITIONS:
    'p is set
get_should_show_vars:    PROCEDURE
    GOSUB get_should_show_population
    GOSUB get_should_show_score
    GOSUB get_should_show_last_turns_score
END

'PROCEDURE show_status_number: shows a player's number on the status bar (4 digits, spaces on the left), in their color.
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
        PRINT AT screen_status_pos_begin(p) COLOR player_color(p),<.4>#status_number
        RETURN
    END IF

    'right to left; tmp1 is the square, tmp2 is the digit
    FOR i = 0 TO 3
        tmp1 = screen_status_pos_begin(p) + 3 - i
        IF i > 0 AND #status_number = 0 THEN 'spaces on the left, like PRINT <.4>
            #backtab(tmp1) = 0
        ELSE
            tmp2 = #status_number % 10
            #backtab(tmp1) = CARD_BASELINE + $1000 + player_color_low_bits(p) + (CARD_NUM_DIGITS + tmp2) * CARD_MULT
        END IF
        #status_number = #status_number / 10
    NEXT i
END

show_money:  PROCEDURE
    #status_number = #money(p)
    GOSUB show_status_number
END

show_score:  PROCEDURE
    #status_number = #score(p)
    GOSUB show_status_number
END

show_population: PROCEDURE
    #status_number = #population(p)
    GOSUB show_status_number
END

show_last_turns_score:  PROCEDURE
    #status_number = #last_turns_score(p)
    GOSUB show_status_number
END
    
update_status_bar:  PROCEDURE
    FOR p = 0 to (N_PLAYERS-1)
        other_p = p XOR 1
        GOSUB get_should_show_vars

        IF should_show_population(p) THEN
            GOSUB show_population
        ELSEIF should_show_score(p) THEN
            GOSUB show_score
        ELSEIF should_show_last_turns_score(p) THEN
            GOSUB show_last_turns_score
        ELSE
            GOSUB show_money
        END IF
    NEXT p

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
