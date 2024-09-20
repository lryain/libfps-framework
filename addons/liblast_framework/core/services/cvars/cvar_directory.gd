## CVarDirectory - a container for CVars and other CVarDirectories, used to build a hierarchy
@tool
class_name CVarDirectory extends Resource
var directory_name : StringName
var parent_directory : CVarDirectory
var description : String
var permissions: Core.LFPermissionFlags
var contents : Dictionary
var uuid : UUID#:
	#set(value):
		#if not is_instance_valid(uuid):
			#uuid = value
		#else:
			#push_warning("Cannot alter CVarDirectory's UUID")
			#return
var owner_uuid : UUID#:
	#set(value):
		#if not is_instance_valid(uuid):
			#uuid = value
		#else:
			#push_warning("Cannot alter CVarDirectory owner's UUID")
			#return
var owner_name : String

#func _init(cvar_name: StringName = &"", default_value: Variant = "", description: String = "",\
		#owner_uuid := UUID.new(), owner_name: String = "", derive_type: bool = true,\
		#custom_type : Variant.Type = Variant.Type.TYPE_NIL) -> void:


func _init(directory_name: StringName, permissions: Core.LFPermissionFlags, description: String = "",\
		uuid:= UUID.new([]), owner_uuid := UUID.new([], true), owner_name: String = "") -> void:
	self.directory_name = directory_name
	self.permissions = permissions
	self.description = description
	self.uuid = uuid
	self.owner_uuid = owner_uuid
	self.owner_name = owner_name


func add(what):
	var items : Array
	if what is Array:
		items = what
	else:
		items = [what]
	for item in items:
		if item is CVar:
			contents[item.cvar_name] = item
			item.parent_directory = self
		elif item is CVarDirectory:
			contents[item.directory_name] = item
			item.parent_directory = self
		else:
			printerr("Can't attach %s to CVarDirectory %s" % [str(item), self.directory_name])


func get_path() -> String:
	var path : String
	if parent_directory:
		path = parent_directory.get_path() + '.' + directory_name
	else:
		path = directory_name
	print("get_path says: ", path)
	return path


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["name"] = directory_name
	dict["uuid"] = uuid.uuid.hex_encode()
	dict["permissions"] = permissions
	if is_instance_valid(parent_directory):
		dict["parent_dir_uuid"] = parent_directory.uuid.uuid.hex_encode()
	if is_instance_valid(parent_directory):
		dict["parent_path"] = parent_directory.get_path()
	if is_instance_valid(owner_uuid):
		dict["owner_uuid"] = owner_uuid.uuid.hex_encode()
	if owner_name:
		dict["owner_name"] = owner_name

	dict["description"] = description
	dict["contents"] = {}

	if contents.is_empty():
		return dict

	for i in contents.keys():
		dict.contents[i] = contents[i].to_dict()

	return dict


static func from_dict(dict: Dictionary) -> CVarDirectory:
	assert(dict.keys().has("type"), "Deserializing a CVarDirectory from an invalid dict")
	assert(dict.type == CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR, "Deserializing a CVarDirectory from an invalid dict")

	match dict.version:
		0:
			return _deserialize_version_0(dict)
		_:
			push_error("Attempting to deserialize a CVarDirectory from an unsuppported format %s" % dict.version)
			return null

## Reconstrudctis a CVarDirecotry (and it's contents) from a serialized form
static func _deserialize_version_0(dict) -> CVarDirectory:

	# instantiate the class we're reconstructing here and pass some basic parameters
	var dir := CVarDirectory.new(\
			dict.name,
			dict.permissions as Core.LFPermissionFlags,
			dict.description)

	# restore the dir's UUID
	dir.uuid = UUID.new(dict["uuid"].hex_decode())
	# also UUID of the dir's owner
	dir.owner_uuid = UUID.new(dict["owner_uuid"].hex_decode())

	# prepare to deserielizing the dir contents
	dir.contents = {}

	if dict.contents.is_empty():
		return dir # skip empty contents

	# cycle through each item
	for i in dict.contents.keys():
		match dict.contents[i].type: # treat CVars and CVarDirectiories differently
			CVars.CVAR_OBJECT_TYPE.TYPE_CVAR:
				var cvar = CVar.from_dict(dict.contents[i]) #CVars don't recurse here
				cvar.parent_directory = dir
				dir.contents[i] = cvar
			CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR:
				var cvar_dir = CVarDirectory.from_dict(dict.contents[i]) # RECURSION
				cvar_dir.parent_directory = dir
				dir.contents[i] = cvar_dir

	return dir # returning from RECURSION
