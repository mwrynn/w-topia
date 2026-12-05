'********************************************
'*                options.bas               *
'********************************************
'*                                          *
'*  options screen, shown before the        *
'*  parameters screen if 0 is pressed on    *
'*  the title screen: a list of features    *
'*  to turn on or off (#feature_flags) and  *
'*  settings to change, with submenus, and  *
'*  a help screen for each                  *
'*                                          *
'********************************************

'screen positions (row*20 + col)
CONST OPTIONS_POS_FIRST_ROW = 40 'row 2: the first option's row; each option is a row: cursor at col 0, name at col 2, value at col 17
CONST OPTIONS_POS_HINT = 221     'row 11, col 1
CONST OPTIONS_POS_HELP_TEXT = 40 'row 2: the help screen's text
CONST OPTIONS_POS_HELP_HINT = 221 'row 11, col 1
CONST OPTIONS_POS_PRESET_DONE = 120 'row 6, col 0: the message that a preset was set, in the PRESETS menu's empty rows (the next redraw of the list clears it)
CONST OPTIONS_N_ROWS = 8 'how many options fit on the screen (rows 2-9); if there are more, the list scrolls
CONST OPTIONS_POS_SCROLL_UP = 29    'row 1, col 9: arrow shown when there are options above the top row
CONST OPTIONS_POS_SCROLL_DOWN = 209 'row 10, col 9: arrow shown when there are options below the bottom row

'the menus: the main one (OPTIONS), and its submenus. each is a run of options in the tables below; the last option in
'the main menu is DONE, which leaves the screen, and the last in a submenu is BACK, which goes back to the main menu
CONST OPTIONS_MENU_MAIN = 0
CONST OPTIONS_MENU_PLAYER_SETUP = 1
CONST OPTIONS_MENU_ANIMATIONS = 2
CONST OPTIONS_MENU_ALT_VICTORY = 3
CONST OPTIONS_MENU_ALT_SCORING = 4
CONST OPTIONS_MENU_PRESETS = 5
options_menu_first: 'each menu's first option
    DATA 0, 16, 25, 28, 32, 35
options_menu_n: 'how many options each menu has
    DATA 16, 9, 3, 4, 3, 3

'the number settings
CONST OPTIONS_NUMBER_CURSOR_SPEED_1 = 0 'cursor_move_threshold(0): 1 to 16, cycling
CONST OPTIONS_NUMBER_CURSOR_SPEED_2 = 1 'cursor_move_threshold(1)
CONST OPTIONS_NUMBER_BOAT_SPEED_1 = 2   'boat_move_threshold(0): 1 to 16, cycling
CONST OPTIONS_NUMBER_BOAT_SPEED_2 = 3   'boat_move_threshold(1)
CONST OPTIONS_NUMBER_SCORE_TO_WIN = 4   'score_to_win: in 250s, 0 (off) to OPTIONS_SCORE_TO_WIN_MAX, cycling
CONST OPTIONS_NUMBER_BEST_OF = 5        'best_of_n_games: 0 (off), 3, 5, 7 or 9, cycling
CONST OPTIONS_NUMBER_MAP = 6            'map_number: 0 to N_MAPS - 1, cycling; shown from 1
'(for the 4 speeds, the player is the number AND 1, and it's a cursor speed if the number is less than 2)
CONST OPTIONS_SCORE_TO_WIN_MAX = 40   '40 * 250 = 10000 (the status bar's numbers have 5 digits)

'what kind of value each option has
CONST OPTIONS_KIND_FLAG = 0    'a feature flag, YES or NO
CONST OPTIONS_KIND_PLAYER = 1  'whether a player is a human, the computer, or not playing (solo play): HUM, CPU or NON (see change_player_kind)
CONST OPTIONS_KIND_COLOR = 2   'a player's color, shown as a block in that color
CONST OPTIONS_KIND_DONE = 3    'leaves the screen
CONST OPTIONS_KIND_NUMBER = 4  'a number setting (see OPTIONS_NUMBER_ below)
CONST OPTIONS_KIND_SUBMENU = 5 'opens a submenu, shown with an arrow
CONST OPTIONS_KIND_BACK = 6    'goes back to the main menu
CONST OPTIONS_KIND_PRESET = 7  'sets the other options to a preset (see apply_options_preset); it has no value of its own
CONST OPTIONS_PRESET_ORIGINAL = 0
CONST OPTIONS_PRESET_W_TOPIA = 1
options_kind:
    DATA OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU, OPTIONS_KIND_SUBMENU
    DATA OPTIONS_KIND_NUMBER, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG
    DATA OPTIONS_KIND_DONE, OPTIONS_KIND_PLAYER, OPTIONS_KIND_PLAYER, OPTIONS_KIND_COLOR, OPTIONS_KIND_COLOR
    DATA OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_NUMBER, OPTIONS_KIND_BACK
    DATA OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_BACK, OPTIONS_KIND_FLAG, OPTIONS_KIND_NUMBER
    DATA OPTIONS_KIND_NUMBER, OPTIONS_KIND_BACK, OPTIONS_KIND_FLAG, OPTIONS_KIND_FLAG, OPTIONS_KIND_BACK
    DATA OPTIONS_KIND_PRESET, OPTIONS_KIND_PRESET, OPTIONS_KIND_BACK

'for a flag or player option, its feature flag bit (see the FEATURE_ constants in const-game-misc.bas); for a color
'option, its player; for a number option, which number (see OPTIONS_NUMBER_ below); for a submenu, its menu; 0 otherwise
options_value_info:
    DATA OPTIONS_MENU_PRESETS, OPTIONS_MENU_PLAYER_SETUP, OPTIONS_MENU_ANIMATIONS, OPTIONS_MENU_ALT_VICTORY, OPTIONS_MENU_ALT_SCORING
    DATA OPTIONS_NUMBER_MAP, FEATURE_RELAXED_TURNS, FEATURE_BUILDING_UPGRADES, FEATURE_WOMPUS, FEATURE_PIRATE_BOUNTY
    DATA FEATURE_SUPER_PIRATES, FEATURE_SPECIAL_EVENTS, FEATURE_DANGEROUS_COASTS, FEATURE_DOCKS, FEATURE_EXACT_LAND_EDGE
    DATA 0, FEATURE_PLAYER_1_CPU, FEATURE_PLAYER_2_CPU, 0, 1
    DATA OPTIONS_NUMBER_CURSOR_SPEED_1, OPTIONS_NUMBER_CURSOR_SPEED_2, OPTIONS_NUMBER_BOAT_SPEED_1, OPTIONS_NUMBER_BOAT_SPEED_2, 0
    DATA FEATURE_BUILDING_ANIMS, FEATURE_REBEL_ANIM, 0, FEATURE_PLAY_N_TURNS, OPTIONS_NUMBER_SCORE_TO_WIN
    DATA OPTIONS_NUMBER_BEST_OF, 0, FEATURE_FISH_CATCH_FOOD, FEATURE_POLLUTION, 0
    DATA OPTIONS_PRESET_ORIGINAL, OPTIONS_PRESET_W_TOPIA, 0


'the options' names (see draw_options), OPTIONS_NAME_LEN characters each: padded, so a scrolled row doesn't keep the end
'of a longer name. DATA strings are Intellivision character codes (the GROM card numbers), like PRINT uses
CONST OPTIONS_NAME_LEN = 15
options_names:
    DATA "PRESETS        "
    DATA "PLAYER SETUP   "
    DATA "ANIMATIONS     "
    DATA "ALT VICTORY    "
    'ALTERNATE SCORING doesn't fit in 15 (its title and help screen have it in full)
    DATA "ALT SCORING    "
    DATA "MAP            "
    DATA "RELAXED TURNS  "
    DATA "BLDG UPGRADES  "
    DATA "WOMPUS         "
    DATA "PIRATE BOUNTY  "
    DATA "SUPER PIRATES  "
    DATA "SPECIAL EVENTS "
    DATA "DANGER COASTS  "
    DATA "DOCKS          "
    DATA "EXACT LAND EDGE"
    DATA "DONE           "
    DATA "PLAYER 1       "
    DATA "PLAYER 2       "
    DATA "PLAYER 1 COLOR "
    DATA "PLAYER 2 COLOR "
    DATA "P1 CURSOR SPEED"
    DATA "P2 CURSOR SPEED"
    DATA "P1 BOAT SPEED  "
    DATA "P2 BOAT SPEED  "
    DATA "BACK           "
    DATA "BUILDING ANIMS "
    DATA "REBEL RISE ANIM"
    DATA "BACK           "
    DATA "PLAY N TURNS   "
    DATA "SCORE TO WIN   "
    DATA "BEST OF N GAMES"
    DATA "BACK           "
    DATA "FISH CATCH FOOD"
    DATA "ALT POLLUTION  "
    DATA "BACK           "
    DATA "UTOPIA DEFAULTS"
    'W-TOPIA DEFAULTS doesn't fit in 15, so the hyphen is left out (its help screen and message have it in full)
    DATA "WTOPIA DEFAULTS"
    DATA "BACK           "

