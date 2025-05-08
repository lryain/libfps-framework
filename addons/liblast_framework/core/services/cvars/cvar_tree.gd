@tool
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
class_name CVarTree extends Resource

const FILE_EXTENSION = ".cvt" ## CVarTree

static var disable_file_access = true ## temporary override

## Root directory of the tree. Analogous to a root directory in a Unix-like filesystem
var root_dir : CVarDirectory

## Where is the tree mounted in the CVar "filesystem"?
## The base tree is always mounted at root "" path, but overlay trees can be mounted at other directories like in "server.balance" possibly in "mods.your_mod"
var is_enabled: bool = true ##- by default new CVar Trees are active, but can be deactivated to make them temporarily ineffective
var root_path : String = ""
var tree_name = "unnamed":
	set(value):
		tree_name = value
		if file_path.is_empty():
			file_path = CVars.config_paths[0].path_join(value)

var description = "unnamed cvar tree"
var uuid : UUID
var priority: int = 1000: ## cannot be negative priority used to order the tree stack (lower values put the tree lower in the tree stack. framework defaults has lowest possible priority)
	set(value):
		if value < 0:
			return false
		priority = value

var file_path = "" ## file path where this tree has been loaded from and should be saved to
var is_loading : bool = false ## True while the CVarTree is being actively deserialized
var is_dirty : bool = false
var save_interval := 5 #seconds
var last_saved_at : int # runtime seconds elapsed
var save_timer : SceneTreeTimer

## Stores hashed cvar paths mapped to Cvars directly for fast access
var uuid_map: Dictionary # maps uuids to CVars/CVarDirs
#var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
var path_map: Dictionary # maps cvar_paths to CVars

var cvar_directories : Array
var cvars : Array


static func hash_path(cvar_path:String) -> PackedByteArray:
	var sanitized_path : String = cvar_path.strip_edges().strip_escapes().rstrip('.').lstrip('.').to_lower()
	return sanitized_path.sha1_buffer()


func on_cvar_got_dirty(cvar: CVar) -> void:
	is_dirty = true
	if not is_loading:
		save_to_file()


func get_from_path(path:String):
	#var path_hash: PackedByteArray = CVarTree.hash_path(path)
	# try the fast way first
	#if hash_map.keys().has(path_hash):
		#return hash_map[path_hash]
	#print("Path map:", path_map)
	if path_map.keys().has(path):
		return path_map[path]
	#else:
		#push_error("Cannot find cvar by path: %s" % path)


func get_from_uuid(uuid: UUID):
	if uuid == null:
		return null
	# try the fast way first
	if uuid_map.keys().has(uuid.to_string()):
		return uuid_map[uuid.to_string()]
	else:
		return null


func save_to_file(file_path : String = file_path):
	if disable_file_access:
		return

	if is_loading:
		push_error("A CVarTree cannot be saved to file, while it has not finished loading yet!")
		return

	## To prevent a series of quick consecutive CVar value changes from hammering the storage medium
	## This method uses a SceneTreeTimer to enforce a minimum amount of time passing between saves
	if save_timer is SceneTreeTimer:
		if save_timer.time_left > 0:
			#print("Tree save interval didn't pass yet")
			return
		else:
			#print("Interval passed!")
			save_timer = null
			pass
	else:
		# Because the core services aren't exactly Nodes they don't have direct access to the sceene tree
		save_timer = Engine.get_main_loop().create_timer(save_interval)
		save_timer.timeout.connect(save_to_file)

	var file = FileAccess.open(file_path + FILE_EXTENSION, FileAccess.WRITE)

	if not file:
		push_error("CVarTree can't save to file: opened file handle is %s" % [file_path + FILE_EXTENSION, str(file)])
		return


	var dict = self.to_dict()
	file.store_string(var_to_str(dict))
	var err = file.get_error()

	#print("Tree saved")
	is_dirty = false
	return err


func _init():
	self.root_dir = CVarDirectory.new(self, "", "root directory")


## Adds a CVar to the tree
func add_cvar(cvar: CVar, parent_path : String = "") -> void:
	if not parent_path.is_empty():
		var parent_dir: CVarDirectory = get_from_path(parent_path)
		if parent_dir:
			parent_dir.add(cvar)
		else:
			cvar.parent_path = parent_path
	uuid_map[cvar.uuid] = cvar
	cvars.append(cvar)
	if not cvar.got_dirty.is_connected(on_cvar_got_dirty):
		cvar.got_dirty.connect(on_cvar_got_dirty.bind(cvar))
	#cvar.value_changed.connect(on_cvar_value_changed.bind(cvar))
	is_dirty = true
	#if not is_loading:
		#save_to_file()


