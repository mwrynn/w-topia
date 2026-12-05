'**********************************************
'*                 debug.bas                  *
'**********************************************
'*                                            *
'*  tools for finding out where the game's    *
'*  time goes; all off unless turned on in    *
'*  const-game-misc.bas (DEBUG_PERF,          *
'*  DEBUG_SKIP)                               *
'*                                            *
'**********************************************

'with DEBUG_PERF on, the status bar shows, in white, once a second:
'   at SCREEN_DEBUG_PERF_POS_PASSES: how many passes of game_loop ran in the last second. a pass that does all its work
'       within a frame takes exactly 1 frame (its WAIT waits for the next one), so 60 (50 on PAL) means the game keeps up;
'       30 means it's running at half speed, and so on
'   at SCREEN_DEBUG_PERF_POS_WORST: the most frames any one of those passes took (9 means 9 or more). 1 is a pass that
'       fit in its frame; 2 is one that ran long and missed a frame
'for where the time goes within a pass, use jzIntv's profiler instead (see profile-wtopia.sh, in the folder the game is
'built in). an earlier version here also showed each pass's time to spare, by waiting in a loop of its own instead of
'WAIT; that broke the keypad, since IntyBASIC's WAIT is also where it reads the keypad (see _wait in the .asm)
'the end of a turn stops the game for its sounds, so the second it happens in shows a big worst pass; that's expected

'PROCEDURE init_debug_perf: starts the counts; called by init
'PRECONDITIONS:
'   none
'RETURNS:
'   the debug_perf_* variables
init_debug_perf:    PROCEDURE
    DIM debug_perf_pass_frame 'the low byte of FRAME when the last pass of game_loop started
    DIM debug_perf_second_frame 'the low byte of FRAME when the current second of counting started
    DIM debug_perf_passes 'passes of game_loop so far this second
    DIM debug_perf_worst 'the most frames one pass has taken so far this second

    debug_perf_pass_frame = FRAME
    debug_perf_second_frame = FRAME
    debug_perf_passes = 0
    debug_perf_worst = 0
END

'PROCEDURE update_debug_perf: called at the start of each pass of game_loop when DEBUG_PERF is on: counts the pass and
'   how long the last one took, and once a second shows the counts (see the top of this file) and starts over
'PRECONDITIONS:
'   init_debug_perf has been called
'RETURNS:
'   the debug_perf_* variables; #backtab at SCREEN_DEBUG_PERF_POS_PASSES and SCREEN_DEBUG_PERF_POS_WORST once a second
update_debug_perf:  PROCEDURE
    'tmp1 is how many frames the last pass took. the variables only keep FRAME's low byte, and the difference is taken
    'the same way (AND $FF), so it still works when FRAME's low byte wraps around
    tmp1 = (FRAME - debug_perf_pass_frame) AND $FF
    debug_perf_pass_frame = FRAME
    IF tmp1 > debug_perf_worst THEN
        debug_perf_worst = tmp1
    END IF
    debug_perf_passes = debug_perf_passes + 1

    'tmp1 is the number of frames in a second
    IF NTSC THEN
        tmp1 = NTSC_FRAMES_PER_SEC
    ELSE
        tmp1 = PAL_FRAMES_PER_SEC
    END IF

    'tmp2 is how many frames this second of counting has gone so far
    tmp2 = (FRAME - debug_perf_second_frame) AND $FF
    IF tmp2 >= tmp1 THEN
        IF debug_perf_worst > 9 THEN 'one digit
            debug_perf_worst = 9
        END IF
        PRINT AT SCREEN_DEBUG_PERF_POS_PASSES COLOR WHITE,<2>debug_perf_passes
        PRINT AT SCREEN_DEBUG_PERF_POS_WORST COLOR WHITE,<1>debug_perf_worst
        debug_perf_second_frame = FRAME
        debug_perf_passes = 0
        debug_perf_worst = 0
    END IF
END