'the help screens' text (see options_help_screen): for each option in order, its strings, each a screen position, the
'characters, then HELP_TEXT_END; then HELP_TEXT_END in place of a position ends the option's text (DONE and BACK have
'none). the first string is the centered title, in tan; the rest are in white. each line fits in the screen's 20 columns.
'lines that several options share are in options_help_shared: HELP_TEXT_SHARED in place of a position, then the screen
'position of the first of them, then which ones (one of the HELP_SHARED_ constants)
CONST HELP_TEXT_END = 255 'past any character code or screen position
CONST HELP_TEXT_SHARED = 254
CONST HELP_SHARED_COMING_SOON = 0 'the note on options that don't do anything yet
CONST HELP_SHARED_HANDICAP = 1 'the end of the speed options' text
CONST HELP_SHARED_NOT_COLORS = 2 'the middle of the color options' text
options_help_text:
    'option 0: PRESETS
    DATA 6
    DATA "PRESETS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Set all the options"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "at once: to Utopia's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "(the original), or"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "to W-Topia's own"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "defaults, the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "players' colors"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "included."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 1: PLAYER SETUP
    DATA 4
    DATA "PLAYER SETUP"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "For each player:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "human or computer or"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "none. 'None' for a"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "player means solo"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "play! Also, choose"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "custom color and"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "cursor & boat speeds"  
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 2: ANIMATIONS
    DATA 5
    DATA "ANIMATIONS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Extra animations for"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "destroyed buildings"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "and new rebels."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 3: ALT VICTORY
    DATA 4
    DATA "ALT VICTORY"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Other ways to win,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "besides the best"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "score after the term"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "of office."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 4: ALT SCORING
    DATA 1
    DATA "ALTERNATE SCORING"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Changes to how"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "scores are worked"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "out in the original."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 5: MAP
    DATA 8
    DATA "MAP"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Which map to play:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "1 the original"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "2 two big islands"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "3 archipelagos"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "4 top vs. bottom"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "5 one big island"
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 6: RELAXED TURNS
    DATA 3
    DATA "RELAXED TURNS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Allows any term of"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "office and turn"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "length from 1 to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "255, instead of the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "original limits"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "(1-50 turns of"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "30-120 seconds)."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 7: BLDG UPGRADES
    DATA 3
    DATA "BLDG UPGRADES"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Level 2 bldgs/boats:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "Move cursor to it"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "press appropr. key"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "such as 3 for crops"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "then ENTER. It"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "now provides extra"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "bonus."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA ""
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 8: WOMPUS
    'this one is 10 lines, so it starts a row higher than the others (row 1), to end before the hint on row 11
    DATA 7
    DATA "WOMPUS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT - 20
    DATA "Hunt the Wompus,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "an elusive sea"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "creature, in your"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "fishing boat. Listen"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "for its chime -"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "higher pitch means"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "higher on the screen"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "and vice versa."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "Earn $$$$ if you"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 160
    DATA "catch it!"
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 9: PIRATE BOUNTY
    'this one is 10 lines, so it starts a row higher than the others (row 1), to end before the hint on row 11
    DATA 3
    DATA "PIRATE BOUNTY"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT - 20
    DATA "Stay on a pirate in"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "a PT boat, or park"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "under it, and it"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "heats up: red,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "yellow, white, then"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "it sinks: 10 gold!"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "But each step, 7.5%"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "your boat's damaged;"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "if it is, it sinks."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 160
    DATA "Back off to mend it."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 10: SUPER PIRATES
    DATA 3
    DATA "SUPER PIRATES"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Super pirates."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA HELP_SHARED_COMING_SOON
    DATA HELP_TEXT_END
    'option 11: SPECIAL EVENTS
    DATA 3
    DATA "SPECIAL EVENTS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Special events."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA HELP_SHARED_COMING_SOON
    DATA HELP_TEXT_END
    'option 12: DANGER COASTS
    DATA 3
    DATA "DANGER COASTS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Dangerous coasts."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA HELP_SHARED_COMING_SOON
    DATA HELP_TEXT_END
    'option 13: DOCKS
    DATA 7
    DATA "DOCKS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Build docks: more"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "places to launch"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "your boats from, to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "get around a"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "blockade of PT"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "boats."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA HELP_SHARED_COMING_SOON
    DATA HELP_TEXT_END
    'option 14: EXACT LAND EDGE
    DATA 2
    DATA "EXACT LAND EDGE"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Your boats stop"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "right at the land's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "edge, using the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "console's own pixel-"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "by-pixel collision"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "checks, instead of"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "square by square"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "ones."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 15: DONE
    DATA HELP_TEXT_END
    'option 16: PLAYER 1
    DATA 6
    DATA "PLAYER 1"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Whether player 1 is"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "a human (HUM), the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "computer (CPU), or"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "not playing (NON)."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "NON is solo play:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "you can build on all"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "the land."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "CPU: coming soon."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 17: PLAYER 2
    DATA 6
    DATA "PLAYER 2"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Whether player 2 is"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "a human (HUM), the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "computer (CPU), or"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "not playing (NON)."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "NON is solo play:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "you can build on all"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "the land."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "CPU: coming soon."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 18: PLAYER 1 COLOR
    DATA 3
    DATA "PLAYER 1 COLOR"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Player 1's color."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA HELP_SHARED_NOT_COLORS
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "player 2's color."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 19: PLAYER 2 COLOR
    DATA 3
    DATA "PLAYER 2 COLOR"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Player 2's color."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA HELP_SHARED_NOT_COLORS
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "player 1's color."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 20: P1 CURSOR SPEED
    DATA 2
    DATA "P1 CURSOR SPEED"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "How fast player 1's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "cursor moves, 1 to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "16: lower is faster."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA HELP_SHARED_HANDICAP
    DATA HELP_TEXT_END
    'option 21: P2 CURSOR SPEED
    DATA 2
    DATA "P2 CURSOR SPEED"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "How fast player 2's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "cursor moves, 1 to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "16: lower is faster."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA HELP_SHARED_HANDICAP
    DATA HELP_TEXT_END
    'option 22: P1 BOAT SPEED
    DATA 3
    DATA "P1 BOAT SPEED"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "How fast player 1's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "boats move, 1 to 16:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "lower is faster."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA HELP_SHARED_HANDICAP
    DATA HELP_TEXT_END
    'option 23: P2 BOAT SPEED
    DATA 3
    DATA "P2 BOAT SPEED"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "How fast player 2's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "boats move, 1 to 16:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "lower is faster."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA HELP_SHARED_HANDICAP
    DATA HELP_TEXT_END
    'option 24: BACK
    DATA HELP_TEXT_END
    'option 25: BUILDING ANIMS
    DATA 3
    DATA "BUILDING ANIMS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "A destroyed building"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "crumbles to the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "ground, instead of"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "disappearing right"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "away."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 26: REBEL RISE ANIM
    DATA 2
    DATA "REBEL RISE ANIM"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "A new rebel rises up"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "out of the ground,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "instead of appearing"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "right away."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 27: BACK
    DATA HELP_TEXT_END
    'option 28: PLAY N TURNS
    DATA 4
    DATA "PLAY N TURNS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "The game lasts a"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "term of office: a"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "number of turns."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "If NO, it isn't"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "asked for."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "If SCORE TO WIN is"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "enabled, the game"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 160
    DATA "may end sooner."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 29: SCORE TO WIN
    DATA 4
    DATA "SCORE TO WIN"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "The first player to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "reach this score"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "wins. Off if 0."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "At least 1000 is"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "recommended. It's"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "checked at the end"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "of each turn: then"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "the higher total"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 160
    DATA "wins."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 30: BEST OF N GAMES
    DATA 2
    DATA "BEST OF N GAMES"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "A tournament: play"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "3, 5, 7 or 9 games"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "in a row. Whoever"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "wins the most games"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "wins it. Off if 0."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_SHARED
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA HELP_SHARED_COMING_SOON
    DATA HELP_TEXT_END
    'option 31: BACK
    DATA HELP_TEXT_END
    'option 32: FISH CATCH FOOD
    DATA 2
    DATA "FISH CATCH FOOD"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Fishing boats don't"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "count as food just"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "for being there."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "Instead, every 5"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "fish your boats"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "catch in a turn"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "counts as 1 food, the"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "same as a crop."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 33: POLLUTION
    DATA 5
    DATA "ALT POLLUTION"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Factories add to"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "deaths by how close"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "they are to crops,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "houses and schools,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "yours or not:"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "next to one: +2"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "2 squares away: +1"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 140
    DATA "farther: none."
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 160
    DATA "(Normally +1 each.)"
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 34: BACK
    DATA HELP_TEXT_END
    'option 35: UTOPIA DEFAULTS
    DATA 2
    DATA "UTOPIA DEFAULTS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "Turns off all of"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "W-Topia's new"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "features, to play"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "like the original"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "Utopia."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 36: WTOPIA DEFAULTS
    DATA 2
    DATA "W-TOPIA DEFAULTS"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT
    DATA "W-Topia's own picks,"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 20
    DATA "which the game"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 40
    DATA "starts with: the new"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 60
    DATA "animations, building"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 80
    DATA "upgrades, exact land"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 100
    DATA "edges, fish catch"
    DATA HELP_TEXT_END
    DATA OPTIONS_POS_HELP_TEXT + 120
    DATA "food and pollution."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'option 37: BACK
    DATA HELP_TEXT_END

'options_help_shared: the lines several options' help text shares (see options_help_text), each set laid out the same
'way, but with screen positions relative to where the option puts them, and all in white
options_help_shared:
    'HELP_SHARED_COMING_SOON
    DATA 0
    DATA "Coming soon: this"
    DATA HELP_TEXT_END
    DATA 20
    DATA "does nothing yet."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'HELP_SHARED_HANDICAP
    DATA 0
    DATA "Default is 7. Keep"
    DATA HELP_TEXT_END
    DATA 20
    DATA "both players the"
    DATA HELP_TEXT_END
    DATA 40
    DATA "same to be fair, or"
    DATA HELP_TEXT_END
    DATA 60
    DATA "change one for a"
    DATA HELP_TEXT_END
    DATA 80
    DATA "handicap."
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END
    'HELP_SHARED_NOT_COLORS
    DATA 0
    DATA "Not blue or tan,"
    DATA HELP_TEXT_END
    DATA 20
    DATA "which are the sea"
    DATA HELP_TEXT_END
    DATA 40
    DATA "and the land, or"
    DATA HELP_TEXT_END
    DATA HELP_TEXT_END

'the colors a player can be, in the order they cycle through: all but blue and tan, since those are the sea and the land.
'(colors 8-15 work on the status bar through GRAM copies of the digits; see show_status_number)
CONST OPTIONS_N_COLORS = 14
options_colors:
    DATA BLACK, RED, DARK_GREEN, GREEN, YELLOW, WHITE
    DATA GRAY, CYAN, ORANGE, BROWN, PINK, LIGHT_BLUE, YELLOW_GREEN, PURPLE

'options_bitmaps: the options screen's own GRAM cards (see CARD_NUM_COLOR_BLOCK, CARD_NUM_OPTIONS_ARROW and CARD_NUM_OPTIONS_BACK_ARROW)
options_bitmaps:
    'a solid block (like GROM card 95), in GRAM so it can show colors 8-15
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"
    BITMAP "XXXXXXXX"

    'an arrow pointing right, for a submenu
    BITMAP "........"
    BITMAP "..X....."
    BITMAP "..XX...."
    BITMAP "..XXX..."
    BITMAP "..XXXX.."
    BITMAP "..XXX..."
    BITMAP "..XX...."
    BITMAP "..X....."

    'an arrow pointing left, next to a submenu's title: disc left goes back
    BITMAP "........"
    BITMAP ".....X.."
    BITMAP "....XX.."
    BITMAP "...XXX.."
    BITMAP "..XXXX.."
    BITMAP "...XXX.."
    BITMAP "....XX.."
    BITMAP ".....X.."

'the color preview: on a color option, after a while, the player's cursor and boats move back and forth in their color
'(see update_options_preview). x positions are sprite coordinates (8 more than the screen pixel)
CONST OPTIONS_PREVIEW_SPRITE = 0         'no sprites are in use before the game
CONST OPTIONS_PREVIEW_WAIT_FRAMES = 180  'about 3 seconds before it starts
CONST OPTIONS_PREVIEW_X_LEFT = 144       'lined up with the left of the value column (column 17), like the H of HUM
CONST OPTIONS_PREVIEW_X_RIGHT = 160      'lined up with the right of the value column (column 19), like the M of HUM
CONST OPTIONS_PREVIEW_X_OFF = 168        'off the right edge of the screen
CONST OPTIONS_PREVIEW_X_CENTER = 152     'the middle of the value column, where it poses
CONST OPTIONS_PREVIEW_POSE_FRAMES = 120  'about 2 seconds
CONST OPTIONS_PREVIEW_MOVE_POINTS = 2    'move points per frame, like holding the disc straight left or right (see direction_offset_x and move_cursor)
CONST OPTIONS_PREVIEW_NONE = 255         'for the previewed option: none
CONST OPTIONS_PREVIEW_WAITING = 0       'the preview's stage: waiting to start (or no preview)
CONST OPTIONS_PREVIEW_DANCING = 1       'the block slid off, and the cursor and boats take turns moving back and forth
CONST OPTIONS_PREVIEW_RETURNING = 2     'the option isn't highlighted anymore: the cursor or boat slides off to the right (moving right), then the block slides back in from there (moving left)
CONST OPTIONS_PREVIEW_POSING = 4        'the cursor or a boat stopped for a while in the middle of the dance (see options_preview_script_x)
CONST OPTIONS_PREVIEW_BLOCK = 3          'for which sprite is moving: the color block, sliding off to the right first (the others are the FORM_ constants)
CONST OPTIONS_PREVIEW_X_BLOCK = 152      'where the color block is (column 18)

'the dance each of the cursor and the boats does: where it slides to, one step after another (each step's direction is
'whichever way that is), and how long it poses there before the next step. it starts off the right edge, and the last
'step takes it off the right edge again, for the next one
CONST OPTIONS_PREVIEW_SCRIPT_N = 10
options_preview_script_x:
    DATA OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_CENTER, OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_CENTER
    DATA OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_RIGHT, OPTIONS_PREVIEW_X_LEFT, OPTIONS_PREVIEW_X_OFF
options_preview_script_pose:
    DATA 0, OPTIONS_PREVIEW_POSE_FRAMES, 0, 0, OPTIONS_PREVIEW_POSE_FRAMES
    DATA 0, 0, 0, 0, 0

'input on the options screen (see get_options_input)
CONST OPTIONS_INPUT_NONE = 0
CONST OPTIONS_INPUT_UP = 1     'disc up: highlight the option above
CONST OPTIONS_INPUT_DOWN = 2   'disc down: highlight the option below
CONST OPTIONS_INPUT_TOGGLE = 3 'disc right: change the highlighted option (the next color, or the next number, for a color or number), open a submenu, go back, or leave on DONE
CONST OPTIONS_INPUT_PREV = 4   'disc left: in a submenu, go back to the main menu; in the main menu, nothing
CONST OPTIONS_INPUT_HELP = 5   'CLEAR: the help screen for the highlighted option
CONST OPTIONS_INPUT_DONE = 6   'ENTER: leave the screen (in the main menu) or go back to it (in a submenu)
CONST OPTIONS_INPUT_DECREMENT = 7 'a side button held with disc left: change the highlighted option the other way (the previous color or number), in any menu; not mentioned on the screen
CONST OPTIONS_INPUT_INCREMENT = 8 'a side button held with disc right: same as OPTIONS_INPUT_TOGGLE (disc right), but its own input, so that while holding a side button, right and left can go back and forth through the values
CONST OPTIONS_INPUT_JUMP = 10  'plus the key, for keys 1-9 (11-19): highlight the menu's 1st-9th option (each key is its own input, so they're each a new press)

'to save memory, this screen borrows variables from the game that aren't in use yet (init sets them all up for the game
'afterward), like the title and parameters screens do:
'   backtab_anim_frame: the highlighted option (its index in the tables above)
'   backtab_anim_frame_timer: the option on the top row (a menu with more than OPTIONS_N_ROWS options scrolls)
'   registered_command(1): the menu being shown
'   seconds_left: this frame's input (see get_options_input)
'   dying_boat_backtab_index: the frame before's input
'   registered_command(0): 1 once DONE is chosen
'   key_pressed(0): key pressed (see get_params_key_press)
'   #tmp_frame: the index into options_help_text, on a help screen (see options_help_screen)
'   for the color preview (see update_options_preview):
'   cur_y(0): the option being previewed, or OPTIONS_PREVIEW_NONE
'   anim_frame_timer(0): frames left before the preview starts; then its move points, like cur_x_move_points in the game;
'       while posing, frames left to pose
'   anim_frame_timer(1): OPTIONS_PREVIEW_WAITING, OPTIONS_PREVIEW_DANCING, OPTIONS_PREVIEW_POSING or OPTIONS_PREVIEW_RETURNING
'   current_form(0): which sprite is moving: OPTIONS_PREVIEW_BLOCK, FORM_CURSOR, FORM_FISHING_BOAT or FORM_PT_BOAT
'   cur_x(0): its x position
'   anim_frame(0): 1 if it's moving left, 0 if right
'   anim_frame(1): which step of the dance it's on (see options_preview_script_x); while the block returns, the option
'       that was highlighted when it started (if that changes, the block just appears)

'PROCEDURE options_screen: lets the player turn features on or off (see the FEATURE_ constants in const-game-misc.bas)
'   and change settings, in a main menu and its submenus. disc up and down move the highlight (the list scrolls if it
'   doesn't fit); disc right changes the highlighted option or opens its submenu, and disc left goes back from a
'   submenu (it does nothing in the main menu); CLEAR shows what it does; ENTER, DONE or BACK leave the submenu or
'   the screen; keys 1-9 jump to the menu's 1st-9th option
'PRECONDITIONS:
'   #feature_flags, player_color, the move thresholds, the victory settings and map_number are set (see init_feature_flags,
'   init_player_default_colors, init_move_thresholds, init_victory_settings, init_map_number)
'PARAMETERS:
'   none
'RETURNS:
'   #feature_flags, player_color, cursor_move_threshold, boat_move_threshold, score_to_win, best_of_n_games
options_screen: PROCEDURE
    registered_command(1) = OPTIONS_MENU_MAIN
    cur_y(0) = OPTIONS_PREVIEW_NONE
    backtab_anim_frame = options_menu_first(OPTIONS_MENU_MAIN)
    backtab_anim_frame_timer = backtab_anim_frame
    GOSUB draw_options_screen

    GOSUB get_options_input
    dying_boat_backtab_index = seconds_left 'so that something still held (e.g. the 0 from the title screen) is not taken as a new press

    registered_command(0) = 0
    DO
        GOSUB update_sfx
        WAIT
        GOSUB get_options_input

        IF seconds_left <> dying_boat_backtab_index THEN 'only act on a new press
            IF seconds_left > OPTIONS_INPUT_JUMP THEN 'keys 1-9: the menu's 1st-9th option, if it has that many
                IF seconds_left - OPTIONS_INPUT_JUMP <= options_menu_n(registered_command(1)) THEN
                    backtab_anim_frame = options_menu_first(registered_command(1)) + seconds_left - OPTIONS_INPUT_JUMP - 1
                    IF backtab_anim_frame < backtab_anim_frame_timer THEN 'scroll up to it
                        backtab_anim_frame_timer = backtab_anim_frame
                    ELSEIF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scroll down to it
                        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_UP THEN
                IF backtab_anim_frame > options_menu_first(registered_command(1)) THEN
                    backtab_anim_frame = backtab_anim_frame - 1
                    IF backtab_anim_frame < backtab_anim_frame_timer THEN 'scroll up
                        backtab_anim_frame_timer = backtab_anim_frame
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_DOWN THEN
                IF backtab_anim_frame < options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) - 1 THEN
                    backtab_anim_frame = backtab_anim_frame + 1
                    IF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scroll down
                        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
                    END IF
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_DECREMENT THEN 'the previous value, in any menu
                IF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN
                    GOSUB change_player_color
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_NUMBER THEN
                    GOSUB change_options_number
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_PLAYER THEN
                    GOSUB change_player_kind
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_FLAG THEN
                    #feature_flags = #feature_flags XOR options_value_info(backtab_anim_frame)
                    GOSUB draw_options
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_PREV THEN 'left goes back from a submenu, and does nothing in the main menu (so it isn't mistaken for changing a value there, which it can't do in a submenu)
                IF registered_command(1) <> OPTIONS_MENU_MAIN THEN
                    GOSUB options_back_to_main_menu
                    GOSUB play_sound_click_over_music 'the title music is still playing
                END IF
            ELSEIF seconds_left = OPTIONS_INPUT_TOGGLE OR seconds_left = OPTIONS_INPUT_INCREMENT THEN
                IF options_kind(backtab_anim_frame) = OPTIONS_KIND_DONE THEN
                    registered_command(0) = 1
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_BACK THEN
                    GOSUB options_back_to_main_menu
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_SUBMENU THEN
                    registered_command(1) = options_value_info(backtab_anim_frame)
                    backtab_anim_frame = options_menu_first(registered_command(1))
                    backtab_anim_frame_timer = backtab_anim_frame
                    GOSUB draw_options_screen
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN
                    GOSUB change_player_color
                    GOSUB draw_options
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_NUMBER THEN
                    GOSUB change_options_number
                    GOSUB draw_options
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_PLAYER THEN
                    GOSUB change_player_kind
                    GOSUB draw_options
                ELSEIF options_kind(backtab_anim_frame) = OPTIONS_KIND_PRESET THEN
                    GOSUB apply_options_preset
                    GOSUB draw_options
                    'so it's clear something happened (the presets have no value to change): a message under the list
                    IF options_value_info(backtab_anim_frame) = OPTIONS_PRESET_ORIGINAL THEN
                        PRINT AT OPTIONS_POS_PRESET_DONE COLOR WHITE, " UTOPIA DEFAULTS SET"
                    ELSE
                        PRINT AT OPTIONS_POS_PRESET_DONE COLOR WHITE, "W-TOPIA DEFAULTS SET"
                    END IF
                ELSE 'a flag option
                    #feature_flags = #feature_flags XOR options_value_info(backtab_anim_frame)
                    GOSUB draw_options
                END IF
                GOSUB play_sound_click_over_music 'the title music is still playing
            ELSEIF seconds_left = OPTIONS_INPUT_DONE THEN
                IF registered_command(1) = OPTIONS_MENU_MAIN THEN
                    registered_command(0) = 1
                ELSE
                    GOSUB options_back_to_main_menu
                END IF
                GOSUB play_sound_click_over_music 'the title music is still playing
            ELSEIF seconds_left = OPTIONS_INPUT_HELP THEN
                IF options_kind(backtab_anim_frame) <> OPTIONS_KIND_DONE AND options_kind(backtab_anim_frame) <> OPTIONS_KIND_BACK THEN
                    GOSUB play_sound_click_over_music 'the title music is still playing
                    GOSUB hide_options_preview 'it starts over after
                    GOSUB options_help_screen
                    GOSUB draw_options_screen
                    GOSUB get_options_input
                END IF
            END IF

            dying_boat_backtab_index = seconds_left
        END IF

        GOSUB update_options_preview
    LOOP WHILE registered_command(0) = 0

    GOSUB hide_options_preview
END

'PROCEDURE options_back_to_main_menu: goes from a submenu back to the main menu, with its submenu option highlighted
'PRECONDITIONS:
'   registered_command(1) is a submenu (borrowed; see above)
'RETURNS:
'   registered_command(1), backtab_anim_frame, backtab_anim_frame_timer (borrowed; see above)
options_back_to_main_menu:  PROCEDURE
    'find the main menu's option for this submenu
    FOR i = options_menu_first(OPTIONS_MENU_MAIN) TO options_menu_first(OPTIONS_MENU_MAIN) + options_menu_n(OPTIONS_MENU_MAIN) - 1
        IF options_kind(i) = OPTIONS_KIND_SUBMENU AND options_value_info(i) = registered_command(1) THEN
            backtab_anim_frame = i
        END IF
    NEXT i
    registered_command(1) = OPTIONS_MENU_MAIN

    backtab_anim_frame_timer = options_menu_first(OPTIONS_MENU_MAIN)
    IF backtab_anim_frame >= backtab_anim_frame_timer + OPTIONS_N_ROWS THEN 'scrolled down to it
        backtab_anim_frame_timer = backtab_anim_frame - OPTIONS_N_ROWS + 1
    END IF
    GOSUB draw_options_screen
END

'PROCEDURE draw_options_screen: draws the whole options screen, for the menu being shown
'PRECONDITIONS:
'   registered_command(1), backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options_screen:    PROCEDURE
    MODE 0, BLUE, BLUE, BLUE, BLUE 'same as the parameters screen
    WAIT 'MODE takes effect at the next frame, from IntyBASIC's _color variable, which PRINT COLOR changes right away; so wait before any PRINT
    DEFINE CARD_NUM_COLOR_BLOCK, 3, options_bitmaps
    WAIT
    DEFINE CARD_NUM_OPTIONS_PREVIEW, 1, cursor_bitmap 'for the color preview
    WAIT
    DEFINE CARD_NUM_OPTIONS_PREVIEW + 1, 2, VARPTR build_bitmaps((CARD_NUM_PT_BOAT - CARD_NUM_BUILD) * 4) 'the PT boat and the fishing boat (4 words a card)
    WAIT
    CLS

    'the menu's title, centered, and the hint, in tan like the land
    IF registered_command(1) = OPTIONS_MENU_MAIN THEN
        PRINT AT 6 COLOR TAN, "OPTIONS"
    ELSEIF registered_command(1) = OPTIONS_MENU_PLAYER_SETUP THEN
        PRINT AT 4 COLOR TAN, "PLAYER SETUP"
        #backtab(2) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSEIF registered_command(1) = OPTIONS_MENU_ANIMATIONS THEN
        PRINT AT 5 COLOR TAN, "ANIMATIONS"
        #backtab(3) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSEIF registered_command(1) = OPTIONS_MENU_PRESETS THEN
        PRINT AT 6 COLOR TAN, "PRESETS"
        #backtab(4) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSEIF registered_command(1) = OPTIONS_MENU_ALT_VICTORY THEN
        PRINT AT 4 COLOR TAN, "ALT VICTORY"
        #backtab(2) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    ELSE
        PRINT AT 2 COLOR TAN, "ALTERNATE SCORING" 'a column right of center, to leave room for the arrow
        #backtab(0) = CARD_BASELINE + CARD_NUM_OPTIONS_BACK_ARROW * CARD_MULT + TAN 'disc left goes back
    END IF
    IF registered_command(1) = OPTIONS_MENU_MAIN THEN
        PRINT AT OPTIONS_POS_HINT COLOR TAN, "CLR=HELP ENTR=DONE"
    ELSE
        PRINT AT OPTIONS_POS_HINT COLOR TAN, "CLR=HELP ENTR=BACK"
    END IF
    GOSUB draw_options
END

'PROCEDURE draw_options: draws the rows of the menu being shown, with the highlighted one in white and the cursor next
'   to it, and arrows above and below the list if it scrolls that way
'PRECONDITIONS:
'   registered_command(1), backtab_anim_frame and backtab_anim_frame_timer are set (borrowed; see above)
'RETURNS:
'   nothing
draw_options:   PROCEDURE
    'scroll arrows, in tan like the title: GROM cards 96 and 97 side by side are a small triangle pointing up (at the bottom
    'of the cards, next to the list), and 98 and 99 one pointing down (at the top of the cards)
    IF backtab_anim_frame_timer > options_menu_first(registered_command(1)) THEN
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "\96\97"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_UP COLOR TAN, "  "
    END IF
    IF backtab_anim_frame_timer + OPTIONS_N_ROWS < options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "\98\99"
    ELSE
        PRINT AT OPTIONS_POS_SCROLL_DOWN COLOR TAN, "  "
    END IF

    FOR i = 0 TO (OPTIONS_N_ROWS - 1)
        'tmp1 is the option on this row; tmp2 is the row's screen position; tmp3 is its color
        tmp1 = backtab_anim_frame_timer + i
        tmp2 = OPTIONS_POS_FIRST_ROW + i * 20

        IF tmp1 >= options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN 'past the menu's last option
            PRINT AT tmp2 COLOR BLACK, "                    "
        ELSE
            IF tmp1 = backtab_anim_frame THEN
                tmp3 = WHITE
                PRINT AT tmp2 COLOR WHITE, ">"
            ELSE
                tmp3 = BLACK
                PRINT AT tmp2 COLOR BLACK, " "
            END IF

            'the name, in columns 2-16 (see options_names)
            FOR j = 0 TO (OPTIONS_NAME_LEN - 1)
                #backtab(tmp2 + 2 + j) = options_names(tmp1 * OPTIONS_NAME_LEN + j) * 8 + tmp3
            NEXT j

            'the value, in columns 17-19 (15-19 for SCORE TO WIN)
            IF options_kind(tmp1) = OPTIONS_KIND_FLAG THEN
                IF #feature_flags AND options_value_info(tmp1) THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, "YES"
                ELSE
                    PRINT AT tmp2 + 17 COLOR tmp3, "NO "
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_PLAYER THEN
                'NON if the option's player is absent_player: PLAYER 1's option has FEATURE_PLAYER_1_CPU, PLAYER 2's has FEATURE_PLAYER_2_CPU
                IF (absent_player = 0 AND options_value_info(tmp1) = FEATURE_PLAYER_1_CPU) OR (absent_player = 1 AND options_value_info(tmp1) = FEATURE_PLAYER_2_CPU) THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, "NON"
                ELSEIF #feature_flags AND options_value_info(tmp1) THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, "CPU"
                ELSE
                    PRINT AT tmp2 + 17 COLOR tmp3, "HUM"
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_NUMBER THEN
                IF options_value_info(tmp1) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, <.3>cursor_move_threshold(options_value_info(tmp1) AND 1)
                ELSEIF options_value_info(tmp1) <= OPTIONS_NUMBER_BOAT_SPEED_2 THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, <.3>boat_move_threshold(options_value_info(tmp1) AND 1)
                ELSEIF options_value_info(tmp1) = OPTIONS_NUMBER_MAP THEN
                    PRINT AT tmp2 + 17 COLOR tmp3, <.3>map_number + 1
                ELSEIF options_value_info(tmp1) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
                    'in columns 15-19: 10000 has 5 digits (SCORE TO WIN's name ends at column 13)
                    IF score_to_win = 0 THEN
                        PRINT AT tmp2 + 15 COLOR tmp3, "  OFF"
                    ELSE
                        PRINT AT tmp2 + 15 COLOR tmp3, <.5>score_to_win * SCORE_TO_WIN_UNIT
                    END IF
                ELSE
                    IF best_of_n_games = 0 THEN
                        PRINT AT tmp2 + 17 COLOR tmp3, "OFF"
                    ELSE
                        PRINT AT tmp2 + 17 COLOR tmp3, <.3>best_of_n_games
                    END IF
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_COLOR AND tmp1 = cur_y(0) AND anim_frame_timer(1) <> OPTIONS_PREVIEW_WAITING THEN 'being previewed, or its block sliding back in: the sprite instead
                PRINT AT tmp2 + 17 COLOR BLACK, "   "
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_COLOR THEN
                PRINT AT tmp2 + 17 COLOR BLACK, "   "
                'a block in the player's color; colors 8-15 have their high bit in bit 12
                #backtab(tmp2 + 18) = CARD_BASELINE + CARD_NUM_COLOR_BLOCK * CARD_MULT + (player_color(options_value_info(tmp1)) AND 7)
                IF player_color(options_value_info(tmp1)) > 7 THEN
                    #backtab(tmp2 + 18) = #backtab(tmp2 + 18) OR $1000
                END IF
            ELSEIF options_kind(tmp1) = OPTIONS_KIND_SUBMENU THEN 'an arrow, in the row's color
                PRINT AT tmp2 + 17 COLOR tmp3, "   "
                #backtab(tmp2 + 18) = CARD_BASELINE + CARD_NUM_OPTIONS_ARROW * CARD_MULT + tmp3
            ELSE 'DONE, BACK and the presets have no value
                PRINT AT tmp2 + 17 COLOR tmp3, "   "
            END IF
        END IF
    NEXT i
