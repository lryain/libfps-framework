## Cvar lightweight reference. Survives renaming and moving the source
@tool
class_name CVarRef extends Resource
signal ready
var is_ready: bool = false

var _linked_property_object: Object
var _linked_property: StringName

var cvar : CVar:
	set(value):
		if not value is CVar:
			return
		if value == cvar:
			return
		cvar = value
		cvar.value_changed.connect(_on_cvar_value_changed)
		self.value = cvar.value
		self._value_type = cvar.value_type
		self.is_ready = true
		self.ready.emit()

var uuid: UUID

var _placeholder_value: Variant

@export_storage var cvar_path: String
@export_storage var uuid_string: String:
	set(value):
		if value.is_empty():
			return
		if value == uuid_string:
			return
		uuid_string = value
		self.uuid = UUID.from_string(uuid_string)
		cvar = CVars.resolve_cvar_ref(self)


## CVAR VALUE
var value: Variant:
	get():
		if not is_instance_valid(cvar):
			return _placeholder_value
		else:
			return value
	set(_value):
		value = _value # type_convert(_value, _value_type)

		#if typeof(_value) == typeof(value):
			#print_debug("CVarRef of CVar ", cvar.cvar_path ," is updating value: ", value, " of type ", type_string(typeof(value)), ". Expected type: ", type_string(_value_type))
			#value = _value
		#elif _value is String:
			#print_debug("CVarRef of CVar ", cvar.cvar_path ," is updating value from String: ", value, " of type ", type_string(typeof(value)), ". Expected type: ", type_string(_value_type))
			#value = type_convert(str_to_var(_value), _value_type)
		#else:
			#push_error("CVarRef: trying to update locally cached CVar value, but the recieved new value is ", _value)
			#return

		update_linked_property()
		if setter:
			print_debug("CVarRef of CVar ", cvar.cvar_path ," calling a setter with value: ", value, " of type ", type_string(typeof(value)), ". Expected type: ", type_string(_value_type))
			setter.callv([value])

var _value_type: Variant.Type

var setter: Callable


func _on_cvar_value_changed(value):
	self.value = value


func update_linked_property():
	if not is_instance_valid(_linked_property_object):
		return
	#var src_property = _linked_property_object[_linked_property]
	_linked_property_object[_linked_property] = value# type_convert(value, typeof(src_property))


func link_property(object: Object, property : StringName):
	_linked_property_object = object
	_linked_property = property
	update_linked_property()


func _init(cvar_path: String, uuid = null, placeholder_value = null):
	self.cvar_path = cvar_path
	if uuid is String:
		self.uuid = UUID.from_string(uuid)
	elif uuid is PackedByteArray:
		self.uuid = UUID.new(uuid)
	elif uuid is UUID:
		self.uuid = uuid

	if uuid:
		self.uuid_string = self.uuid.to_string()
	else:
		self.uuid_string = ""

	cvar = CVars.resolve_cvar_ref(self)

	if not is_instance_valid(cvar) and placeholder_value != null:
		_placeholder_value = placeholder_value
		_value_type = typeof(placeholder_value)
