@tool
class_name CVar
extends Resource
## CVar a.k.a Configuration Variable.
##
## Native class for CVars at runtime. Can be serialized to, and deserialized from, JSON.

enum CVarType { DIRECTORY, VALUE }

# Serialized Members
########################################

const _serialized_members := [
	"name",
	"cvar_type",
	"value_default",
	"value_type",
	"value_min",
	"value_max",
	"value_step",
	"description"
]

var name: StringName
var type: CVarType
var value: Variant:
	set = _set_value
var value_default: Variant
var value_type: Variant.Type:
	set = _set_value_type
var value_min: float
var value_max: float
var value_step: float
var description: String

# Static Functions
########################################


static func from_dict(dict: Dictionary) -> CVar:
	var cvar = CVar.new()
	var has_parse_error := false
	for member in _serialized_members:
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


func to_dict() -> Dictionary:
	var dict = {}
	for member in _serialized_members:
		dict[member] = self.get(member)

	return dict


# Getters and Setters
########################################


func _set_value(value: Variant) -> void:
	self.value = type_convert(value, self.value_type)


func _set_value_type(value: Variant.Type) -> void:
	if value == self.value_type:
		return

	self.value_type = value
	self.value_default = type_convert(self.value_default, self.value_type)
	self.value = self.value_default
