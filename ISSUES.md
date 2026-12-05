# Outstanding issues

## Major

(none right now)

## Minor

- **Smite sound at the end of a turn is silent.** When an end-of-turn rebel lands on a building, `play_sfx_smite` starts, but the chime (`play_sound_bing` calls `stop_sfx` and takes channels A–C) cuts it off right away. In the original it's audible: it seems to start a split second before the chime's first note, probably on a different channel. To fix: capture the original's PSG writes (`w 1F0 1FD`) through an end of round where a rebel hits a building, then match the timing and channels (see end-turn.bas, sound.bas).
- **Boats can still occasionally stick to the coast** with FEATURE_EXACT_LAND_EDGE (much rarer after the facing check and diagonal retry). If it comes back, profile while stuck (see check_boat_land_edge in move-cursor.bas).
- **Occasional frame overruns** from IntyBASIC's music player (about 430 cycles a frame) and some sea + move combinations; left alone for now.
- **Turns left shows 0 all game when FEATURE_PLAY_N_TURNS is off** (turns_left isn't counted down then). Maybe hide the counter in that case.
- **FINAL  SCORE screen not yet compared with the original.** end_game keeps the color stack bits under the text, so the rest of the screen keeps its colors; the original may look different there.
- **Key click: keypad only?** The game now clicks for every keypad press (play_sfx_click, the EXEC's key click; the original's header turns it on at $500C). Not checked whether the original's EXEC also clicks for the side buttons or the disc; a listen in the original would settle it.
- **Keys while steering a boat differ from the original.** The original only changes what key 0 does in boat mode: item keys, CLEAR and ENTER still work, buying where the boat is. Ours razzes every key but 0 while steering. Not important for now.
- **PT boats and the Wompus with EXACT LAND EDGE.** The Wompus's dot is a background card, so with the console's pixel collisions on, a PT boat that touches its pixels is stopped as if by land (a fishing boat catches it first, as soon as it overlaps the square). Untested; only a nuisance if it happens.
