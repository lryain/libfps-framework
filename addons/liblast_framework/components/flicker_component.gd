class_name FlickerComponent
extends EntityComponent

var light : Light3D

#@export var noise : FastNoiseLite

@export var enabled: bool = true
@export var playhead: float = 0.0


func _init_state(state):
	state = Entity.State.new(self)
	state.add_attribute("ebd", &"enabled", Entity.Attribute.Type.BOOL)
	state.add_attribute("phd", &"playhead", Entity.Attribute.Type.FLOAT)
	light = host_entity as Light3D
	if not is_instance_valid(light):
		light = get_parent() as Light3D
	if not is_instance_valid(light):
		if is_instance_valid(get_parent()):
			for i in get_parent().get_children(true):
				if i is Light3D:
					light = i
	if not is_instance_valid(light):
		push_error("FlickerComponent couldn't find suitable Light3D to control!")
	else:
		Log.log("FlickerComponent is controlling %s" % light.name, Log.Type.SUCCESS)


func _process_tick(delta : float, tick : int, tick_msec: int):
	if not enabled:
		return

	playhead = float(tick_msec) / 50.0
	enabled = (sin(playhead) + sin(playhead * 1.34) * 0.4 + cos(playhead * 0.73) * 0.7 + cos(playhead * 0.32) + sin(playhead* 2.6) * 0.15 + sin(playhead * 1.8) * 0.23) > 0.5

	if light:
		light.visible = enabled
