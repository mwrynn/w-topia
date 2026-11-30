'********************************************
'*                 title.bas                *
'********************************************
'*                                          *
'*  title screen shown before the game      *
'*  starts; modeled after the original      *
'*  game's (EXEC) title screen              *
'*                                          *
'********************************************

'screen positions (row*20 + col) for each line of the title screen
CONST TITLE_POS_PRESENTER = 62 'row 3, col 2  "Mark W presents"
CONST TITLE_POS_GAME_NAME = 126 'row 6, col 6  "W-TOPIA"
CONST TITLE_POS_REMAKE    = 203 'row 10, col 3 "a 2026 remake"

'colored bars along the top, like the original; left 4 use card 165, right 4 use card 164
CONST TITLE_COLOR_BAR_ROW_POS = 20 'row 1

'PROCEDURE title_screen: shows the title screen and waits for the player to press anything to continue
'PRECONDITIONS:
'   none
'PARAMETERS:
'   none
'RETURNS:
'   nothing
'NOTES:
'   init must be called afterward, since it does the CLS and MODE for the game screen
title_screen:   PROCEDURE
    CLS
    MODE 0, BROWN, BROWN, BROWN, BROWN
    WAIT

    PRINT AT TITLE_POS_PRESENTER COLOR WHITE, "Mark W presents"
    PRINT AT TITLE_POS_GAME_NAME COLOR WHITE, "W-TOPIA"
    PRINT AT TITLE_POS_REMAKE COLOR WHITE, "a 2026 remake"

    'colored bars along the top
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 2 COLOR WHITE, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 4 COLOR YELLOW, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 6 COLOR GREEN, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 8 COLOR DARK_GREEN, "\165"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 11 COLOR TAN, "\164"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 13 COLOR RED, "\164"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 15 COLOR BLUE, "\164"
    PRINT AT TITLE_COLOR_BAR_ROW_POS + 17 COLOR BLACK, "\164"

    'wait for any input on either controller
    DO
        WAIT
    LOOP WHILE CONT = 0

    'wait for release so that the press doesn't carry over into the game
    DO
        WAIT
    LOOP WHILE CONT <> 0
END
