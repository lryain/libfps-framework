@tool
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
class_name CVarTree

## Root directory of the tree. Analogous to a root directory in a Unix-like filesystem
var root_dir : CVarDirectory

## Where is the tree mounted in the CVar "filesystem"?
## The base tree is always mounted at root "" path, but overlay trees can be mounted at other directories like in "server.balance" possibly in "mods.your_mod"
var tree_root_path : String = ""

var file_path = "res://config.cvt"

## Stores hashed cvar paths mapped to Cvars directly for fast access
var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
var uuid_map: Dictionary # maps uuids to CVars/CVarDirs
var path_map: Dictionary # maps cvar_paths to CVars


static func hash_path(cvar_path:String) -> PackedByteArray:
	var sanitized_path : String = cvar_path.strip_edges().strip_escapes().rstrip('.').lstrip('.').to_lower()
	return sanitized_path.sha1_buffer()


func cvar_value_changed(value: Variant, cvar: CVar):
	print("Tree got info that Cvar value changed: ", cvar.cvar_path, " = ", cvar.value)


## High level method to create a cvar and insert it into the CVar tree
func create_cvar(path: String, permissions: Core.LFPermissionFlags):
	pass


## High level method to insert a new directory into the CVar tree
func create_cvar_directory(path: String, permissions: Core.LFPermissionFlags, description: String):
	pass


## High level method to move or rename a CVar or CVarDirectory
func move(source_path: String, destination_path: String):
	pass


## High level method to delete a CVar or CVar Directory
func delete(path: String, uuid := PackedByteArray()):
	pass


func get_from_path(path:String):
	var path_hash: PackedByteArray = CVarTree.hash_path(path)

	# try the fast way first
	if hash_map.keys().has(path_hash):
		return hash_map[path_hash]


func get_from_uuid(uuid: PackedByteArray):
	# try the fast way first
	if uuid_map.keys().has(uuid):
		return uuid_map[uuid]


func save_to_file(file_path : String = file_path):
	var file : FileAccess
	file = FileAccess.open(file_path, FileAccess.WRITE)

	var dict = self.to_dict()
	file.store_string(var_to_str(dict))
	var err = file.get_error()
	return err


static func load_from_file(file_path: String) -> CVarTree:
	var file : FileAccess
	file = FileAccess.open(file_path, FileAccess.READ)

	var dict = str_to_var(file.get_as_text())
	var err = file.get_error()
	if err != OK:
		return err
	file.close()

	return CVarTree.from_dict(dict)


static func from_dict(dict: Dictionary) -> CVarTree:
	var tree = CVarTree.new()
	tree.tree_root_path = dict.tree_root_path
	tree.root_dir = CVarDirectory.from_dict(tree, dict.root_dir)
	return tree


func to_dict() -> Dictionary:
	var dict : Dictionary

	dict["tree_root_path"] = tree_root_path
	dict["root_dir"] = root_dir.to_dict()
	return dict
