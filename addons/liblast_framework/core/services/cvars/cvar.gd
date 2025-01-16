## CVar a.k.a Configuration Variable.
@tool
class_name CVar extends Resource

#enum CVarType {TYPE_NULL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_PACKED_BYTE_ARRAY}
# signalo to the parent tree to flip the the is_dirty flag
signal got_dirty
# signal to CVarRefs to update their state
signal value_changed(new_value: Variant)

@export var cvar_name: StringName
@export_custom(PROPERTY_HINT_TYPE_STRING, "Absolute path that this CVar can be accessed by", PROPERTY_USAGE_READ_ONLY)\
var cvar_path : String:
	get():
		return get_current_path()
@export var uuid : UUID
@export var parent_directory : CVarDirectory
var parent_directory_uuid : UUID
@export var parent_path : String
var parent_tree : CVarTree:
	set = set_tree
@export_storage var value : Variant:
	get = get_value, set = set_value
@export_storage  var value_default : Variant
@export var value_type: Variant.Type:
	set(value):
		if value == value_type:
			return
		value_type = value
		# update the cvar value to match the new type
		self.value_default = type_convert(self.value_default, value_type)
		self.value = type_convert(self.value, value_type)
		got_dirty.emit()

@export var value_min : float
@export var value_max : float
@export var value_step : float
@export var description : String:
	set(value):
		if description == value:
			return

		description = value
		got_dirty.emit()

@export var owner_uuid : UUID ## Unique identifier of the owner of this CVar
@export var owner_name : String ## Name
@export var permissions : Core.LFPermissionFlags:
	set(value):
		if value:
			permissions = value
			permissions_inherited = false
		else:
			permissions_inherited = true

@export var permissions_inherited : bool  = true# if true, permissions of the parent CVarDir uis used instead
@export var creation_time : int
@export var modification_time : int # tracks the value only


func _init(cvar_name: StringName = &"", value_default: Variant = null, description: String = "",\
		uuid := UUID.new([]), owner_uuid := UUID.new([], true), owner_name: String = "", derive_type: bool = true,\
		custom_type : Variant.Type = Variant.Type.TYPE_NIL) -> void:
	self.cvar_name = cvar_name
	self.uuid = uuid
	self.value = null
	self.value_default = value_default
	if derive_type:
		self.value_type = typeof(value_default)
	elif custom_type != Variant.Type.TYPE_NIL:
		self.value_type = custom_type
	if not description.is_empty():
		self.description = description
	self.owner_uuid = owner_uuid
	self.owner_name = owner_name
	creation_time = Time.get_unix_time_from_system() as int


func set_value(_value):
	if typeof(_value) != value_type:
		var value_converted = type_convert(_value, value_type)
		if value_converted == null:
			push_error("Failed to set CVar %s (path: %s) value to %s " % [cvar_name, cvar_path, var_to_str(_value)])
			return false # failure to accept new value
		else:
			value = value_converted
	else:
		value = _value

	modification_time = Time.get_unix_time_from_system() as int
	#print("CVAr sends signal that value changed")
	value_changed.emit(value)

	got_dirty.emit()
	return true


func get_value() -> Variant:
	if value != null:
		return type_convert(value, value_type)
	else:
		return type_convert(value_default, value_type)

## Whenever a CVar is attached to a CVarTree, it should register with it
func set_tree(new_tree: CVarTree):
	if new_tree == parent_tree:
		return
	if is_instance_valid(parent_tree):
		# unregisted wiht the old tree
		if parent_tree is CVarTree:
			parent_tree.unregister_cvar(self)

	parent_tree = new_tree as CVarTree

	# register with the new tree
	parent_tree.register_cvar(self)

	#parent_tree.uuid_map[self.uuid] = self
	#parent_tree.path_map[self.cvar_path] = self
	#parent_tree.hash_map[CVarTree.hash_path(self.cvar_path)] = self
	#self.got_dirty.connect(parent_tree.on_cvar_got_dirty.bind(self))

func update_path_map():
	if not parent_directory:
		print("Skipping path map entry for CVar %s, as parent dir is %s" % [cvar_name, str(parent_directory)])
		return

	var path = get_current_path()
	parent_tree.path_map[path] = self
	parent_tree.hash_map[CVarTree.hash_path(path)] = self


func get_current_path() -> String:
	if parent_directory:
		return (parent_directory.get_current_path() + '.' + str(cvar_name)).lstrip('.')
	else:
		return (str(cvar_name))


func delete():
	if is_instance_valid(parent_tree):
		parent_tree.unregister_cvar(self)
	elif is_instance_valid(parent_directory):
		parent_directory.delete(self)
	else:
		free()


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["cvar_name"] = cvar_name
	dict["cvar_path"] = get_current_path()
	dict["uuid"] = str(uuid)
	dict["parent_path"] = parent_directory.get_current_path()
	dict["parent_dir_uuid"] = str(parent_directory.uuid)
	dict["value"] = type_convert(value, value_type)
	dict["value_default"] = type_convert(value_default, value_type)
	dict["value_type"] = value_type
	dict["value_min"] = value_min
	dict["value_max"] = value_max
	dict["value_step"] = value_step
	dict["description"] = description
	if is_instance_valid(owner_uuid):
		dict["owner_uuid"] = str(owner_uuid)
	if owner_name:
		dict["owner_name"] = owner_name
	dict["permissions"] = permissions
	dict["permissions_inherited"] = permissions_inherited
	dict["creation_time"] = creation_time
	dict["modification_time"] = modification_time
	return dict


static func from_dict(parent_tree: CVarTree, dict: Dictionary) -> CVar:
	assert(dict["type"] == CVars.CVAR_OBJECT_TYPE.TYPE_CVAR, "CVar was given invalid data to deserialize: %s" % dict)
	match dict["version"]:
		0:
			return _deserialize_version_0(parent_tree, dict)
		_:
			printerr("Unsupported CVar format version: %s" % str(dict["version"]))
			return null


static func _deserialize_version_0(parent_tree: CVarTree, dict: Dictionary) -> CVar:
	var cvar = CVar.new(dict.cvar_name, dict.value_default, dict.description)
	#cvar.cvar_name = dict["cvar_name"]
	cvar.uuid = UUID.from_string(dict.uuid)
	#cvar.parent_dir = parent_dir
	#cvar.parent_path = parent_dir.get_current_path()
	cvar.parent_tree = parent_tree

	# this needs to find a directory by UUID instead
	cvar.parent_directory_uuid = UUID.from_string(dict.parent_dir_uuid)
	if parent_tree.uuid_map.keys().has(dict.parent_dir_uuid):
		var parent_dir = parent_tree.uuid_map[dict.parent_dir_uuid]
		cvar.parent_directory = parent_dir
		cvar.parent_path = parent_dir.get_current_path()

	cvar.cvar_path = dict.cvar_path
	cvar.value_type = dict.value_type as int
	cvar.value = type_convert(dict.value, cvar.value_type)
	cvar.value_default = type_convert(dict.value_default, cvar.value_type)
	cvar.value_min = dict.value_min
	cvar.value_max = dict.value_max
	cvar.value_step = dict.value_step
	cvar.owner_uuid = UUID.from_string(dict.owner_uuid)
	if dict.keys().has("owner_name"):
		cvar.owner_name = dict.owner_name
	cvar.permissions = dict.permissions
	cvar.permissions_inherited = dict.permissions_inherited
	cvar.creation_time = dict.creation_time
	cvar.modification_time = dict.modification_time

	return cvar
