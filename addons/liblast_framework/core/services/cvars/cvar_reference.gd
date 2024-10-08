## Cvar lightweight reference. Survives renaming and moving the source
@tool
class_name CVarRef extends Resource
signal ready
var is_ready : bool = false
var cvar : CVar:
	set(value):
		if not value is CVar:
			return
		if value == cvar:
			return
		cvar = value
		is_ready = true
		ready.emit()

var uuid : UUID:
	set(value):
		uuid = value
		cvar = CVars.resolve_cvar_ref(self)

@export_storage var uuid_string : String:
	set(value):
		if value.is_empty():
			return
		if value == uuid_string:
			return
		uuid_string = value
		self.uuid = UUID.from_string(uuid_string)
		cvar = CVars.resolve_cvar_ref(self)

var value : Variant:
	get():
		if not is_instance_valid(cvar):
			await ready
		return cvar.value
	#set(value):
		#cvar.value = value


func _init(uuid):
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
