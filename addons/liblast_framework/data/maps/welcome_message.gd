extends Label3D

@export var test := CVarRef.new("user.test", "1f3be284-29d7d1ca-10404d0b-aa7c96a6-6628")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# one time use  (makes sense when only used in _ready)
	text = str(test.value)

	# hooking code to run when valua chanes
	test.setter = func(x): text = str(x);

	# setting up automatic updating of a property (with implicit type conversion)
	test.link_property(self, &"text")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass #text = str(base_damage.value)