END

'PROCEDURE apply_options_preset: sets the options to the highlighted preset: the feature flags (FEATURE_FLAGS_ORIGINAL or
'   FEATURE_FLAGS_W_TOPIA), and the rest back to their defaults: both players HUM (and playing), their colors, the
'   speeds, the map and the victory settings
'PRECONDITIONS:
'   backtab_anim_frame is a preset option (borrowed; see above)
'RETURNS:
'   #feature_flags, absent_player, player_color, cursor_move_threshold, boat_move_threshold, map_number, score_to_win,
'   best_of_n_games
apply_options_preset:   PROCEDURE
    IF options_value_info(backtab_anim_frame) = OPTIONS_PRESET_ORIGINAL THEN
        #feature_flags = FEATURE_FLAGS_ORIGINAL
    ELSE
        #feature_flags = FEATURE_FLAGS_W_TOPIA
    END IF
    absent_player = NO_ABSENT_PLAYER
    GOSUB init_player_default_colors
    GOSUB init_move_thresholds
    GOSUB init_map_number
    GOSUB init_victory_settings
END

'PROCEDURE change_player_kind: changes the highlighted player option to the next of HUM, CPU and NON, round and round
'   (or the previous, for OPTIONS_INPUT_DECREMENT). NON is solo play (see absent_player): only one player can be NON, so
'   making one NON when the other already is puts the other back to HUM
'PRECONDITIONS:
'   backtab_anim_frame is a player option and seconds_left is OPTIONS_INPUT_TOGGLE, OPTIONS_INPUT_INCREMENT or
'   OPTIONS_INPUT_DECREMENT (borrowed; see above)
'RETURNS:
'   #feature_flags (the player's CPU bit, and the other's if it goes back to HUM), absent_player
change_player_kind: PROCEDURE
    'tmp1 is the option's player: 0 for PLAYER 1 (its feature flag is FEATURE_PLAYER_1_CPU), 1 for PLAYER 2
    IF options_value_info(backtab_anim_frame) = FEATURE_PLAYER_1_CPU THEN
        tmp1 = 0
    ELSE
        tmp1 = 1
    END IF

    'tmp2 is the player's kind now: 0 HUM, 1 CPU, 2 NON; then the new one
    IF absent_player = tmp1 THEN
        tmp2 = 2
    ELSEIF #feature_flags AND options_value_info(backtab_anim_frame) THEN
        tmp2 = 1
    ELSE
        tmp2 = 0
    END IF
    IF seconds_left = OPTIONS_INPUT_DECREMENT THEN
        tmp2 = tmp2 + 2 'back one, round and round
    ELSE
        tmp2 = tmp2 + 1
    END IF
    IF tmp2 >= 3 THEN
        tmp2 = tmp2 - 3
    END IF

    'start from HUM (no CPU bit, not absent), then make it the new kind
    #feature_flags = #feature_flags AND (NOT options_value_info(backtab_anim_frame))
    IF absent_player = tmp1 THEN
        absent_player = NO_ABSENT_PLAYER
    END IF
    IF tmp2 = 1 THEN
        #feature_flags = #feature_flags OR options_value_info(backtab_anim_frame)
    ELSEIF tmp2 = 2 THEN
        'if the other player was NON, this puts them back to HUM: their CPU bit was cleared when they became NON (above)
        absent_player = tmp1
    END IF
