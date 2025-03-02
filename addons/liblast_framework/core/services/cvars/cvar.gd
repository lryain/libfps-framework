@tool
class_name CVar
extends Resource
## CVar a.k.a Configuration Variable.
##
## Native class for CVars at runtime.

enum CVarType { DIRECTORY, VARIABLE }

# Serialized Members
########################################

const SERIALIZED_MEMBERS := [
	"name",
	"type",
	"description",
	"value_type",
	"value_default",
	"value",
	"value_min",
	"value_max",
	"value_step"
]

var name: StringName
var type: CVarType
var description: String
var value_type: Variant.Type:
	set = _set_value_type
var value_default: Variant
var value: Variant:
	set = _set_value
var value_min: float
var value_max: float
var value_step: float

# Overrides
########################################


func _init(
	name: StringName = &"",
	type: CVarType = CVarType.DIRECTORY,
	description: String = "",
	value_type: Variant.Type = TYPE_STRING,
	value_default: Variant = null,
	value_min: float = 0.0,
	value_max: float = 0.0,
	value_step: float = 1.0
) -> void:
	self.name = name
	self.type = type
	self.description = description
	self.value_type = value_type
	self.value_default = value_default
	self.value_min = value_min
	self.value_max = value_max
	self.value_step = value_step


# Static Functions
########################################


## Create a new Directory-type CVar
static func new_dir(name: StringName = &"", description: String = "") -> CVar:
	return CVar.new(name, CVarType.DIRECTORY, description, TYPE_ARRAY, [])


## Create a new Variable-type CVar
static func new_var(
	name: StringName = &"",
	description: String = "",
	value_default: Variant = null,
	value_min: float = 0.0,
	value_max: float = 0.0,
	value_step: float = 1.0
) -> CVar:
	return CVar.new(
		name,
		CVarType.VARIABLE,
		description,
		TYPE_STRING if value_default == null else typeof(value_default),
		value_default,
		value_min,
		value_max,
		value_step
	)


static func from_dict(dict: Dictionary) -> CVar:
	var cvar = CVar.new()
	var has_parse_error := false
	for member in SERIALIZED_MEMBERS:
		if not dict.has(member):
			has_parse_error = true
			push_error("Error parsing CVar from Dictionary:\nDictionary is missing %s" % member)
		else:
			cvar.set(member, dict[member])

	return cvar


# Methods
########################################


func is_directory() -> bool:
	return self.type == CVarType.DIRECTORY


func add(what: Variant) -> Error:
	var cvars = what if what is Array else [what]
	if self.type != CVarType.DIRECTORY:
		push_error("Attempted to add to a CVar, %s, of type %s" % [self.name, str(self.type)])
		return ERR_INVALID_PARAMETER  # TODO: Use a better ERR

	for cvar in cvars:
		(self.value as Array).append(cvar)

	return OK


func to_dict() -> Dictionary:
	var dict = {}
	for member in SERIALIZED_MEMBERS:
		dict[member] = self.get(member)

	return dict


# Getters and Setters
########################################


func _set_value(val: Variant) -> void:
	if val == self.value:
		return

	var converted_val = type_convert(val, self.value_type)
	if val != null and converted_val == null:
		push_error("Could not convert val %s to %s" % [val, self.value_type])
		return

	value = converted_val


func _set_value_type(val: Variant.Type) -> void:
	if val == self.value_type:
		return

	value_type = val
	self.value_default = type_convert(self.value_default, val)
	self.value = self.value_default
