## Cvar lightweight reference. Survives renaming and moving the source
@tool
class_name CVarRef extends Resource
signal ready
var is_ready : bool = false

var _linked_property_object : Object
var _linked_property : StringName

var cvar : CVar:
	set(value):
		if not value is CVar:
			return
		if value == cvar:
			return
		cvar = value
		cvar.value_changed.connect(_on_cvar_value_changed)
		is_ready = true
		ready.emit()

var uuid : UUID#:
	#set(value):
		#uuid = value
		#if is_instance_valid(cvar):
			#
		#cvar = CVars.resolve_cvar_ref(self)

@export_storage var cvar_path : String
@export_storage var uuid_string : String:
	set(value):
		if value.is_empty():
			return
		if value == uuid_string:
			return
		uuid_string = value
		self.uuid = UUID.from_string(uuid_string)
		cvar = CVars.resolve_cvar_ref(self)


## CVAR VALUE
var value : Variant:
	get():
		if not is_instance_valid(cvar):
			return null
		else:
			return cvar.value
	set(_value):
		value = _value
		update_linked_property()
		if setter:
			setter.callv([value])

var setter : Callable


func _on_cvar_value_changed(value):
	self.value = value


func update_linked_property():
	if not is_instance_valid(_linked_property_object):
		return
	var src_property = _linked_property_object[_linked_property]
	_linked_property_object[_linked_property] = type_convert(value, typeof(src_property))


func link_property(object: Object, property : StringName):
	_linked_property_object = object
	_linked_property = property
	update_linked_property()



func _init(cvar_path: String, uuid = null):
	self.cvar_path = cvar_path
	if uuid is String:
		self.uuid = UUID.from_string(uuid)
	elif uuid is PackedByteArray:
		self.uuid = UUID.new(uuid)
	elif uuid is UUID:
		self.uuid = uuid

	self.uuid_string = self.uuid.to_string()

	cvar = CVars.resolve_cvar_ref(self)
	#_cached_value = cvar.value


#func _set(property: StringName, value: Variant) -> bool:
	#self.value = value
	#return true
#
#
#func _get(property: StringName) -> Variant:
	#return self.value
