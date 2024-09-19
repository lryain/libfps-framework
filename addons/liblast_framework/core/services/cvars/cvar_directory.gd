## CVarDirectory - a container for CVars and other CVarDirectories, used to build a hierarchy
@tool
class_name CVarDirectory extends Resource
var directory_name : StringName
var parent_directory : CVarDirectory
var description : String
var permissions: Core.LFPermissionFlags
var contents : Dictionary
var uuid : UUID:
	set(value):
		if not is_instance_valid(uuid):
			uuid = value
		else:
			push_warning("Cannot alter CVarDirectory's UUID")
			return
var owner_UUID : UUID:
	set(value):
		if not is_instance_valid(uuid):
			uuid = value
		else:
			push_warning("Cannot alter CVarDirectory owner's UUID")
			return


func _init(directory_name: StringName, permissions: Core.LFPermissionFlags, description: String = "") -> void:
	self.directory_name = directory_name
	self.permissions = permissions
	self.description = description
	self.uuid = UUID.new()


func add(what):
	if what is CVar:
		contents[what.cvar_name] = what
		what.parent_directory = self
	elif what is CVarDirectory:
		contents[what.directory_name] = what
		what.parent_directory = self
	else:
		printerr("Can't attach %s to CVarDirectory %s" % [str(what), self.directory_name])


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["name"] = self.directory_name
	dict["uuid"] = self.uuid.uuid.hex_encode()
	dict["permissions"] = self.permissions
	if self.parent_directory:
		dict["parent_dir"] = self.parent_directory.uuid.uuid.hex_encode()
	dict["description"] = self.description
	dict["contents"] = {}

	if contents.is_empty():
		return dict

	for i in contents.keys():
		dict.contents[i] = contents[i].to_dict()

	return dict


static func from_dict(dict: Dictionary) -> CVarDirectory:
	assert(dict.keys().has("type"), "Deserializing a CVarDirectory from an invalid dict")
	assert(dict.type == "dir", "Deserializing a CVarDirectory from an invalid dict")

	match dict.version:
		0:
			return _deserialize_version_0(dict)
		_:
			push_error("Attempting to deserialize a CVarDirectory from an unsuppported format %s" % dict.version)
			return null


static func _deserialize_version_0(dict) -> CVarDirectory:
	var dir := CVarDirectory.new(\
			dict.name,
			dict.permissions as Core.LFPermissionFlags,
			dict.description)

	dir.uuid = UUID.new(dict["uuid"].hex_decode())
	dir.onwer_uuid = UUID.new(dict["owner_uuid"].hex_decode())

	dir.contents = {}

	if dict.contents.is_empty():
		return dir

	for i in dict.contents.keys():
		var buf : Dictionary
		match dict.contents[i].type:
			CVars.CVAR_OBJECT_TYPE.TYPE_CVAR:
				var cvar = CVar.from_dict(dict.contents[i])
				dir.contents[i] = cvar
			CVars.CVAR_OBJECT_TYPE.TYPE_CVAR_DIR:
				var cvar_dir = CVarDirectory.from_dict(dict.contents[i])
				dir.contents[i] = cvar_dir

	return dict
