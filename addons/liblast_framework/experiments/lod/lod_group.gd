extends Node3D

enum LodTransitionMode {POP, FADE}

var lod_levels: int = 0

var lod_level_meshinstances: Dictionary[int, Array]

var lod_transition_distances: Array[float]

var lod_crossfade_mode: LodTransitionMode


func set_up_visibility_parents():
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
