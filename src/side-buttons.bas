'input processing for side buttons

'PROCEDURE get_side_button_state:
'PRECONDITIONS:
    'p is set
'POSTCONDITIONS:
    'NONE
'PARAMETERS:
    'cont_input: item-per-player array
'RETURNS:
    'side_button_state (for p index)
get_side_button_state:    PROCEDURE
    side_button_state(p) = cont_input(p) AND $E0
END
