extends Label3D

@export var display_name := CVarRef.new("user.display_name", "67fcc86b-73293840-29404d0b-bafeb8e4-6628")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# one time use  (makes sense when only used in _ready)
	#text = display_name.value

	display_name.link_property(self, &"text")

	display_name.setter = func(value): print("welcome message is now %s" % [value])

	# hooking code to run when valua chanes
	#display_name.setter = func(x): text = str(x);
#
	## setting up automatic updating of a property (with implicit type conversion)
	#test.link_property(self, &"text")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass #text = str(base_damage.value)
