'********************************************
'*               map-data.bas               *
'********************************************
'*                                          *
'*  the maps' data tables (see map.bas for  *
'*  their constants and how they're used).  *
'*  in a ROM area of its own, at $2100      *
'*  (see w-topia.bas)                       *
'*                                          *
'********************************************

'map_cards: 2D arrays that define the land (its kind; see the land kind constants in map.bas) at each location, one map
'after another (MAP_N_CARDS each; see map_card in map.bas for the current map's), then the title screen's island
'(MAP_NUMBER_TITLE)
'rules for a map: islands stay off the screen's edges and the status bar row (the rebel's fort check looks at the squares
'all around, see select_rebel_index), and its docks (see build_dock_x) are water
map_cards:
    'map 0: the original map
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,AA,OO,OO,OO,OO,OO,OO,OO,GG,BB,OO,AA,OO,OO,AA,OO,OO,OO
    DATA OO,GG,XX,BB,OO,OO,OO,OO,OO,OO,KK,XX,PP,FF,NN,MM,LL,OO,OO,OO
    DATA OO,KK,XX,LL,OO,OO,OO,OO,OO,OO,EE,II,OO,OO,EE,XX,XX,BB,OO,OO
    DATA OO,EE,FF,XX,MM,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,EE,XX,XX,BB,OO
    DATA OO,OO,OO,EE,XX,XX,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,JJ,XX,LL,OO
    DATA OO,OO,OO,OO,JJ,XX,QQ,MM,BB,OO,OO,OO,OO,OO,OO,DD,FF,XX,II,OO
    DATA OO,OO,OO,DD,FF,II,OO,EE,FF,NN,PP,CC,OO,OO,OO,OO,OO,HH,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    'map 1: a second pair of islands, 34 land squares each
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,AA,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,AA,OO,OO,OO,OO,OO,OO,OO,GG,MM,FF,CC,OO,OO,OO
    DATA OO,DD,BB,OO,GG,LL,OO,OO,OO,OO,OO,OO,GG,XX,LL,OO,OO,OO,OO,OO
    DATA OO,OO,JJ,MM,XX,XX,BB,OO,GG,BB,OO,DD,FF,XX,XX,MM,MM,CC,OO,OO
    DATA OO,DD,FF,FF,XX,XX,XX,MM,FF,II,OO,OO,OO,EE,XX,XX,LL,OO,OO,OO
    DATA OO,OO,OO,OO,JJ,XX,FF,II,OO,OO,OO,OO,OO,OO,JJ,XX,LL,OO,OO,OO
    DATA OO,OO,OO,OO,JJ,LL,OO,OO,OO,OO,OO,OO,OO,OO,JJ,XX,II,OO,OO,OO
    DATA OO,OO,OO,GG,XX,II,OO,OO,OO,OO,OO,OO,GG,MM,XX,LL,OO,OO,OO,OO
    DATA OO,OO,GG,FF,II,OO,OO,OO,OO,OO,OO,DD,FF,FF,FF,II,OO,OO,OO,OO
    DATA OO,OO,HH,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    'map 2: an archipelago for each player, 23 land squares each
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,UU,OO,OO,OO,OO,OO,OO,OO,OO,OO,RR,MM,NN,MM,BB,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,TT,FF,F2,FF,BB,OO,OO
    DATA OO,OO,AA,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,SS,OO,OO
    DATA OO,OO,HH,OO,GG,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,VV,OO,JJ,BB,OO
    DATA OO,OO,OO,OO,TT,II,OO,OO,OO,OO,OO,OO,OO,AA,OO,OO,OO,TT,II,OO
    DATA OO,OO,OO,OO,OO,OO,OO,VV,OO,OO,OO,OO,OO,TT,CC,OO,OO,OO,OO,OO
    DATA OO,OO,RR,MM,MM,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,JJ,XX,XX,MM,CC,OO,OO,OO,OO,RR,CC,OO,OO,OO,OO,OO,OO
    DATA OO,OO,RR,FF,F2,FF,LL,OO,OO,OO,UU,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,HH,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,VV,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    'map 3: top vs. bottom, 46 land squares each: player 1's island started as the title screen's, player 2's a bit
    'different; both coasts go in and out
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,AA,OO,GG,BB,OO,OO,AA,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,GG,MM,NN,XX,MM,XX,XX,BB,OO,JJ,BB,OO,OO,OO,OO,OO,OO
    DATA OO,OO,RR,XX,XX,XX,XX,XX,XX,XX,XX,PP,XX,XX,CC,OO,OO,OO,OO,OO
    DATA OO,OO,OO,EE,XX,XX,XX,XX,FF,XX,XX,XX,F2,II,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,EE,FF,QQ,II,OO,KK,F2,II,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,HH,OO,OO,OO,GG,MM,BB,OO,OO,OO,OO
    DATA OO,OO,OO,OO,GG,MM,BB,OO,OO,OO,AA,OO,GG,XX,XX,XX,NN,BB,OO,OO
    DATA OO,OO,OO,RR,XX,XX,XX,MM,PP,MM,XX,MM,XX,XX,XX,FF,XX,II,OO,OO
    DATA OO,OO,OO,OO,EE,F2,FF,XX,XX,XX,QQ,XX,XX,XX,II,OO,HH,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,EE,F2,II,OO,EE,FF,II,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    'map 4: one big island in the middle, a bit like Australia (with a Tasmania at the bottom right), its coasts going
    'in and out: 43 land squares each, player 1's west of the line between columns 9 and 10, player 2's east of it
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,AA,OO,OO,OO,OO,OO,OO,OO,AA,OO,OO,OO
    DATA OO,OO,OO,OO,OO,GG,MM,MM,LL,OO,OO,OO,OO,OO,OO,OO,SS,OO,OO,OO
    DATA OO,OO,OO,GG,NN,XX,XX,XX,XX,BB,OO,AA,OO,OO,GG,MM,XX,BB,OO,OO
    DATA OO,OO,OO,JJ,XX,XX,XX,XX,XX,XX,PP,XX,MM,MM,XX,XX,XX,LL,OO,OO
    DATA OO,OO,GG,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,II,OO,OO
    DATA OO,OO,KK,XX,XX,XX,XX,FF,F2,FF,XX,XX,XX,XX,XX,XX,LL,OO,OO,OO
    DATA OO,OO,EE,XX,XX,XX,II,OO,OO,OO,EE,FF,XX,XX,F2,XX,XX,CC,OO,OO
    DATA OO,OO,OO,EE,FF,II,OO,OO,OO,OO,OO,OO,EE,II,OO,EE,II,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,UU,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    'the title screen's island (not a map to play; MAP_NUMBER_TITLE): like map_cards, the cards for the whole screen: a sideways oval island in the middle of the sea,
    'made of the same land cards as the game's islands. it's 5 rows tall and centered on column 9, so the name
    '(row 6, columns 6-12) is in the middle of it. cards with a ragged edge only have water on that side; where there's
    'land next to a card, that side is solid (e.g. only MM is used for the top edge, since its bottom is solid), so
    'there are no gaps inside the island
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,AA,OO,GG,BB,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,GG,MM,MM,XX,MM,XX,XX,MM,MM,MM,BB,OO,OO,OO,OO,OO
    DATA OO,OO,OO,GG,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,XX,BB,OO,OO,OO,OO
    DATA OO,OO,OO,OO,EE,FF,XX,XX,XX,XX,XX,XX,XX,QQ,II,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,EE,FF,QQ,FF,XX,QQ,II,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,HH,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO
    DATA OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO,OO

'map_land_kinds: the land kinds each map uses (and the title screen's island last), CARD_NUM_N_LAND each: the n-th one
'is loaded into land card n (see load_map), OO for an unused card. every kind in a map's cards must be listed here
map_land_kinds:
    'map 0
    DATA XX, AA, BB, CC, DD, EE, FF, GG, HH
    DATA II, JJ, KK, LL, MM, NN, PP, QQ, OO
    'map 1
    DATA XX, AA, BB, CC, DD, EE, FF, GG, HH
    DATA II, JJ, LL, MM, OO, OO, OO, OO, OO
    'map 2
    DATA XX, AA, BB, CC, FF, GG, HH, II, JJ
    DATA LL, MM, NN, RR, SS, TT, UU, VV, F2
    'map 3
    DATA XX, AA, BB, CC, EE, FF, GG, HH, II
    DATA JJ, KK, MM, NN, PP, QQ, RR, F2, OO
    'map 4
    DATA XX, AA, BB, CC, EE, FF, GG, II, JJ
    DATA KK, LL, MM, NN, PP, SS, UU, F2, OO
    'the title screen's island
    DATA XX, AA, BB, EE, FF, GG, HH, II, MM
    DATA QQ, OO, OO, OO, OO, OO, OO, OO, OO

