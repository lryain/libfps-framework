class_name AudioComponent
extends AudioStreamPlayer3D
@export var streams : Array[AudioStream]
var target : Node3D




func _ready():
	target = get_node_or_null(get_parent().get_path())
	if target is Mover:
		target.connect("start_reached", start)
		target.connect("target_reached", finished)
	
func start():
	pass
	
func finished():
	pass
