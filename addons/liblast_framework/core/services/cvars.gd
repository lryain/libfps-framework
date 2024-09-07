## Provides a CVar system that handles game configuration variables
class_name CVars
extends CoreService


enum CVarPermissionFlags {
	#CVAR_CORE_READ = 2^0, # implicit, always true
	CVAR_CORE_WRITE = 2^1,
	CVAR_USER_READ = 2^2,
	CVAR_USER_WRITE = 2^3,
	CVAR_GAME_READ = 2^4,
	CVAR_GAME_WRITE = 2^5,
	CVAR_ANY_READ = 2^6,
	CVAR_ANY_WRITE = 2^7,
	}


class CVarDirectory:
	var path_name : StringName
	var permissions: CVarPermissionFlags
	var db : Dictionary


class CVar:
	signal value_changed(value:Variant)
	var cvar_name: StringName
	var cvar_parent_path : StringName
	var cvar_parent_path_permissions : CVarPermissionFlags
	var type: Variant.Type
	var value : Variant
	var original_cvar_ref: CVar # if this is not NULL, then the cvar is a local instance, meaning it should listen to updates from the original


var db:Dictionary = {
	&"core": {}, # encryption/signing keys, home server adresses, release_versions, framework_version
	&"user": {}, # user-defined not moddable, mutatable: FOV, accesibility, user name, customizations, user online account name, user-online-account-seession-token
	&"game": {} # balancing , moddable, mutatable, etc
}


signal cvar_changed(cvar:StringName, value:Variant)


func create_cvar_directory(path: String, permissions: CVarPermissionFlags):
	pass


func create_cvar(path: String, type:= Variant.Type.TYPE_NIL):
	match type:
		Variant.Type.TYPE_NIL:
			print("cvar path created")
		_:
			print("value cvar created")


func set_cvar(cvar: StringName, value: Variant) -> bool:
	db[cvar] = value
	return true


func get_cvar(cvar: StringName) -> Variant:
	if db.has(cvar):
		return db[cvar]
	else:
		return null
