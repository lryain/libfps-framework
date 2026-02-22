## CVar a.k.a Configuration Variable. An abstract class that is used to store, provide and update various values at runtime
@tool
class_name CVar extends Resource

signal got_dirty

# signal to CVarRefs to update their state
signal value_changed(new_value: Variant)

@export var cvar_name: StringName
@export_custom(PROPERTY_HINT_TYPE_STRING, "Absolute path that this CVar can be accessed by", PROPERTY_USAGE_READ_ONLY)\
var cvar_path: String:
	get():
		return get_current_path()
@export var uuid: UUID ## for an override this must match the original
@export var parent_directory: CVarDirectory ## for an override this must link to the original's parent

@export var is_override: bool = false ## is this CVar an override of another one?
@export var override_source_tree_uuid: UUID ## UUID of the tree that the source CVar belongs to
@export var parent_directory_uuid: UUID
@export var parent_path: String
@export var parent_tree: CVarTree: ## override CVars reference original trees in override_source_tree_uuid here mark their own
	set = set_tree
@export_storage var value: Variant:
	get = get_value, set = set_value
@export_storage  var value_default: Variant
@export var value_type: Variant.Type:
	set(value):
		if value == value_type:
			return
		value_type = value
		# update the cvar value to match the new type
		if self.value_default != null:
			self.value_default = type_convert(self.value_default, value_type)
		if self.value != null:
			self.value = type_convert(self.value, value_type)
		got_dirty.emit()

@export var is_enum: bool

@export var enum_dict: Dictionary [int, String]:
	set(value):
		if value == enum_dict:
			return
		enum_dict = value
		got_dirty.emit()

@export var value_min: float
@export var value_max: float
@export var value_step: float
@export var description: String:
	set(value):
		if description == value:
			return
		description = value
		got_dirty.emit()

@export var owner = null ## Backtrace ID of the owner. If set, only the owner will be allowed to change the CVar
@export var creation_time: int
@export var modification_time: int ## tracks the value changes only

@export var linked_override: CVar


func set_parent_path(new_parent_path : String) -> CVar:
	self.parent_path = new_parent_path
	return self


func set_uuid(new_uuid) -> CVar:
	if new_uuid is String:
		self.uuid = UUID.from_string(new_uuid)
	elif new_uuid is PackedByteArray:
		self.uuid = UUID.new(new_uuid)
	elif new_uuid is UUID:
		self.uuid = new_uuid
	return self


func _init(cvar_name: StringName = &"", value_default: Variant = null,\
		description: String = "", custom_type: Variant.Type = Variant.Type.TYPE_NIL,\
		uuid := UUID.new([])) -> void:
	self.cvar_name = cvar_name
	self.uuid = uuid

	if custom_type != Variant.Type.TYPE_NIL:
		self.value_type = custom_type
	else:
		self.value_type = typeof(value_default)

	self.value = value_default
	self.value_default = value_default

	if not description.is_empty():
		self.description = description
	creation_time = Time.get_unix_time_from_system() as int


## attempts to set the owner of the CVar. The first script to call this will become the owner,
## and hold sole write write to the CVar. WARNING: this is NOT a securtity feature, it's a safety net.
## This is implemented using Engine.capture_script_backtraces() - this feature must be enabled to work in release builds
func set_owner() -> bool:
	if owner != null:
		push_error("CVar %s, set_owner called by %s, but owner is already set!" % [cvar_path, str(Engine.capture_script_backtraces().front().get_frame_file(0))])
		return false
	owner = Engine.capture_script_backtraces().front().get_frame_file(0)
	if owner:
		return true
		Log.log("CVar %s is now owned by %s" % [cvar_path, str(owner)], Log.Type.SUCCESS)
	else:
		Log.log("CVar %s: : failed setting %s as owner" % [cvar_path , str(Engine.capture_script_backtraces().front().get_frame_file(0))], Log.Type.PANIC)
		return false


