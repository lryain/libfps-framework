## CVar a.k.a Configuration Variable.
@tool
class_name CVar extends Resource

signal value_changed(value:Variant)

@export var cvar_name: StringName
@export var uuid : UUID:
	set(value):
		if not is_instance_valid(uuid):
			uuid = value
		else:
			push_warning("Cannot alter CVar's UUID")
			return
@export var cvar_parent_dir : CVarDirectory
@export var cvar_parent_path : String
@export var value : String:
	get = get_value, set = set_value
@export var value_default : float
@export var value_type: Variant.Type:
	set(value):
		if value_type == Variant.Type.TYPE_NIL:
			value_type = value
		else:
			push_warning("Cannot alter CVar's type")
			return
@export var value_min : float
@export var value_max : float
@export var value_step : float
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


func _init(cvar_name: StringName = &"", default_value: Variant = "", description: String = "",\
		owner_uuid := UUID.new(), owner_name: String = "", derive_type: bool = true,\
		custom_type : Variant.Type = Variant.Type.TYPE_NIL) -> void:
	self.cvar_name = cvar_name
	self.uuid = UUID.new()
	self.value = default_value
	self.value_default = default_value
	if derive_type:
		self.value_type = typeof(str_to_var(default_value))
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
			return false # failure to accept new value
		else:
			value = value_converted
			return true
	else:
		value = _value
		return true


func get_value() -> Variant:
	return str_to_var(value)


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["cvar_name"] = self.cvar_name
	dict["uuid"] = self.uuid.uuid.hex_encode()
	dict["parent_dir_uuid"] = self.parent_directory.uuid.uuid.hex_encode()
	dict["value_default"] = self.value_default
	dict["value_type"] = self.value_type
	dict["value_min"] = self.value_min
	dict["value_max"] = self.value_max
	dict["value_step"] = self.value_step
	dict["description"] = self.description
	dict["owner_uuid"] = self.owner_uuid.uuid.hex_encode()
	dict["owner_name"] = self.owner_name
	dict["permissions"] = self.permissions
	dict["permissions_inherited"] = self.permissions_inherited
	dict["creation_time"] = self.creation_time
	dict["modification_time"] = self.modification_time
	return dict


static func from_dict(dict: Dictionary) -> CVar:
	assert(dict["type"] == CVars.CVAR_OBJECT_TYPE.TYPE_CVAR, "CVar was given invalid data to deserialize: %s" % dict)
	match dict["version"]:
		0:
			return _deserialize_version_0(dict)
		_:
			printerr("Unsupported CVar format version: %s" % str(dict["version"]))
			return null


static func _deserialize_version_0(dict: Dictionary) -> CVar:
	var cvar = CVar.new(dict.name, dict.default_value, dict.description)
	#cvar.cvar_name = dict["cvar_name"]
	cvar.uuid = UUID.new(dict.uuid.hex_decode())
	cvar.parent_directory.uuid = UUID.new(dict.parent_dir_uuid.hex_decode())
	cvar.value_default = dict.value_default
	cvar.value_type = dict.value_type
	cvar.value_min = dict.value_min
	cvar.value_max = dict.value_max
	cvar.value_step = dict.value_step
	cvar.description = dict.description
	cvar.owner_uuid = UUID.new(dict.owner_uuid.hex_decode())
	cvar.owner_name = dict.owner_name
	cvar.permissions = dict.permissions
	cvar.permissions_inherited = dict.permissions_inherited
	cvar.creation_time = dict.creation_time
	cvar.modification_time = dict.modification_time

	return cvar
