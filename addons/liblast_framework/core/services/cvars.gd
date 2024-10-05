## Provides a CVar system that handles game configuration variables
@tool
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION = 0
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

## CVar directory tree structure starting with root
var tree: CVarTree ## directory_name : CVarDirectory / cvar_name : CVar

## Stores hashed cvar paths mapped to Cvars directly for fast access
static var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
static var uuid_map: Dictionary # maps uuids to CVars/CVarDirs


static func hash_path(cvar_path:String) -> PackedByteArray:
	var sanitized_path : String = cvar_path.strip_edges().strip_escapes().rstrip('.').lstrip('.').to_lower()
	return sanitized_path.sha1_buffer()


#func _dig_path(path_split: PackedStringArray, dir: CVarDirectory):
	#if path_split.is_empty():
		#return null
#


func get_from_path(path:String):
	var path_hash: PackedByteArray = hash_path(path)

	# try the fast way first
	if hash_map.keys().has(path_hash):
		return hash_map[path_hash]

	# now the slow way
	path = path.split(".", false, 2)[0]


func get_from_uuid(uuid: PackedByteArray):
	# try the fast way first
	if uuid_map.keys().has(uuid):
		return uuid_map[uuid]

	# now the slow way...


## High level method to create a cvar and insert it into the CVar tree
func create_cvar(path: String, permissions: Core.LFPermissionFlags):
	pass


## High level method to insert a new directory into the CVar tree
func create_cvar_directory(path: String, permissions: Core.LFPermissionFlags, description: String):
	pass


## High level method to move or rename a CVar or CVarDirectory
func move(source_path: String, destination_path: String):
	pass


## High level method to delete a CVar or CVar Directory
func delete(path: String, uuid := PackedByteArray()):
	pass


func _init():
	if FileAccess.file_exists("user://tree.txt"):
		tree = CVarTree.load_from_file("user://tree.txt")
	else:
		tree = CVarTree.new("", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "Root of the CVar tree")

		var core = CVarDirectory.new(&"core", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "core cvars")
		var user = CVarDirectory.new(&"user", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "user cvars")
		var server = CVarDirectory.new(&"server", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "server cvars")
		var client = CVarDirectory.new(&"client", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "client cvars")
		var other = CVarDirectory.new(&"other", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "other cvars")

		var balance = CVarDirectory.new(&"balance", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "game balane configuration")
		var weapons = CVarDirectory.new(&"weapons", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "weapons balancing")


		tree.add(core)
		tree.add(user)
		tree.add(server)
		tree.add(client)
		tree.add(other)

		server.add(balance)
		balance.add(weapons)

		var rl = CVarDirectory.new(&"rocket_launcher", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "rocket_launcher balance")
		var ar = CVarDirectory.new(&"assault_rifle", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "assault rifle balancing")

		weapons.add(rl)
		weapons.add(ar)

		var bd = CVar.new("base_damage", "35", "rocket_launcher base damage")
		var ms = CVar.new("magazine_size", "1", "how many rockets in a mag")
		var rt = CVar.new("reload_time_seconds", "0.6", "test")
		rl.add([bd, ms, rt])

		var ar_bd = CVar.new("base_damage", "7", "assault rifle base damage")
		var ar_ms = CVar.new("magazine_size", "28", "assault rifle magazine size")
		ar.add([ar_bd, ar_ms])

		#print("PATH:" , ar_bd.parent_directory.get_path())

		tree.file_path = "user://tree.txt"
		tree.save_to_file()


func _ready() -> void:
	super()
	pass