func set_value(_value):
	if owner != null:
		if Engine.capture_script_backtraces().front().get_frame_file(0) == owner:
			Log.log("CVar %s, set_value called by %s, which is the owner" % [str(cvar_path), str(Engine.capture_script_backtraces().front().get_frame_file(0)), owner], Log.Type.SUCCESS)
		else:
			push_error("CVar %s, set_value called by %s, but owner is %s!" % [str(cvar_path), str(Engine.capture_script_backtraces().front().get_frame_file(0)), owner])
			return false

	if _value is String and value_type != Variant.Type.TYPE_STRING:
		value = str_to_var(_value)
	else:
		value = _value

	modification_time = Time.get_unix_time_from_system() as int

	value_changed.emit(value)
	got_dirty.emit()
	return true


func get_value() -> Variant:
	if linked_override:
		return linked_override.get_value()
	if value != null:
		return value
	else:
		return value_default


func _link_override(override: CVar) -> void:
	if linked_override == override:
		return
	if linked_override is CVar:
		linked_override.value_changed.disconnect(_on_override_value_changed)

	linked_override = override
	override.value_changed.connect(_on_override_value_changed)


## creates and returns an override
func get_override() -> CVar:
	var override = self.duplicate()
	override.is_override = true
	override.override_source_tree_uuid = parent_tree.uuid
	_link_override(override)
	return override


## Whenever a CVar is attached to a CVarTree, it should register with it
func set_tree(new_tree: CVarTree):
	if new_tree == parent_tree:
		return
	if is_instance_valid(parent_tree):
		# unregister with the old tree first
		if parent_tree is CVarTree:
			parent_tree.remove_cvar(self)

	parent_tree = new_tree as CVarTree

	# register with the new tree
	parent_tree.add_cvar(self)


func get_current_path() -> String:
	if parent_directory:
		return (parent_directory.get_current_path() + '.' + str(cvar_name)).lstrip('.')
	else:
		return (str(cvar_name))


func delete():
	if is_instance_valid(parent_tree):
		parent_tree.remove_cvar(self)
	elif is_instance_valid(parent_directory):
		parent_directory.delete(self)
	else:
		free()


func to_dict() -> Dictionary:
	var dict := {}
	dict["type"] = CVars.CVAR_OBJECT_TYPE.TYPE_CVAR
	dict["version"] = CVars.SERIALIZED_FORMAT_VERSION
	dict["cvar_name"] = cvar_name
	dict["uuid"] = str(uuid)
	dict["is_override"] = is_override # is this cvar an override of an existing one?
	dict["override_source_tree_uuid"] = str(override_source_tree_uuid)
	dict["parent_path"] = parent_path # obtained with parent_directory.get_current_path()
	if is_instance_valid(parent_directory):
		dict["parent_dir_uuid"] = str(parent_directory.uuid)

	dict["value"] = type_convert(value, value_type)
	dict["value_default"] = type_convert(value_default, value_type)
	dict["value_type"] = value_type as Variant.Type
	dict["value_min"] = value_min
	dict["value_max"] = value_max
	dict["value_step"] = value_step
	dict["description"] = description
	if owner != null:
		dict["owner"] = str(owner)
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
	cvar.uuid = UUID.from_string(dict.uuid)
	cvar.is_override = dict.is_override
	cvar.override_source_tree_uuid = UUID.from_string(dict.override_source_tree_uuid)

	# In overlay trees a CVar can exist without a parent directory existing in the same tree, in that case the path takes precedence over UUID
	cvar.parent_path = dict.parent_path
	cvar.parent_tree = parent_tree

	# this needs to find a directory by UUID instead
	if dict.keys().has("parent_dir_uuid"):
		cvar.parent_directory_uuid = UUID.from_string(dict.parent_dir_uuid)
		if parent_tree.uuid_map.keys().has(dict.parent_dir_uuid):
			var parent_dir = parent_tree.uuid_map[dict.parent_dir_uuid]
			cvar.parent_directory = parent_dir
			cvar.parent_path = parent_dir.get_current_path()

	cvar.value_type = dict.value_type as Variant.Type
	cvar.value = type_convert(dict.value, cvar.value_type)
	cvar.value_default = type_convert(dict.value_default, cvar.value_type)
	cvar.value_min = dict.value_min
	cvar.value_max = dict.value_max
	cvar.value_step = dict.value_step
	if dict.keys().has("owner"):
		cvar.owner
	cvar.creation_time = dict.creation_time
	cvar.modification_time = dict.modification_time

	return cvar


func _on_override_value_changed(value: Variant):
	value_changed.emit(value)
