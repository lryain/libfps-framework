extends Label3D

# original path: other.message
@export var message := CVarRef.new("4f254283-1a510044-10404d0b-53418fcf-6628")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await message.ready
	text = message.value


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
