## CVarDirectory - a container for CVars and other CVarDirectories, used to build a hierarchy
@tool
class_name CVarDirectory extends Resource
var directory_name : StringName
var description : String
var parent_tree : CVarTree
var parent_directory : CVarDirectory:
	set(value):
		if parent_directory == value:
			return
		parent_directory = value
		self.parent_path = parent_directory.get_current_path()
		if contents.is_empty():
			return
		#Logger.log("CVD %s parent dir changeed, updating contents..." % directory_name, Logger.MessageType.INFO)
		for item in contents.keys():
			#Logger.log("Updating %s" % item, Logger.MessageType.INFO)
			#Logger.log("Old path: " + contents[item].parent_path, Logger.MessageType.INFO)
			contents[item].parent_path = get_current_path()
			contents[item].parent_tree = self.parent_tree
			#Logger.log("New path: " + contents[item].parent_path, Logger.MessageType.INFO)

var parent_path : String
var contents : Dictionary
var uuid : UUID
var owner_uuid : UUID
var owner_name : String


func _init(parent_tree: CVarTree, directory_name: StringName, description: String = "",\
		uuid:= UUID.new([]), owner_uuid := UUID.new([], true), owner_name: String = "") -> void:
	self.directory_name = directory_name
	self.description = description
	self.uuid = uuid
	self.owner_uuid = owner_uuid
	self.owner_name = owner_name
	self.parent_tree = parent_tree


## method used to add contents to a CVD in-line
## for example: `var cvd = CVarDirectory.new().with([my_cvars])`
func with(what) -> CVarDirectory:
	add(what)
	return self


func add(what):
	var items : Array
	if what is Array:
		items = what
	else:
		items = [what]
	for item in items:
		item.parent_directory = self
		item.parent_path = get_current_path()
		item.parent_tree = parent_tree
		#print("parent_tree: ", parent_tree)
		if item is CVar:
			contents[item.cvar_name] = item
			var path = (item.parent_path + '.' + item.cvar_name).lstrip('.')
			parent_tree.path_map[path] = item
			#parent_tree.hash_map[CVarTree.hash_path(path)] = item
		elif item is CVarDirectory:
			contents[item.directory_name] = item
			var path = (item.parent_path + '.' + item.directory_name).lstrip('.')
			#item.update_content_paths()
			parent_tree.path_map[path] = item
			#parent_tree.hash_map[CVarTree.hash_path(path)] = item
		else:
			push_error("Can't add %s to CVarDirectory %s" % [str(item), self.directory_name])
			return


#func update_path_map(is_tree_root:bool = false):
	#if not parent_directory and not is_tree_root:
		#print("Skipping path map update for CVarDir %s, as parent dir is %s" % [str(self), str(parent_directory)])
		#return
#
	#var path = get_current_path()
	#parent_tree.path_map[path] = self
	#parent_tree.hash_map[CVarTree.hash_path(path)] = self
#
	#if contents.is_empty():
		#return
	#for i in contents:
		#update_path_map()


# if the parent path of the directory is changed, that means all the contents of the directory might have invalid paths now
#func update_content_paths():
	#if contents.is_empty():
		#return
#
	#for item in contents.keys():
		#if contents[item] is CVar:
			#item.parent_path = get_current_path() + "." + item.cvar_name
		#elif contents[item] is CVarDirectory:
			#item.parent_path = get_current_path() + "." + item.directory_name # this is gonna trigger recursive updates
		#else:
			#Logger.log(["CVarDirectory: found invalid entry: ", var_to_str(item)], Logger.MessageType.ERROR)


func delete(what):
	if what is CVar:
		if contents.has(what.cvar_name):
			if contents[what.cvar_name] == what:
				contents.erase(what.cvar_name)
	elif what is CVarDirectory:
		if contents.has(what.directory_name):
			if contents[what.directory_name] == what:
				contents.erase(what.directory_name)
	else:
		push_error("Can't delete %s from CVarDirectory %s but it's unidentified" % [str(what), self.directory_name])


func get_current_path() -> String:
	if parent_directory:
		parent_path = parent_directory.get_current_path()

	return (parent_path + '.' + directory_name).lstrip('.')


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["name"] = directory_name
	dict["uuid"] = str(uuid)
	if is_instance_valid(parent_directory):
		dict["parent_dir_uuid"] = str(parent_directory.uuid)
	if is_instance_valid(parent_directory):
		dict["parent_path"] = parent_directory.get_current_path()
	if is_instance_valid(owner_uuid):
		dict["owner_uuid"] = str(owner_uuid)
	if owner_name:
		dict["owner_name"] = owner_name

	dict["description"] = description
	dict["contents"] = {}

	#if contents.is_empty():
	return dict

	#for i in contents.keys():
		#dict.contents[i] = contents[i].to_dict()
#
	#return dict


static func from_dict(parent_tree: CVarTree, dict: Dictionary) -> CVarDirectory:
	assert(dict.keys().has("type"), "Deserializing a CVarDirectory from an invalid dict")
	assert(dict.type == CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR, "Deserializing a CVarDirectory from an invalid dict")

	match dict.version:
		0:
			return _deserialize_version_0(parent_tree, dict)
		_:
			push_error("Attempting to deserialize a CVarDirectory from an unsuppported format %s" % dict.version)
			return null

## Reconstructs a CVarDirectory (and it's contents) from a serialized form
static func _deserialize_version_0(parent_tree: CVarTree, dict) -> CVarDirectory:

	# instantiate the class we're reconstructing here and pass some basic parameters
	var dir := CVarDirectory.new(\
			parent_tree,
			dict.name,
			dict.description)

	# restore the dir's UUID
	dir.uuid = UUID.from_string(dict["uuid"])
	# also UUID of the dir's owner
	dir.owner_uuid = UUID.from_string(dict["owner_uuid"])

	# prepare to deserielizing the dir contents
	dir.contents = {}


	#if dict.contents.is_empty():
	return dir # skip empty contents

	# cycle through each item
	#for i in dict.contents.keys():
		#match dict.contents[i].type: # treat CVars and CVarDirectiories differently
			#CVars.CVAR_OBJECT_TYPE.TYPE_CVAR:
				#var cvar = CVar.from_dict(parent_tree, dict.contents[i]) #CVars don't recurse here
				#cvar.parent_directory = dir
				#dir.contents[i] = cvar
			#CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR:
				#var cvar_dir = CVarDirectory.from_dict(parent_tree, dict.contents[i]) # RECURSION
				#cvar_dir.parent_directory = dir
				#dir.contents[i] = cvar_dir
#
	#return dir # returning from RECURSION
