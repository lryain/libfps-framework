extends Label3D

@export var display_name := CVars.get_cvar("user/display_name")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# one time use - good if you just want to use in _ready() methods
	print("User display name is ", display_name.value)

	# automatically updating a property on any object
	display_name.link_property(self, &"text")

	# hooking code to run when valua chanes
	display_name.setter = func(value): print("User display name is now %s" % [value])