'map_ownership: 2D arrays that define the owner of each land location, one map after another (MAP_N_CARDS each, like
'map_cards). YY means player 0, ZZ means player 1, and WW means no owner (the sea). the islands can be any shape, even
'interlocking on a row: this is what decides who owns a square
map_ownership:
    'map 0
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,WW,ZZ,WW,WW,ZZ,WW,WW,WW
    DATA WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW
    DATA WW,WW,WW,YY,YY,YY,WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,ZZ,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    'map 1
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,YY,YY,WW,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW,WW,WW,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,WW,YY,YY,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,YY,YY,YY,YY,YY,YY,YY,YY,YY,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW,WW,WW
    DATA WW,WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW,WW,WW
    DATA WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    'map 2
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW
    DATA WW,WW,YY,WW,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,ZZ,ZZ,WW
    DATA WW,WW,WW,WW,YY,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW,WW,ZZ,ZZ,WW
    DATA WW,WW,WW,WW,WW,WW,WW,YY,WW,WW,WW,WW,WW,ZZ,ZZ,WW,WW,WW,WW,WW
    DATA WW,WW,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,YY,YY,YY,YY,YY,WW,WW,WW,WW,ZZ,ZZ,WW,WW,WW,WW,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,WW,WW,WW,ZZ,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    'map 3
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,YY,WW,YY,YY,WW,WW,YY,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,YY,YY,YY,YY,YY,YY,YY,YY,WW,YY,YY,WW,WW,WW,WW,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW
    DATA WW,WW,WW,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,YY,YY,YY,YY,WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,YY,WW,WW,WW,ZZ,ZZ,ZZ,WW,WW,WW,WW
    DATA WW,WW,WW,WW,ZZ,ZZ,ZZ,WW,WW,WW,ZZ,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,ZZ,ZZ,ZZ,WW,ZZ,ZZ,ZZ,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    'map 4
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,WW,YY,YY,YY,YY,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW,WW
    DATA WW,WW,WW,YY,YY,YY,YY,YY,YY,YY,WW,ZZ,WW,WW,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,WW,YY,YY,YY,YY,YY,YY,YY,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,YY,YY,YY,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,YY,YY,YY,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,YY,YY,YY,YY,YY,WW,WW,WW,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,ZZ,WW,WW
    DATA WW,WW,WW,YY,YY,YY,WW,WW,WW,WW,WW,WW,ZZ,ZZ,WW,ZZ,ZZ,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,ZZ,WW,WW,WW,WW
    DATA WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW,WW

