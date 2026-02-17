class_name FlickerComponent
extends EntityComponent

var light : Light3D

#@export var noise : FastNoiseLite

@export var enabled: bool = true
@export var playhead_offset: float = 0.0
@export var time_factor: float = 50.0
@export_range(0,10.0, 0.005, "prefer_slider") var smoothness: float = 2.0
var playhead: float = 0.0

var _on: bool = true
var _light_energy_multiplier: float = 1.0
var _initial_light_energy: float = -1.0 ## lower than 0 means it has not been set yet

@onready var min_smoothness := CVarRef.new("client.accessibility.flashing.min_smoothness", "a5eb8f04-b9a75b38-f3b930a5-52929f24-6628", 10.0)
@onready var min_time_factor := CVarRef.new("client.accessibility.flashing.min_time_factor", "86b5d8f0-91a75b38-f3b930a5-a9dc91b8-6628", 1.0)
@onready var disabled := CVarRef.new("client.accessibility.flashing.disabled", "03eb4685-5ba45b38-f3b930a5-a7dc91b8-6628", true)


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
	if is_instance_valid(host_entity):
		light = host_entity as Light3D
	if not is_instance_valid(light):
		light = get_parent() as Light3D
	if not is_instance_valid(light):
		for i in get_parent().get_children(true):
				if i is Light3D:
					light = i


func _process_tick(delta : float, tick : int, tick_msec: int):
	if not enabled or disabled.value == true:
		return

	if not is_instance_valid(light):
		find_parent_light()
	# skip processing if there's no light to control
	if not is_instance_valid(light):
		return

	if _initial_light_energy < 0.0:
		_initial_light_energy = light.light_energy

	playhead = float(tick_msec) / max(time_factor, min_time_factor.value) + playhead_offset

	if is_zero_approx(max(smoothness, min_smoothness.value)):
		# binary version of flicker
		_on = (sin(playhead) + sin(playhead * 1.34) * 0.4 + cos(playhead * 0.73) * 0.7 + cos(playhead * 0.32) + sin(playhead* 2.6) * 0.15 + sin(playhead * 1.8) * 0.23) > 0.5
	else:
		# variable-smoothness version of flicker
		_light_energy_multiplier = smoothstep(0.5 - max(smoothness, min_smoothness.value) / 2.0, 0.5 + max(smoothness, min_smoothness.value) / 2.0,\
		 (sin(playhead) + sin(playhead * 1.34) * 0.4 + cos(playhead * 0.73) * 0.7 + cos(playhead * 0.32) + sin(playhead* 2.6) * 0.15 + sin(playhead * 1.8) * 0.23)\
		)

	if is_zero_approx(max(smoothness, min_smoothness.value)):
		#Log.log("%s FlickerComponent process_tick called" % self.name)
		if light.visible != _on:
			light.visible = _on
		light.light_energy = _initial_light_energy
	else:
		light.visible = true
		light.light_energy = _initial_light_energy * _light_energy_multiplier
