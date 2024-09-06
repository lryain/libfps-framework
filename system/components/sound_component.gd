class_name AudioComponent
extends AudioStreamPlayer3D
@export var streams : Array[AudioStream]
var target : Node3D




func _ready():
<<<<<<< Updated upstream:src/core_prototype/system/components/sound_component.gd
	target = get_node_or_null(get_parent().get_path())
	if target is Mover:
		target.connect("start_reached", start)
		target.connect("target_reached", finished)
	
func start():
	stream = streams[0]
	play()
=======
	pass
	
func start():
	pass
>>>>>>> Stashed changes:src/game/core/system/components/sound_component.gd

func finished():
	pass
