## The container object for the map.
extends Node3D
class_name Map

@export var content_uuid: UUID
@export var metadata: ContentMetadata
@export var preview_camera: PreviewCamera
@export var game_mode: GameMode

var global_radio = RadioChannel.new()

var debug_render_mode: CVarRef


func get_spawn_transform() -> Transform3D:
	var available_spawnpoints: Array
	available_spawnpoints = get_tree().get_nodes_in_group(&"spawnpoints").filter(func(x): return x.is_available)
	assert(available_spawnpoints.is_empty() == false, "Map tried to get availabel spawnpoints but there were none found")
	return available_spawnpoints.pick_random().get_global_transform()


func _set_debug_render_mode(value):
	get_viewport().debug_draw = value
	Logger.log("Map: setting Viewport Debug Draw mode to %s " %\
			str(value as RenderingServer.ViewportDebugDraw), Logger.MessageType.INFO)


func _ready():
	debug_render_mode = CVarRef.new("debug.render_mode", null, RenderingServer.ViewportDebugDraw.VIEWPORT_DEBUG_DRAW_DISABLED)
	debug_render_mode.setter = _set_debug_render_mode

	for spawnpoint in get_tree().get_nodes_in_group(&"spawnpoints"):
		spawnpoint.map = self


func _init():
	global_radio.channel_id = 0
	global_radio.channel_name = str(name) + "global chat"
	global_radio.welcome_message = "welcome!"
