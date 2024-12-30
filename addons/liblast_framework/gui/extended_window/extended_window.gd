extends Window
class_name ExtendedWindow

## this is not default for some reason.
func _init(): 
	close_requested.connect(close_window)
	initial_position = WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
func close_window(): hide()
##
