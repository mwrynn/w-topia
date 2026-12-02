'******************************************
'*          const-game-player.bas         *
'******************************************
'*                                        *
'* Constants pertaining to players'       *
'* cursors, money, population, other data *
'*                                        *
'******************************************

cur_starting_x: 'pixel index for starting location (x coord), indexed by player index
	DATA 20,100

cur_starting_y: 'pixel index for starting location (y coord), indexed by player index
	DATA 20,20

player_default_color: 'can be changed on the options screen (see options.bas)
    DATA DARK_GREEN, RED

CONST STARTING_MONEY = 500 'in original game this is 100
CONST STARTING_POPULATION = 1000 'in original game this is 1000 (I think; should verify)

'how many "move points" trigger the cursor or a boat to move a pixel; higher is slower. these are the defaults for
'cursor_move_threshold and boat_move_threshold, which can be changed on the options screen (see options.bas)
CONST DEFAULT_CURSOR_MOVE_THRESHOLD = 7
CONST DEFAULT_BOAT_MOVE_THRESHOLD = 7
CONST MOVE_THRESHOLD_MIN = 1
CONST MOVE_THRESHOLD_MAX = 16

CONST FORM_CURSOR = 0
CONST FORM_PT_BOAT = 1
CONST FORM_FISHING_BOAT = 2
CONST FORM_DYING_PT_BOAT = 3
CONST FORM_DYING_FISHING_BOAT = 4