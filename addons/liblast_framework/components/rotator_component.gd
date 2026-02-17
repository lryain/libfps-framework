class_name RotatorComponent
extends EntityComponent

@export var node : Node3D

#@export var noise : FastNoiseLite

@export var enabled: bool = true
@export var playhead_offset: float = 0.0
@export var time_factor: float = 50.0
@export var speed: float = 10.0
@export var axis: Vector3 = Vector3.FORWARD

var _initial_rotation: Vector3 = Vector3.ZERO

var playhead: float = 0.0

var on: bool = true

func _init_state(state):
	state = Entity.State.new(self)
	state.add_attribute("ebd", &"enabled", Entity.Attribute.Type.BOOL)
	state.add_attribute("phd", &"playhead", Entity.Attribute.Type.FLOAT)
	find_parent_node3d()
	if not is_instance_valid(node):
		push_error("RotatorComponent couldn't find suitable Node3D to spin!")
	else:
		Log.log("RotatorComponent is controlling %s" % node.name, Log.Type.SUCCESS)
	if node:
		_initial_rotation = node.rotation


func find_parent_node3d() -> void:
	node = host_entity as Node3D
	if not is_instance_valid(node):
		node = get_parent() as Node3D
	if not is_instance_valid(node):
		if is_instance_valid(get_parent()):
			for i in get_parent().get_children(true):
				if i is Node3D:
					node = i


func _process_tick(delta : float, tick : int, tick_msec: int):
	if not enabled:
		node.rotation = _initial_rotation
		return

	#playhead = float(tick_msec) / time_factor + playhead_offset
	#on = (sin(playhead) + sin(playhead * 1.34) * 0.4 + cos(playhead * 0.73) * 0.7 + cos(playhead * 0.32) + sin(playhead* 2.6) * 0.15 + sin(playhead * 1.8) * 0.23) > 0.5

	if not is_instance_valid(node):
		find_parent_node3d()
	else:
		node.rotate_object_local(axis, delta * speed)
