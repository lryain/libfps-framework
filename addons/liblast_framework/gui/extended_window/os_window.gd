# TODO can be integrated into ExtendedWindow

class_name OSWindow
extends ExtendedWindow

# Can't change "force_native" while a window is displayed.
func _init(): super() ; hide() ; force_native = true
func _ready(): show()
