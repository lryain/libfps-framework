## Cvar lightweight reference. Survives renaming and moving the source
@tool
class_name CVarRef extends Resource
var cvar_name : StringName
var uuid : UUID
var cvar_parent_path : String
var cvar_parent_uuid : UUID
var cached_value : Variant
