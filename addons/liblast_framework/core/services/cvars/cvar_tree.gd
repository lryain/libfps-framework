@tool
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
class_name CVarTree extends CVarDirectory

var file_path = "user://config.cvt"

#var file : FileAccess

static var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
static var uuid_map: Dictionary # maps uuids to CVars/CVarDirs



### overloading CVarDirectory's constructor
#func _init(directory_name: StringName, permissions: Core.LFPermissionFlags, description: String = "",\
		#uuid:= UUID.new([]), owner_uuid := UUID.new([], true), owner_name: String = "") -> void:
	## passing through all parameters
	#super(directory_name, permissions, description, uuid, owner_uuid, owner_name)
#
	## this makes all items added under the tree to bear it as a parent
	#self.parent_tree = self


func get_from_path(path:String):
	var path_hash: PackedByteArray = CVars.hash_path(path)

	# try the fast way first
	if hash_map.keys().has(path_hash):
		return hash_map[path_hash]

	# now the slow way
	path = path.split(".", false, 2)[0]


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