'island_left_row_index, island_right_row_index: see their comment, and NL and NR, in map.bas
island_left_row_index:
    'map 0
    DATA  NL,  NL
    DATA  NL,  NL
    DATA  42,  50
    DATA  61,  70
    DATA  81,  90
    DATA 101, 115
    DATA 123, 136
    DATA 144, 155
    DATA 163, 177
    DATA  NL,  NL
    DATA  NL,  NL
    DATA  NL,  NL
    'map 1
    DATA  NL,  NL
    DATA  NL,  35
    DATA  45,  53
    DATA  61,  72
    DATA  82,  91
    DATA 101, 113
    DATA 124, 134
    DATA 144, 154
    DATA 163, 172
    DATA 182, 191
    DATA 202,  NL
    DATA  NL,  NL
    'map 2
    DATA  NL,  NL
    DATA  22,  32
    DATA  NL,  53
    DATA  62,  77
    DATA  82,  95
    DATA 104, 113
    DATA 127, 133
    DATA 142,  NL
    DATA 163, 172
    DATA 182, 190
    DATA 206, 217
    DATA  NL,  NL
    'map 3
    DATA   NL,   NL
    DATA   26,   NL
    DATA   43,   NL
    DATA   62,   NL
    DATA   83,   NL
    DATA  104,   NL
    DATA  129,  133
    DATA   NL,  144
    DATA   NL,  163
    DATA   NL,  184
    DATA   NL,  207
    DATA   NL,   NL
    'map 4
    DATA   NL,   NL
    DATA   28,   36
    DATA   45,   56
    DATA   63,   71
    DATA   83,   90
    DATA  102,  110
    DATA  122,  130
    DATA  142,  150
    DATA  163,  172
    DATA   NL,   NL
    DATA   NL,  215
    DATA   NL,   NL

island_right_row_index:
    'map 0
    DATA  NR,  NR
    DATA  NR,  NR
    DATA  42,  56
    DATA  63,  76
    DATA  83,  97
    DATA 105, 118
    DATA 126, 138
    DATA 148, 158
    DATA 171, 177
    DATA  NR,  NR
    DATA  NR,  NR
    DATA  NR,  NR
    'map 1
    DATA  NR,  NR
    DATA  NR,  35
    DATA  45,  56
    DATA  65,  74
    DATA  89,  97
    DATA 109, 116
    DATA 127, 136
    DATA 145, 156
    DATA 165, 175
    DATA 184, 195
    DATA 202,  NR
    DATA  NR,  NR
    'map 2
    DATA  NR,  NR
    DATA  22,  36
    DATA  NR,  57
    DATA  62,  77
    DATA  85,  98
    DATA 105, 118
    DATA 127, 134
    DATA 145,  NR
    DATA 167, 173
    DATA 186, 190
    DATA 206, 217
    DATA  NR,  NR
    'map 3
    DATA   NR,   NR
    DATA   32,   NR
    DATA   53,   NR
    DATA   74,   NR
    DATA   93,   NR
    DATA  111,   NR
    DATA  129,  135
    DATA   NR,  157
    DATA   NR,  177
    DATA   NR,  196
    DATA   NR,  213
    DATA   NR,   NR
    'map 4
    DATA   NR,   NR
    DATA   28,   36
    DATA   48,   56
    DATA   69,   77
    DATA   89,   97
    DATA  109,  117
    DATA  129,  136
    DATA  146,  157
    DATA  165,  176
    DATA   NR,   NR
    DATA   NR,  215
    DATA   NR,   NR
