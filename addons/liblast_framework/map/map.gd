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

var global_radio = RadioChannel.new()


static func _static_init() -> void:
	Logger.log("STATIC Map.gd - discovering maps", Logger.MessageType.INFO)
	discover_maps()
	Logger.log("Discovered maps:")
	print(map_scene_files)


static func discover_maps():
	for i in map_search_paths:
		if not DirAccess.dir_exists_absolute(i):
			continue
		for j in DirAccess.get_files_at(i):
			if j.ends_with(".tscn"):
				map_scene_files[j.trim_suffix(".tscn")] = i.path_join(j)


static func find_map(searched_map_name : String):
	var matches : Dictionary #  map_path : similarity

	var best_match_map : String = ""
	var best_match_score : float = -1

	for map_name in map_scene_files.keys():
		var score = searched_map_name.similarity(map_name)
		matches[map_name] = score
		if best_match_score < score:
			best_match_score = score
			best_match_map = map_name

	Logger.log("Find Map matches: %s" % str(matches), Logger.MessageType.SUCCESS)


	if best_match_score == 0:
		return ERR_DOES_NOT_EXIST
		Logger.log("No matching map found for \"%s\"" % str(searched_map_name), Logger.MessageType.ERROR)

	return map_scene_files[best_match_map]


func _init():
	global_radio.channel_id = 0
	global_radio.channel_name = str(name) + "global chat"
	global_radio.welcome_message = "
	welcome! please be nice and have fun!.
	For more info: <link>
	"
