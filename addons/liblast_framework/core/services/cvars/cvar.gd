@tool
class_name CVar
extends Resource
## CVar a.k.a Configuration Variable.
##
## Native class for CVars at runtime. Can be serialized to, and deserialized from, JSON.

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

# Static Functions
########################################


## Create a new CVar with type
static func new_dir(name: StringName = &"", description: String = "") -> CVar:
	return CVar.new(name, CVarType.DIRECTORY, description, TYPE_ARRAY, [])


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
		var handle_missing_value := func(msg: String):
			has_parse_error = true
			print("Error parsing CVar from Dictionary:\n%s" % msg)
		if not dict.has(member):
			handle_missing_value.call("Dictionary is missing %s" % member)
		else:
			cvar.set(member, dict[member])

	return cvar


# Methods
########################################


func add(what: Variant) -> Error:
	var cvars = what if what is Array else [what]
	if self.type != CVarType.DIRECTORY:
		push_error("Attempted to add to a CVar, %s, of type %s" % [self.name, str(self.type)])
		return ERR_INVALID_PARAMETER

	for cvar in cvars:
		(self.value as Array).append(cvar)

	return OK


func to_dict() -> Dictionary:
	var dict = {}
	for member in SERIALIZED_MEMBERS:
		dict[member] = self.get(member)

	return dict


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


# Getters and Setters
########################################


func _set_value(val: Variant) -> void:
	value = type_convert(val, self.value_type)


func _set_value_type(val: Variant.Type) -> void:
	if val == self.value_type:
		return

	value_type = val
	self.value_default = type_convert(self.value_default, val)
	self.value = self.value_default
