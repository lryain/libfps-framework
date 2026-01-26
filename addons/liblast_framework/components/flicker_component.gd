class_name FlickerComponent
extends EntityComponent

var light : Light3D

#@export var noise : FastNoiseLite

@export var enabled: bool = true
@export var playhead_offset: float = 0.0
@export var time_factor: float = 50.0
var playhead: float = 0.0

var on: bool = true

func _init_state(state):
	state = Entity.State.new(self)
	state.add_attribute("ebd", &"enabled", Entity.Attribute.Type.BOOL)
	state.add_attribute("phd", &"playhead", Entity.Attribute.Type.FLOAT)
	find_parent_light()
	if not is_instance_valid(light):
		push_error("FlickerComponent couldn't find suitable Light3D to control!")
	else:
		Log.log("FlickerComponent is controlling %s" % light.name, Log.Type.SUCCESS)


func find_parent_light() -> void:
	light = host_entity as Light3D
	if not is_instance_valid(light):
		light = get_parent() as Light3D
	if not is_instance_valid(light):
		if is_instance_valid(get_parent()):
			for i in get_parent().get_children(true):
				if i is Light3D:
					light = i

func _process_tick(delta : float, tick : int, tick_msec: int):
	if not enabled:
		return

	playhead = float(tick_msec) / time_factor + playhead_offset
	on = (sin(playhead) + sin(playhead * 1.34) * 0.4 + cos(playhead * 0.73) * 0.7 + cos(playhead * 0.32) + sin(playhead* 2.6) * 0.15 + sin(playhead * 1.8) * 0.23) > 0.5
	
	if not is_instance_valid(light):
		find_parent_light()
	
	if light:
		#Log.log("%s FlickerComponent process_tick called" % self.name)
		if light.visible != on:
			light.visible = on
