class_name MapDiscovery
extends CoreService

static var map_scene_files: Dictionary # name : file_path
static var map_search_paths = [
	"res://addons/liblast_framework/data/maps",
	"res://data/maps",
	"user://data/maps",
]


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


func discover_maps():
	for path in map_search_paths:
		if not DirAccess.dir_exists_absolute(path):
			Logger.log("Path %s does not exist" % path, Logger.MessageType.WARNING)
			continue
		for file in ResourceLoader.list_directory(path):
			if file.ends_with(".tscn"):
				Logger.log("Found map %s/%s" % [path,file.trim_suffix(".tscn")], Logger.MessageType.SUCCESS)
				map_scene_files[file.trim_suffix(".tscn")] = path.path_join(file)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Logger.log("Discovering maps...", Logger.MessageType.INFO)
	discover_maps()
	#Logger.log(["Discovered maps:", map_scene_files], Logger.MessageType.INFO)

	super()
