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


func _init():
	# LOAD CVAR TREE FROM FILE
	if FileAccess.file_exists(tree_file_path):
		tree = CVarTree.load_from_file(tree_file_path)
	else: # IF IT'S NOT THERE - CREATE DEFAULTS
		_initialize_default_cvar_tree()
		tree.save_to_file()
		Core.lf_log("Cvars: %s is missing, recreated a default Cvar Tree" % tree_file_path)

	#tree.update_path_map() # build path map based on loaded contents
#
	tree.update_path_map()
	print(tree.path_map)

	is_tree_ready = true
	#print("CVarTree is READY")
	#print(tree.hash_map)
	#print(tree.uuid_map)

## Builds the main CvarTree from scratch using hard-coded defaults
func _initialize_default_cvar_tree():
	var perm_core_rw := Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ
	tree = CVarTree.new()
	tree.file_path = tree_file_path
	tree.tree_root_path = ""
	tree.root_dir = CVarDirectory.new(tree, "", perm_core_rw, "Root of the CVar tree")

	# TOP LEVEL DIRECTORIES

	var core = CVarDirectory.new(tree, &"core", perm_core_rw , "core cvars")
	var user = CVarDirectory.new(tree, &"user", perm_core_rw, "user cvars")
	var server = CVarDirectory.new(tree, &"server", perm_core_rw, "server cvars")
	var client = CVarDirectory.new(tree, &"client", perm_core_rw, "client cvars")
	var other = CVarDirectory.new(tree, &"other", perm_core_rw, "other cvars")

	tree.root_dir.add(core)
	tree.root_dir.add(user)
	tree.root_dir.add(server)
	tree.root_dir.add(client)
	tree.root_dir.add(other)

	### LOG STYLES

	var logs = CVarDirectory.new(tree, &"logs", perm_core_rw, "logger configuration ")
	var styles = CVarDirectory.new(tree, &"styles", perm_core_rw, "rich print style BBtag strings to be used for console and stdout")
	core.add(logs)
	logs.add(styles)

	var native_default = CVar.new(&"native_default", "[color=d0d0d0]\t")
	var default = CVar.new(&"default", "[color=ffdd44]")
	var error = CVar.new(&"error", "[color=ff4444][b]\t")
	var error_stack = CVar.new(&"error_stack", "[color=909090]\t")
	var radio = CVar.new(&"radio", "[color=b0b0ff][i]")

	styles.add(native_default)
	styles.add(default)
	styles.add(error)
	styles.add(error_stack)
	styles.add(radio)

	# BALANCE

	var balance = CVarDirectory.new(tree, &"balance", perm_core_rw, "game balane configuration")
	var weapons = CVarDirectory.new(tree, &"weapons", perm_core_rw, "weapons balancing")
	server.add(balance)
	balance.add(weapons)

	var rl = CVarDirectory.new(tree, &"rocket_launcher", perm_core_rw, "rocket_launcher balance")
	var ar = CVarDirectory.new(tree, &"assault_rifle", perm_core_rw, "assault rifle balancing")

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

static func find_cvar(search_term: String):
	var matches : Array

	var best_match_path : String
	var best_match_score : float = -1
	for match_path in tree.path_map.keys():
		var score = search_term.similarity(match_path)
		matches.append({score : match_path})
		if score > best_match_score:
			best_match_score = score
			best_match_path = match_path



static func resolve_cvar_ref(cvar_ref: CVarRef) -> CVar:
	#print("Resolving a CVar Ref")
	assert(is_tree_ready, "Attempted to resove a CVarRef but the tree is not ready")

	var cvar

	cvar = tree.get_from_uuid(cvar_ref.uuid)
	if not cvar:
		cvar = tree.get_from_path(cvar_ref.cvar_path)

	if not is_instance_valid(cvar):
		Core.lf_log_error("Unable to resolve CVarRef with uuid: \"%s\" and path \"%s\"" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	return cvar


func _reset_cvar_tree():
	_initialize_default_cvar_tree()
	tree.save_to_file()


func _ready() -> void:
	super()
	var perm_core_rw := Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ
	services.Commands.add_command(_lfa_token, &"config_reset", perm_core_rw, _reset_cvar_tree,\
			[], 0, "Resets the configuration to defaults (creates a new CVarTree)")