END

'PROCEDURE change_player_color: changes the highlighted color option's player to the next color in options_colors (or the
'   previous, for OPTIONS_INPUT_DECREMENT), skipping the other player's color, since boats' owners are found by their color
'PRECONDITIONS:
'   backtab_anim_frame is a color option and seconds_left is OPTIONS_INPUT_TOGGLE, OPTIONS_INPUT_INCREMENT or OPTIONS_INPUT_DECREMENT (borrowed; see above)
'RETURNS:
'   player_color for that player
change_player_color:    PROCEDURE
    'tmp1 is the player; tmp2 is the position of their color in options_colors
    tmp1 = options_value_info(backtab_anim_frame)
    tmp2 = 0
    FOR i = 0 TO (OPTIONS_N_COLORS - 1)
        IF options_colors(i) = player_color(tmp1) THEN
            tmp2 = i
        END IF
    NEXT i

    DO
        IF seconds_left = OPTIONS_INPUT_DECREMENT THEN
            IF tmp2 = 0 THEN
                tmp2 = OPTIONS_N_COLORS - 1
            ELSE
                tmp2 = tmp2 - 1
            END IF
        ELSE
            IF tmp2 = OPTIONS_N_COLORS - 1 THEN
                tmp2 = 0
            ELSE
                tmp2 = tmp2 + 1
            END IF
        END IF
    LOOP WHILE options_colors(tmp2) = player_color(tmp1 XOR 1)

    player_color(tmp1) = options_colors(tmp2)
END

'PROCEDURE update_options_preview: called once per frame on the options screen. on a color option, after
'   OPTIONS_PREVIEW_WAIT_FRAMES, the color block slides off the right edge, then the player's cursor moves in from there and
'   does a little dance back and forth in the value column (see options_preview_script_x), ending off the right edge; then
'   the fishing boat does the same, then the PT boat, then the cursor again. they move at the player's own cursor and boat speeds, the same way as in move_cursor,
'   and they're always in the player's current color, so changing it changes them right away. when the option isn't
'   highlighted anymore, its block slides back in from the right (or just appears, if that can't be seen)
'PRECONDITIONS:
'   the borrowed variables above are set (cur_y(0) is OPTIONS_PREVIEW_NONE to start)
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables; sprite OPTIONS_PREVIEW_SPRITE; the color block in #backtab
update_options_preview: PROCEDURE
    IF anim_frame_timer(1) = OPTIONS_PREVIEW_RETURNING THEN
        IF backtab_anim_frame <> anim_frame(1) THEN 'moved again: the block just appears, and on with the new option
            GOSUB end_options_preview
        ELSE
            GOSUB move_options_preview
            IF anim_frame(0) = 0 THEN 'the cursor or boat sliding off
                IF cur_x(0) = OPTIONS_PREVIEW_X_OFF THEN 'off: now the block slides in
                    current_form(0) = OPTIONS_PREVIEW_BLOCK
                    anim_frame(0) = 1
                    anim_frame_timer(0) = 0 'move points
                END IF
                GOSUB show_options_preview
            ELSEIF cur_x(0) = OPTIONS_PREVIEW_X_BLOCK THEN 'the block's back in place
                GOSUB end_options_preview
            ELSE
                GOSUB show_options_preview
            END IF
            RETURN
        END IF
    END IF

    IF options_kind(backtab_anim_frame) <> OPTIONS_KIND_COLOR OR backtab_anim_frame <> cur_y(0) THEN 'not on the previewed option (anymore)
        IF anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING OR anim_frame_timer(1) = OPTIONS_PREVIEW_POSING THEN
            GOSUB return_options_preview_block
            RETURN
        END IF
        IF cur_y(0) <> OPTIONS_PREVIEW_NONE THEN
            GOSUB hide_options_preview
        END IF
        IF options_kind(backtab_anim_frame) = OPTIONS_KIND_COLOR THEN 'newly highlighted: wait first
            cur_y(0) = backtab_anim_frame
            anim_frame_timer(0) = OPTIONS_PREVIEW_WAIT_FRAMES
        END IF
        RETURN
    END IF

    IF anim_frame_timer(1) = OPTIONS_PREVIEW_WAITING THEN
        anim_frame_timer(0) = anim_frame_timer(0) - 1
        IF anim_frame_timer(0) THEN
            RETURN
        END IF

        'start: the color block becomes the sprite, where it is, and slides off to the right (then the cursor moves in)
        anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING
        current_form(0) = OPTIONS_PREVIEW_BLOCK
        cur_x(0) = OPTIONS_PREVIEW_X_BLOCK
        anim_frame(0) = 0
        anim_frame(1) = 0 'the dance's first step, for the cursor after the block
        anim_frame_timer(0) = 0 'move points
        #backtab(OPTIONS_POS_FIRST_ROW + (backtab_anim_frame - backtab_anim_frame_timer) * 20 + 18) = 0
    END IF

    IF anim_frame_timer(1) = OPTIONS_PREVIEW_POSING THEN 'standing still for a while
        anim_frame_timer(0) = anim_frame_timer(0) - 1
        IF anim_frame_timer(0) = 0 THEN 'on with the dance (anim_frame_timer(0) is the move points again, from 0)
            anim_frame_timer(1) = OPTIONS_PREVIEW_DANCING
        END IF
        GOSUB show_options_preview
        RETURN
    END IF

    GOSUB move_options_preview

    'tmp1 is where it's going: off the right edge for the block, or the dance's step
    IF current_form(0) = OPTIONS_PREVIEW_BLOCK THEN
        tmp1 = OPTIONS_PREVIEW_X_OFF
    ELSE
        tmp1 = options_preview_script_x(anim_frame(1))
    END IF

    IF cur_x(0) = tmp1 THEN 'got there
        IF tmp1 = OPTIONS_PREVIEW_X_OFF THEN 'off the right edge: the next one moves in, from the dance's first step
            IF current_form(0) = FORM_CURSOR THEN
                current_form(0) = FORM_FISHING_BOAT
            ELSEIF current_form(0) = FORM_FISHING_BOAT THEN
                current_form(0) = FORM_PT_BOAT
            ELSE 'after the PT boat, or the block at the start
                current_form(0) = FORM_CURSOR
            END IF
            anim_frame(1) = 0
        ELSE 'the next step, maybe after posing
            IF options_preview_script_pose(anim_frame(1)) THEN
                anim_frame_timer(1) = OPTIONS_PREVIEW_POSING
                anim_frame_timer(0) = options_preview_script_pose(anim_frame(1))
            END IF
            anim_frame(1) = anim_frame(1) + 1
        END IF

        'face the way the next step goes
        IF options_preview_script_x(anim_frame(1)) < cur_x(0) THEN
            anim_frame(0) = 1
        ELSE
            anim_frame(0) = 0
        END IF
    END IF
    GOSUB show_options_preview
