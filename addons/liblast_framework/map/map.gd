## The container object for the map.
extends Node3D
class_name Map

static var map_scene_files : Dictionary # name : file_path
static var map_search_paths = [
	"res://addons/liblast_framework/data/maps",
	"res://data/maps",
	"user://data/maps",
]

@export var content_uuid : UUID
@export var metadata : ContentMetadata
@export var preview_camera : PreviewCamera
@export var game_mode : GameMode

static func _static_init() -> void:
	print("STATIC Map.gd - discovering maps")
	discover_maps()
	print("Discovered maps:")
	print(map_scene_files)


static func discover_maps():
	for i in map_search_paths:
		if not DirAccess.dir_exists_absolute(i):
			continue
		for j in DirAccess.get_files_at(i):
			if j.ends_with(".tscn"):
				map_scene_files[j.trim_suffix(".tscn")] = i.path_join(j)

@export var game_mode : GameMode

var global_radio = RadioChannel.new()


func _init():
	global_radio.channel_id = 0
	global_radio.channel_name = str(name) + " global chat"
	

	global_radio.welcome_message = "
	welcome! please be nice and have fun!.
	For more info: <link>
	"
