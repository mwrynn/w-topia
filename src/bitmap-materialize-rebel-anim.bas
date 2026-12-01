'**********************************************
'*      bitmap-materialize-rebel-anim.bas     *
'**********************************************
'*                                            *
'*  a rebel materializing: a little man rises *
'*  up from a small cluster of pixels at the  *
'*  bottom of the square. after the last      *
'*  frame comes the rebel's own card (see     *
'*  bitmap-build.bas). in black, like the     *
'*  rebel (see destroy-building-anim.bas)     *
'*                                            *
'**********************************************

materialize_rebel_anim_bitmaps:
    'frame 1
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "...XX..."
    BITMAP "..XXXX.."

    'frame 2
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "...XX..."
    BITMAP "..XXXX.."
    BITMAP "..XXX..."
    BITMAP "..X.X..."

    'frame 3
    BITMAP "........"
    BITMAP "........"
    BITMAP "....XX.."
    BITMAP "...XXX.."
    BITMAP "..XXXX.."
    BITMAP "..XX...."
    BITMAP "..X.X..."
    BITMAP "..X....."

    'frame 4
    BITMAP "....XX.."
    BITMAP "....XX.."
    BITMAP "...X...."
    BITMAP "..XXXX.."
    BITMAP ".XX..X.."
    BITMAP ".XX.X..."
    BITMAP "..X....."
    BITMAP "..X....."

CONST MATERIALIZE_REBEL_ANIM_N_FRAMES = 4