END

'PROCEDURE move_options_preview: moves the preview's sprite a pixel, left or right, once there are enough move points,
'   the same as move_cursor: the player's cursor speed for the block and the cursor, their boat speed for the boats
'PRECONDITIONS:
'   cur_y(0) is a color option; the preview's borrowed variables are set
'RETURNS:
'   cur_x(0)
move_options_preview:   PROCEDURE
    'tmp1 is the player, tmp2 is the threshold
    tmp1 = options_value_info(cur_y(0))
    IF current_form(0) = FORM_PT_BOAT OR current_form(0) = FORM_FISHING_BOAT THEN
        tmp2 = boat_move_threshold(tmp1)
    ELSE
        tmp2 = cursor_move_threshold(tmp1)
    END IF
    anim_frame_timer(0) = anim_frame_timer(0) + OPTIONS_PREVIEW_MOVE_POINTS
    IF anim_frame_timer(0) >= tmp2 THEN
        anim_frame_timer(0) = 0
        IF anim_frame(0) THEN
            cur_x(0) = cur_x(0) - 1
        ELSE
            cur_x(0) = cur_x(0) + 1
        END IF
    END IF
END

'PROCEDURE show_options_preview: puts the preview's sprite on its option's row, in the player's color (colors 8-15 have
'   their high bit in bit 12), facing the way it's moving like a boat in the game (see move_cursor)
'PRECONDITIONS:
'   cur_y(0) is a color option on the screen; the preview's borrowed variables are set
'RETURNS:
'   nothing
show_options_preview:   PROCEDURE
    'tmp1 is the player, tmp2 is the row's y, tmp3 is the card
    tmp1 = options_value_info(cur_y(0))
    tmp2 = (OPTIONS_POS_FIRST_ROW / 20 + cur_y(0) - backtab_anim_frame_timer) * 8 + 8
    IF current_form(0) = OPTIONS_PREVIEW_BLOCK THEN
        tmp3 = CARD_NUM_COLOR_BLOCK
    ELSE
        tmp3 = CARD_NUM_OPTIONS_PREVIEW + current_form(0)
    END IF
    IF player_color(tmp1) > 7 THEN
        SPRITE OPTIONS_PREVIEW_SPRITE, cur_x(0) + X_VISIBLE + X_NORMAL_SIZE, tmp2 + Y_NORMAL_SCALE + anim_frame(0) * Y_MIRROR_X, CARD_BASELINE + $1000 + (player_color(tmp1) AND 7) + tmp3 * CARD_MULT
    ELSE
        SPRITE OPTIONS_PREVIEW_SPRITE, cur_x(0) + X_VISIBLE + X_NORMAL_SIZE, tmp2 + Y_NORMAL_SCALE + anim_frame(0) * Y_MIRROR_X, CARD_BASELINE + player_color(tmp1) + tmp3 * CARD_MULT
    END IF
END

'PROCEDURE return_options_preview_block: the previewed option isn't highlighted anymore: whatever's on it (the cursor, a
'   boat, or the block) slides off to the right, then its block slides back in from off the right edge, if the option is
'   still on the screen (if not, the preview just ends)
'PRECONDITIONS:
'   the preview is dancing or posing
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables
return_options_preview_block:   PROCEDURE
    IF cur_y(0) < backtab_anim_frame_timer OR cur_y(0) >= backtab_anim_frame_timer + OPTIONS_N_ROWS OR cur_y(0) < options_menu_first(registered_command(1)) OR cur_y(0) >= options_menu_first(registered_command(1)) + options_menu_n(registered_command(1)) THEN 'not on the screen
        GOSUB end_options_preview
        RETURN
    END IF

    anim_frame_timer(1) = OPTIONS_PREVIEW_RETURNING
    anim_frame(1) = backtab_anim_frame 'the option highlighted now
    anim_frame_timer(0) = 0 'move points
    IF cur_x(0) = OPTIONS_PREVIEW_X_OFF THEN 'already off (between one and the next): just the block, sliding in
        current_form(0) = OPTIONS_PREVIEW_BLOCK
        anim_frame(0) = 1
    ELSE 'it slides off to the right first, from where it is
        anim_frame(0) = 0
    END IF
    GOSUB show_options_preview
END

'PROCEDURE end_options_preview: ends the preview, and draws the options again, so the block is back in place
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
end_options_preview:    PROCEDURE
    GOSUB hide_options_preview
    GOSUB draw_options
END

'PROCEDURE hide_options_preview: stops the color preview and hides its sprite (the color block comes back when the
'   options are drawn again)
'PRECONDITIONS:
'   none
'RETURNS:
'   nothing
'MODIFIES:
'   the preview's borrowed variables; sprite OPTIONS_PREVIEW_SPRITE
hide_options_preview:   PROCEDURE
    SPRITE OPTIONS_PREVIEW_SPRITE, 0, 0, 0
    anim_frame_timer(1) = OPTIONS_PREVIEW_WAITING
    cur_y(0) = OPTIONS_PREVIEW_NONE
END

'PROCEDURE change_options_number: changes the highlighted number option to its next value (or its previous, for
'   OPTIONS_INPUT_DECREMENT), cycling (see the OPTIONS_NUMBER_ constants)
'PRECONDITIONS:
'   backtab_anim_frame is a number option and seconds_left is OPTIONS_INPUT_TOGGLE, OPTIONS_INPUT_INCREMENT or OPTIONS_INPUT_DECREMENT (borrowed; see above)
'RETURNS:
'   cursor_move_threshold, boat_move_threshold (for a player), score_to_win, best_of_n_games or map_number
change_options_number:  PROCEDURE
    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_BEST_OF THEN 'not 1 at a time: 0 (off), 3, 5, 7, 9
        IF seconds_left = OPTIONS_INPUT_DECREMENT THEN
            IF best_of_n_games = 0 THEN
                best_of_n_games = 9
            ELSEIF best_of_n_games = 3 THEN
                best_of_n_games = 0
            ELSE
                best_of_n_games = best_of_n_games - 2
            END IF
        ELSE
            IF best_of_n_games = 9 THEN
                best_of_n_games = 0
            ELSEIF best_of_n_games = 0 THEN
                best_of_n_games = 3
            ELSE
                best_of_n_games = best_of_n_games + 2
            END IF
        END IF
        RETURN
    END IF

    'the rest go up or down by 1, from tmp1 to tmp2, cycling; tmp3 is the value
    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
        tmp1 = 0
        tmp2 = OPTIONS_SCORE_TO_WIN_MAX
        tmp3 = score_to_win
    ELSEIF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_MAP THEN
        tmp1 = 0
        tmp2 = N_MAPS - 1
        tmp3 = map_number
    ELSE
        tmp1 = MOVE_THRESHOLD_MIN
        tmp2 = MOVE_THRESHOLD_MAX
        IF options_value_info(backtab_anim_frame) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
            tmp3 = cursor_move_threshold(options_value_info(backtab_anim_frame) AND 1)
        ELSE
            tmp3 = boat_move_threshold(options_value_info(backtab_anim_frame) AND 1)
        END IF
    END IF

    IF seconds_left = OPTIONS_INPUT_DECREMENT THEN
        IF tmp3 = tmp1 THEN
            tmp3 = tmp2
        ELSE
            tmp3 = tmp3 - 1
        END IF
    ELSE
        IF tmp3 = tmp2 THEN
            tmp3 = tmp1
        ELSE
            tmp3 = tmp3 + 1
        END IF
    END IF

    IF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_SCORE_TO_WIN THEN
        score_to_win = tmp3
    ELSEIF options_value_info(backtab_anim_frame) = OPTIONS_NUMBER_MAP THEN
        map_number = tmp3
    ELSEIF options_value_info(backtab_anim_frame) < OPTIONS_NUMBER_BOAT_SPEED_1 THEN
        cursor_move_threshold(options_value_info(backtab_anim_frame) AND 1) = tmp3
    ELSE
        boat_move_threshold(options_value_info(backtab_anim_frame) AND 1) = tmp3
    END IF
END

'PROCEDURE get_options_input: gets this frame's input on the options screen, from either controller
'   keypad keys are checked first, then side buttons, then the disc (same decoding as move_cursor)
'PRECONDITIONS:
'   none
'RETURNS:
'   seconds_left (borrowed; see above): one of the OPTIONS_INPUT_ constants
get_options_input:  PROCEDURE
    GOSUB get_params_key_press
    IF key_pressed(0) = KEY_ENTER THEN
        seconds_left = OPTIONS_INPUT_DONE
        RETURN
    END IF
    IF key_pressed(0) = KEY_CLEAR THEN
        seconds_left = OPTIONS_INPUT_HELP
        RETURN
    END IF
    IF key_pressed(0) >= 1 AND key_pressed(0) <= 9 THEN
        seconds_left = OPTIONS_INPUT_JUMP + key_pressed(0)
        RETURN
    END IF
    seconds_left = OPTIONS_INPUT_NONE
    IF key_pressed(0) <> KEY_NOTHING THEN 'other keys (0) do nothing here
        RETURN
    END IF

    'tmp1 is both controllers' input
    tmp1 = CONT
    IF (tmp1 AND $E0) = SIDE_BUTTON_TOP OR (tmp1 AND $E0) = SIDE_BUTTON_LEFT_BOTTOM OR (tmp1 AND $E0) = SIDE_BUTTON_RIGHT_BOTTOM THEN
        'a side button on its own does nothing; it's only for going back and forth through values with the disc
        IF direction_offset_x(tmp1 AND $1F) < 0 THEN 'with disc left: the previous value (a hidden trick; it doesn't go back)
            seconds_left = OPTIONS_INPUT_DECREMENT
        ELSEIF direction_offset_x(tmp1 AND $1F) > 0 THEN 'with disc right: same as disc right
            seconds_left = OPTIONS_INPUT_INCREMENT
        END IF
    ELSEIF (tmp1 AND $E0) = 0 AND (tmp1 AND $1F) <> 0 THEN 'the disc
        IF direction_offset_y(tmp1 AND $1F) < 0 THEN
            seconds_left = OPTIONS_INPUT_UP
        ELSEIF direction_offset_y(tmp1 AND $1F) > 0 THEN
            seconds_left = OPTIONS_INPUT_DOWN
        ELSEIF direction_offset_x(tmp1 AND $1F) < 0 THEN
            seconds_left = OPTIONS_INPUT_PREV
        ELSEIF direction_offset_x(tmp1 AND $1F) > 0 THEN
            seconds_left = OPTIONS_INPUT_TOGGLE
        END IF
    END IF
