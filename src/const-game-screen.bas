'*************************************************
'*             const-game-screen.bas             *
'*************************************************
'*                                               *
'* constants related to special screen locations *
'* for this game (not inherent console consts)   *
'*                                               *
'*************************************************

screen_status_pos_begin: 'screen position of each player's number on the status bar (SCREEN_STATUS_NUMBER_DIGITS wide), indexed by player index
	DATA 220,234

CONST SCREEN_STATUS_NUMBER_DIGITS = 5 'each player's number (player 1's in columns 0-4, player 2's in 14-18): up to 65535, so a long game's score fits
CONST SCREEN_STATUS_POS_TURNS_LEFT = 226
CONST SCREEN_STATUS_POS_TIME_LEFT = 230
CONST SCREEN_STATUS_POS_END_TURN_LABEL = 225 'SCORES or TOTALS at the end of a turn (see end_turn), over the turns and time left
CONST SCREEN_POS_FINAL_SCORE = 204 'FINAL  SCORE at the end of the game (see end_game): the original's $2CC, row 10, column 4
CONST SCREEN_FINAL_SCORE_LEN = 12
CONST SCREEN_POS_WINNER = 183 'PLAYER 1 WINS, PLAYER 2 WINS or TIE GAME, above FINAL  SCORE, when SCORE TO WIN ends the game (row 9, column 3)
CONST SCREEN_TEXT_BG_LEFT = 2 'text on the map keeps the background bits of SCREEN_TEXT_BG_LEN squares from this many to its left (see save_text_bg)
CONST SCREEN_TEXT_BG_LEN = 16 'columns 2-17: every square the end-of-game text is on (16 bits fit in #status_number)
'(the players' numbers are 5 digits now, over columns 4 and 18: move these if DEBUG_PERF is used again)
' CONST SCREEN_DEBUG_PERF_POS_WORST = 224 'with DEBUG_PERF on (see debug.bas): 1 digit, between player 1's number and the turns left
' CONST SCREEN_DEBUG_PERF_POS_PASSES = 238 'same: 2 digits, right of player 2's number
CONST X_MAX_BOUND = 160
CONST X_MIN_BOUND = 8
CONST Y_MAX_BOUND = 96 '96 pixels with 8 for status bar
CONST Y_MIN_BOUND = 8


'the maps (see map_cards in map.bas): each is the whole screen, status bar row included
CONST N_MAPS = 5
CONST MAP_NUMBER_TITLE = N_MAPS 'the title screen's island is drawn like a map, after the ones to play
CONST MAP_COLS = 20
CONST MAP_ROWS = 12
CONST MAP_N_CARDS = 240 'MAP_COLS * MAP_ROWS
