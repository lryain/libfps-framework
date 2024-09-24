## The container object for the map.
extends Node3D
class_name Map

@export var content_uuid : UUID
@export var metadata : ContentMetadata
@export var preview_camera : PreviewCamera

@export var game_mode : GameMode

var global_radio = RadioChannel.new()

func _init():
	global_radio.channel_id = 0
	global_radio.channel_name = str(name) + " global chat"
	
	global_radio.welcome_message = "
	welcome! please be nice and have fun!.
	For more info: <link>
	"
	
	#metadata.map_hash = hash(self)
