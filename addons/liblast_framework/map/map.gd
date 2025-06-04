## The container object for the map.
extends Node3D
class_name Map

@export var content_uuid : UUID
@export var metadata : ContentMetadata
@export var preview_camera : PreviewCamera
@export var game_mode : GameMode

var global_radio = RadioChannel.new()

@onready var _debug_render_mode = CVarRef.new("debug.render_mode", null, RenderingServer.ViewportDebugDraw.VIEWPORT_DEBUG_DRAW_DISABLED)


func _set_debug_render_mode(value):
	get_viewport().debug_draw = value
	Logger.log("Map: setting Viewport Debug Draw mode to %s " %\
			str(RenderingServer.ViewportDebugDraw[value]), Logger.MessageType.INFO)


func _init():
	_debug_render_mode.setter = _set_debug_render_mode


	global_radio.channel_id = 0
	global_radio.channel_name = str(name) + "global chat"
	global_radio.welcome_message = "welcome!"
