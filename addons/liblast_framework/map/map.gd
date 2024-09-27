## The container object for the map.
extends Node3D
class_name Map

@export var content_uuid : UUID
@export var metadata : ContentMetadata

static var map_scene_files : Dictionary # name : file_path

#func _ready():
	#metadata.map_hash = hash(self)

static var map_search_paths = [
	"res://addons/liblast_framework/data/maps",
	"res://data/maps",
]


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


#static func find_map(what:String):
	#for i in map
