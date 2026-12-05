'********************************************
'*             bitmap-sea.bas               *
'********************************************
'*                                          *
'*  bitmaps for the schools of fish and     *
'*  the pirates (see sea.bas), from the     *
'*  original game (MOB pictures $0B-$0F)    *
'*                                          *
'********************************************

'sea_bitmaps: the 4 frames of a school of fish, then the pirate ship; loaded at CARD_NUM_FISH (see init)
sea_bitmaps:
    'fish frame 0
    BITMAP "...X...."
    BITMAP ".X..X.X."
    BITMAP "..X..X.."
    BITMAP "XX..X..X"
    BITMAP "..X...X."
    BITMAP "..X.X..."
    BITMAP ".X...X.."
    BITMAP "...XX..."

    'fish frame 1
    BITMAP "....X..."
    BITMAP "..X..XX."
    BITMAP ".X.X...."
    BITMAP ".XX.X.X."
    BITMAP "X......X"
    BITMAP "..X.XX.."
    BITMAP "...X...."
    BITMAP "..X..X.."

    'fish frame 2
    BITMAP "...X...."
    BITMAP "...X.X.."
    BITMAP ".X....XX"
    BITMAP "..X.X..."
    BITMAP "X..X.X.X"
    BITMAP "X.X.X.X."
    BITMAP ".X.X..X."
    BITMAP "....X..."

    'fish frame 3
    BITMAP "..X.X..."
    BITMAP "...X..X."
    BITMAP ".XX.X.X."
    BITMAP "X....X.X"
    BITMAP "..X.X..X"
    BITMAP "X..X..X."
    BITMAP "..X..X.."
    BITMAP "...X...."

    'pirate ship
    BITMAP "..XX...."
    BITMAP "...X...."
    BITMAP ".X.X.XX."
    BITMAP ".X.X.X.X"
    BITMAP ".X.X.XX."
    BITMAP ".X.X.X.."
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXX."