func update_index() -> void:
	## recursive option
	#root_dir.update_path_map(true)

	## flat option

	#print("indexing uuid map")

	var dir_count := 0
	var cvar_count := 0
	var error_count := 0

	for uuid in uuid_map:
		var item = uuid_map[uuid]
		if item is CVarDirectory:
			if not cvar_directories.has(item):
				cvar_directories.append(item)
				#print("indexed CvarDirectory: ", item.directory_name)
				dir_count += 1
		elif item is CVar:
			if not cvars.has(item):
				cvars.append(item)
				#print("indexed CVar: ", item.cvar_name)
				cvar_count += 1
		else:
			push_error("Invalid item found in CvarTree during indexing: UUID: ", uuid, " item: ", str(item))
			error_count += 1


	#print("Found %d new CVarDirectories and %d new CVars with %d errors" % [dir_count, cvar_count, error_count])

	#print("populating path_map and hash_map with CVarDirectries")
	dir_count = 0
	for dir in cvar_directories:
		var path = (dir.parent_path + '.' + dir.directory_name).lstrip('.')
		path_map[path] = dir
		#hash_map[hash_path(path)] = dir
		dir_count += 1

	cvar_count = 0
	#print("populating path_map and hash_map with CVars")
	for cvar in cvars:
		var path = cvar.cvar_path
		if not path:
			path = (cvar.parent_path + '.' + cvar.cvar_name).lstrip('.')
		path_map[path] = cvar
		#hash_map[hash_path(path)] = cvar
		cvar_count += 1

	Logger.log("CVars: indexing finished. added %d CVarDirectories and %d CVars" % [dir_count, cvar_count], Logger.MessageType.INFO)


## Deltes a CVar from the tree (but it can be moved to a different tree)
func remove_cvar(cvar: CVar) -> void:
	uuid_map.erase(cvar.uuid)
	path_map.erase(cvar.cvar_path)
	#hash_map.erase(hash_path(cvar.cvar_path))
	cvar.got_dirty.disconnect(on_cvar_got_dirty.bind(cvar))
	cvar.parent_directory.delete(cvar)
	cvars.erase(cvar)
	is_dirty = true
	if not is_loading:
		save_to_file()

## Crates an override to a selected CVar and adds it to the tree
func override_cvar(original : CVar, override_value: Variant) -> void:
	if original == null:
		push_error("Attempting to override a CVar but original is ", original)
		return
	var override: CVar = original.get_override()
	override.value = override_value
	add_cvar(override)


static func load_from_file(file_path: String) -> CVarTree:
	if disable_file_access:
		return

	var file : FileAccess
	file = FileAccess.open(file_path + FILE_EXTENSION, FileAccess.READ)

	var dict = str_to_var(file.get_as_text())

	if dict is not Dictionary:
		push_error("Failed to deserialize a dictionary from the file")
		return null

	var err = file.get_error()
	if err != OK:
		return err
	file.close()
	var tree := CVarTree.from_dict(dict)

	tree.update_index()

	tree.is_loading = false
	return tree


static func from_dict(dict: Dictionary) -> CVarTree:
	var tree = CVarTree.new()
	tree.is_loading = true

	tree.is_enabled = dict.is_enabled
	tree.root_path = dict.root_path
	tree.tree_name = dict.tree_name
	tree.description = dict.description
	tree.priority = dict.priority
	tree.uuid = UUID.from_string(dict.uuid)

	# TODO replace recursive parsing with iterative one
	tree.root_dir = CVarDirectory.from_dict(tree, dict.root_dir)
	return tree


func to_dict() -> Dictionary:
	var dict : Dictionary
	dict["is_enabled"] = is_enabled
	dict["root_path"] = root_path
	dict["tree_name"] = tree_name
	dict["description"] = description
	dict["priority"] = priority
	dict["uuid"] = str(uuid)

	# TODO replace recursive serialization with iterative one
	#dict["root_dir"] = root_dir.to_dict()
	#return dict
	var cvd_array = []
	for i in cvar_directories:
		cvd_array.append(i.to_dict())

	var cv_array = []
	for i in cvars:
		cv_array.append(i.to_dict())

	#dict["cvar_directories"] = cvd_array
	dict["cvars"] = cv_array

	return dict