END

'PROCEDURE options_help_screen: a full screen description of the highlighted option; any input goes back
'PRECONDITIONS:
'   backtab_anim_frame is the highlighted option (borrowed; see above), not DONE or BACK
'RETURNS:
'   nothing
options_help_screen:    PROCEDURE
    CLS

    'the option's text in options_help_text (see there for how it's laid out). #tmp_frame is borrowed as the index into it
    'first skip the options before it (j counts them): each string up to its HELP_TEXT_END (a shared one is just its 2
    'values), until the HELP_TEXT_END that ends the option. tmp1 is a position, HELP_TEXT_SHARED, or that end
    #tmp_frame = 0
    j = 0
    WHILE j < backtab_anim_frame
        tmp1 = options_help_text(#tmp_frame)
        #tmp_frame = #tmp_frame + 1
        WHILE tmp1 <> HELP_TEXT_END
            IF tmp1 = HELP_TEXT_SHARED THEN
                #tmp_frame = #tmp_frame + 2
            ELSE
                WHILE options_help_text(#tmp_frame) <> HELP_TEXT_END 'the string's characters
                    #tmp_frame = #tmp_frame + 1
                WEND
                #tmp_frame = #tmp_frame + 1 'its HELP_TEXT_END
            END IF
            tmp1 = options_help_text(#tmp_frame)
            #tmp_frame = #tmp_frame + 1
        WEND
        j = j + 1
    WEND

    'then print its strings: tmp1 is the screen position, tmp2 the character, tmp3 the color (the title's tan, then white)
    tmp3 = TAN
    tmp1 = options_help_text(#tmp_frame)
    #tmp_frame = #tmp_frame + 1
    WHILE tmp1 <> HELP_TEXT_END
        IF tmp1 = HELP_TEXT_SHARED THEN
            'shared lines: i is the position of the first of them; tmp2 is which ones; j is the index into options_help_shared
            i = options_help_text(#tmp_frame)
            tmp2 = options_help_text(#tmp_frame + 1)
            #tmp_frame = #tmp_frame + 2
            j = 0
            WHILE tmp2 > 0 'skip the sets before them, laid out the same way
                tmp1 = options_help_shared(j)
                j = j + 1
                WHILE tmp1 <> HELP_TEXT_END
                    WHILE options_help_shared(j) <> HELP_TEXT_END
                        j = j + 1
                    WEND
                    j = j + 1
                    tmp1 = options_help_shared(j)
                    j = j + 1
                WEND
                tmp2 = tmp2 - 1
            WEND
            tmp1 = options_help_shared(j)
            j = j + 1
            WHILE tmp1 <> HELP_TEXT_END
                tmp1 = tmp1 + i
                tmp2 = options_help_shared(j)
                j = j + 1
                WHILE tmp2 <> HELP_TEXT_END
                    #backtab(tmp1) = tmp2 * 8 + WHITE
                    tmp1 = tmp1 + 1
                    tmp2 = options_help_shared(j)
                    j = j + 1
                WEND
                tmp1 = options_help_shared(j)
                j = j + 1
            WEND
        ELSE
            tmp2 = options_help_text(#tmp_frame)
            #tmp_frame = #tmp_frame + 1
            WHILE tmp2 <> HELP_TEXT_END
                #backtab(tmp1) = tmp2 * 8 + tmp3
                tmp1 = tmp1 + 1
                tmp2 = options_help_text(#tmp_frame)
                #tmp_frame = #tmp_frame + 1
            WEND
        END IF
        tmp3 = WHITE
        tmp1 = options_help_text(#tmp_frame)
        #tmp_frame = #tmp_frame + 1
    WEND
    PRINT AT OPTIONS_POS_HELP_HINT COLOR TAN, "Press any to return"

    'wait for the CLEAR to be let go, then for any input, then for that to be let go
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT = 0
    GOSUB play_sound_click_over_music 'the title music is still playing
    DO
        GOSUB update_sfx
        WAIT
    LOOP WHILE CONT <> 0
END
