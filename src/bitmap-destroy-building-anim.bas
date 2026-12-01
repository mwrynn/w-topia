'**********************************************
'*      bitmap-destroy-building-anim.bas      *
'**********************************************
'*                                            *
'*  destruction animation: a destroyed        *
'*  building (or crop, rebel, or title        *
'*  letter) crumbles: scattered pixels fall   *
'*  to the bottom of the square into a pile   *
'*  shown in the building's square, in its    *
'*  color (see destroy-building-anim.bas)     *
'*                                            *
'**********************************************

destroy_building_anim_bitmaps:
    'frame 1
    BITMAP "..X..X.."
    BITMAP ".X..X..."
    BITMAP "...X..X."
    BITMAP ".X..X..."
    BITMAP "..X..X.."
    BITMAP "...XX..."
    BITMAP "........"
    BITMAP "........"

    'frame 2
    BITMAP "........"
    BITMAP "..X..X.."
    BITMAP ".X..X..."
    BITMAP "...X..X."
    BITMAP ".X..X..."
    BITMAP "..X..X.."
    BITMAP "...XX..."
    BITMAP "........"

    'frame 3
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "..X..X.."
    BITMAP ".X..X..."
    BITMAP "...X..X."
    BITMAP ".X..X..."
    BITMAP "..XXXX.."

    'frame 4
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "..X..X.."
    BITMAP ".X..X..."
    BITMAP "...XX.X."
    BITMAP ".XXXXX.."

    'frame 5
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "..X..X.."
    BITMAP ".X.XXX.."
    BITMAP ".XXXXXX."

    'frame 6
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "........"
    BITMAP "...XX..."
    BITMAP "..XXXX.."
    BITMAP ".XXXXXX."

CONST DESTROY_BUILDING_ANIM_N_FRAMES = 6
