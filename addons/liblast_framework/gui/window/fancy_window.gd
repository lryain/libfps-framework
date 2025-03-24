class_name FancyWindow
extends Window


## this is not default for some reason.
func _init():
	close_requested.connect(close_window)


func close_window():
	hide()
