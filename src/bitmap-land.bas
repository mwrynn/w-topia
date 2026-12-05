'land_bitmaps: one bitmap for each land kind, in the order of the land kind constants (XX first; see map.bas). a map
'loads just the ones it uses (see load_map)
land_bitmaps:
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"

    'north peninsula
    BITMAP "........"
    BITMAP "........"
    BITMAP "..XXX..."
    BITMAP ".XXXXX.."
    BITMAP "...XXXXX"
    BITMAP "..XXXX.X"
    BITMAP ".XXXXX.X"
    BITMAP "XXXXXX.."

    'northeast edge
    BITMAP "X.XX...."
    BITMAP "XXXXX..."
    BITMAP "XXXX..X."
    BITMAP "XXXXXXX."
    BITMAP "XXXXXX.."
    BITMAP "XXXXX..."
    BITMAP "XXXXXX.."
    BITMAP "XXXXXXX."

    'east edge
    BITMAP "........"
    BITMAP "X......."
    BITMAP "XXXX...."
    BITMAP "XXXXXX.."
    BITMAP "XXXXXXXX"
    BITMAP "XX.XXXX."
    BITMAP "X...XX.."
    BITMAP "........"

    'west edge
    BITMAP "....XXXX"
    BITMAP "...XXXXX"
    BITMAP "...XXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "..XXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "XXXX.XX."

    'southwest corner
    BITMAP "XXXXXXXX"
    BITMAP "X.XXXXXX"
    BITMAP "X.XXXXXX"
    BITMAP "..XXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXX.X"
    BITMAP ".X..XX.."
    
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XX..XXXX"
    BITMAP "XX...XXX"
    BITMAP "X.....XX"

    'northwest corner
    BITMAP ".....XXX"
    BITMAP "....XXXX"
    BITMAP "..XXXXXX"
    BITMAP "...XXXXX"
    BITMAP "..XXXXXX"
    BITMAP "...XXXXX"
    BITMAP "..XXXXXX"
    BITMAP ".XXXXXXX"

    'south peninsula
    BITMAP ".XXXX..."
    BITMAP "..XXXX.."
    BITMAP "..XXXX.."
    BITMAP "...XXX.."
    BITMAP "....X..."
    BITMAP "....X..."
    BITMAP "....XX.."
    BITMAP "........"

    'southeast corner
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXX."
    BITMAP "XXXXX..."
    BITMAP "XXXXXX.."
    BITMAP "XXXXXX.."
    BITMAP "XXXXXX.."
    BITMAP "X.XXX..."
    BITMAP "........"

    'west cove
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "..XXXXXX"
    BITMAP "..XXXXXX"
    BITMAP "...XXXXX"
    BITMAP "..XXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"

    'west edge
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "..XXXXXX"
    BITMAP "..XXXXXX"
    BITMAP "...XXXXX"
    BITMAP "..XXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"

    'east edge
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXX.X"
    BITMAP "XXXXXX.."
    BITMAP "XXXXXXX."
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXX."

    'north edge 1
    BITMAP "XX....X."
    BITMAP "XXX..XXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"

    'north edge 2 (its bottom row is solid: there's always land below a north edge, and a gap there showed as a dot of sea inside the island)
    BITMAP ".XXXX..X"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"

    'north edge 3
    BITMAP ".X..XX.X"
    BITMAP "XX.XXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XX...XXX"
    BITMAP "...XXXXX"

    'south edge
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XX..XXXX"
    BITMAP "XX...XXX"
    BITMAP "X.....XX"

    'west tip (land to the east only)
    BITMAP "........"
    BITMAP "......XX"
    BITMAP "...XXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "..XXXXXX"
    BITMAP "....XXXX"
    BITMAP "......X."

    'north-south neck (land to the north and south only)
    BITMAP "XXXXXXX."
    BITMAP ".XXXXX.."
    BITMAP "..XXXXX."
    BITMAP "..XXXX.."
    BITMAP "...XXXX."
    BITMAP "..XXXXX."
    BITMAP ".XXXXXX."
    BITMAP "XXXXXXXX"

    'southwest corner (land to the north and east only)
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "..XXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "...XXXXX"
    BITMAP "....XXXX"
    BITMAP "..X...XX"

    'islet 1 (no land around it)
    BITMAP "..XXX..."
    BITMAP ".XXXXXX."
    BITMAP "XXXXXXX."
    BITMAP "XXXXXXXX"
    BITMAP ".XXXXXXX"
    BITMAP "XXXXXXX."
    BITMAP ".XXXXX.."
    BITMAP "...XX..."

    'islet 2 (no land around it)
    BITMAP "...XX.X."
    BITMAP ".XXXXXX."
    BITMAP ".XXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXX."
    BITMAP ".XXXXXXX"
    BITMAP "..XXXXX."
    BITMAP "..X....."

    'south edge 2 (land to the north, west and east)
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXX.XX"
    BITMAP ".XXX...X"
    BITMAP "..X....."
