## Provides a CVar system that handles game configuration variables
class_name CVars
extends CoreService

## CVarDirectory - a container for CVars and other CVarDirectories, used to build a hierarchy
class CVarDirectory:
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

	func _init(directory_name: StringName, permissions: Core.LFPermissionFlags, description: String = "") -> void:
		self.directory_name = directory_name
		self.permissions = permissions
		uuid = UUID.new()
		print("CVar tree root uuid: ", uuid)


## CVar a.k.a Configuration Variable. An arbitrary
class CVar:
	signal value_changed(value:Variant)
	var cvar_name: StringName
	var uuid : UUID:
		set(value):
			if not is_instance_valid(uuid):
				uuid = value
			else:
				push_warning("Cannot alter CVar's UUID")
				return
	var cvar_parent_dir : CVarDirectory
	var cvar_parent_path : String
	var value : Variant:
		set = set_cvar_value
	var value_default : Variant
	var value_type: Variant.Type:
		set(value):
			if value_type == Variant.Type.TYPE_NIL:
				value_type = value
			else:
				push_warning("Cannot alter CVar's type")
				return
	var value_min : Variant
	var value_max : Variant
	var value_step : Variant
	var description : String
	var owner_uuid : UUID ## Unique identifier of the owner of this CVar
	var owner_name : String ## Name
	var permissions : Core.LFPermissionFlags
	var permissions_inherited : bool # if true, permissions of the parent CVarDir uis used instead
	var creation_time : int:
		set(value):
			if creation_time == 0:
				creation_time = value
			else:
				push_warning("Cannot alter CVar's creation time")
				return
	var modification_time : int:
		set(value):
			if value > modification_time:
				modification_time = value
			else:
				push_warning("Cannot push back CVar's modification time")


	func _init(cvar_name: StringName, default_value: Variant, description: String = "",\
			owner_uuid := UUID.new(true), owner_name: String = "", derive_type: bool = true,\
			custom_type : Variant.Type = Variant.Type.TYPE_NIL) -> void:
		self.cvar_name = cvar_name
		self.uuid = UUID.new()
		self.value = default_value
		self.value_default = default_value
		if derive_type:
			self.value_type = typeof(default_value)
		elif custom_type != Variant.Type.TYPE_NIL:
			self.value_type = custom_type
		if not description.is_empty():
			self.description = description
		self.owner_uuid = owner_uuid
		self.owner_name = owner_name
		creation_time = Time.get_unix_time_from_system() as int


	func set_cvar_value(_value):
		if typeof(_value) != value_type:
			var value_converted = type_convert(_value, value_type)
			if value_converted == null:
				return false # failure to accept new value
			else:
				value = value_converted
				return true
		else:
			value = _value
			return true


## Cvar lightweight reference. Survives renaming and moving the source
class CVarRef:
	var cvar_name : StringName
	var uuid : UUID
	var cvar_parent_path : String

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

## CVar directory tree structure starting with root
var tree_root: CVarDirectory ## directory_name : CVarDirectory / cvar_name : CVar

## Stores hashed cvar paths mapped to Cvars directly for fast access
var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
var uuid_map: Dictionary # maps uuids to CVars/CVarDirs


func _hash_path(cvar_path:String) -> PackedByteArray:
	var sanitized_path : String = cvar_path.strip_edges().strip_escapes().rstrip('.').lstrip('.').to_lower()
	return sanitized_path.sha1_buffer()


func _dig_path(path_split: PackedStringArray, dir: CVarDirectory):
	if path_split.is_empty():
		return null


func get_from_path(path:String):
	var path_hash: PackedByteArray = _hash_path(path)

	# try the fast way first
	if hash_map.keys().has(path_hash):
		return hash_map[path_hash]

	# now the slow way

	path = path.split(".", false, 2)[0]

func get_from_uuid(uuid: PackedByteArray):
	# try the fast way first
	if uuid_map.keys().has(uuid):
		return uuid_map[uuid]

	# now the slow way...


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


func _init():
	tree_root = CVarDirectory.new("", Core.LFPermissionFlags.LFP_CORE_READ,"Root of the CVar tree")


func _ready() -> void:
	super()
	pass
