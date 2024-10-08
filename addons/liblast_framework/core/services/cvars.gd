## Provides a CVar system that handles game configuration variables
@tool
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION = 0
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

var tree_file_path : String = "res://config.cvt"

static var is_tree_ready : bool = false

## CVar directory tree structure starting with root
static var tree: CVarTree ## directory_name : CVarDirectory / cvar_name : CVar


static func resolve_cvar_ref(cvar_ref: CVarRef) -> CVar:
	print("Resolving a CVar Ref")
	assert(is_tree_ready, "Attempted to resove a CVarRef but the tree is not ready")

	var cvar
	cvar = tree.get_from_uuid(cvar_ref.uuid)
	if not is_instance_valid(cvar):
		cvar = tree.get_from_path(cvar_ref.cvar_path)
	if not is_instance_valid(cvar):
		push_error("Unable to resolve CVarRef with uuid: \"%s\" and path \"%s\"" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	return cvar


func _init():
	if FileAccess.file_exists(tree_file_path):
		tree = CVarTree.load_from_file(tree_file_path)
	else:
		tree = CVarTree.new()
		tree.file_path = tree_file_path
		tree.tree_root_path = ""
		tree.root_dir = CVarDirectory.new(tree, "", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "Root of the CVar tree")

		var core = CVarDirectory.new(tree, &"core", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "core cvars")
		var user = CVarDirectory.new(tree, &"user", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "user cvars")
		var server = CVarDirectory.new(tree, &"server", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "server cvars")
		var client = CVarDirectory.new(tree, &"client", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "client cvars")
		var other = CVarDirectory.new(tree, &"other", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "other cvars")

		var balance = CVarDirectory.new(tree, &"balance", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "game balane configuration")
		var weapons = CVarDirectory.new(tree, &"weapons", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "weapons balancing")


		tree.root_dir.add(core)
		tree.root_dir.add(user)
		tree.root_dir.add(server)
		tree.root_dir.add(client)
		tree.root_dir.add(other)

		server.add(balance)
		balance.add(weapons)

		var rl = CVarDirectory.new(tree, &"rocket_launcher", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "rocket_launcher balance")
		var ar = CVarDirectory.new(tree, &"assault_rifle", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "assault rifle balancing")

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

		tree.save_to_file()

	is_tree_ready = true
	print("CVarTree is READY")
	print(tree.hash_map)
	print(tree.uuid_map)


func _ready() -> void:
	super()
	pass
