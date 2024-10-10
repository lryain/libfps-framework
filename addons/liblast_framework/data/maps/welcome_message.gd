extends Label3D

@export var display_name := CVarRef.new("user.display_name", "67fcc86b-73293840-29404d0b-bafeb8e4-6628")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# one time use - good if you just want to use in _ready() methods
	print("User display name is ", display_name.value)

	# automatically updating a property on any object
	display_name.link_property(self, &"text")

	# hooking code to run when valua chanes
	display_name.setter = func(value): print("User display name is now %s" % [value])
