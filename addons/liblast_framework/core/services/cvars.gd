## Provides a CVar system that handles game configuration variables
@tool
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION = 0
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

static var tree_file_path : String = "res://config.cvt"

static var is_tree_ready : bool = false

## CVar directory tree structure starting with root
static var tree: CVarTree ## directory_name : CVarDirectory / cvar_name : CVar


static func _static_init() -> void:
	# LOAD CVAR TREE FROM FILE
	if FileAccess.file_exists(tree_file_path):
		tree = CVarTree.load_from_file(tree_file_path)

		# check for new default CVars and CVarDirs that are missing from the file loaded above
		var def_tree = _get_default_cvar_tree()

		for dir in def_tree.cvar_directories:
			if not tree.cvar_directories.has(dir):
				print("Added missing default CvarDirectory: " + dir.directory_path)
				tree.root_dir.add(dir)

		for cvar in def_tree.cvars:
			if not tree.cvars.has(cvar):
				print("Added missing default CVar: " + cvar.cvar_name)
				if tree.uuid_map.has(str(cvar.parent_directory.uuid)):
					tree.uuid_map[str(cvar.parent_directory.uuid)].add(cvar)

		tree.save_to_file()


	else: # IF IT'S NOT THERE - CREATE DEFAULTS
		tree = _get_default_cvar_tree(tree_file_path)
		tree.save_to_file()
		print("CVarTree file %s is missing, recreated a default Cvar Tree" % tree_file_path)

	#tree.update_path_map() # build path map based on loaded contents
	#print(tree.path_map)

	is_tree_ready = true
	#print("CVarTree is READY")
	#print(tree.hash_map)
	#print(tree.uuid_map)

## Builds the DEFAULT CvarTree from scratch using HARD-CODED values
static func _get_default_cvar_tree(new_tree_file_path: String = "", new_tree_root_path: String = "") -> CVarTree:
	var perm_core_rw := Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_CORE_WRITE
	var new_tree = CVarTree.new()
	new_tree.file_path = new_tree_file_path
	new_tree.tree_root_path = new_tree_root_path
	new_tree.root_dir = CVarDirectory.new(tree, "", perm_core_rw, "Root of the CVarTree", UUID.new(PackedByteArray([0])))
	new_tree.root_dir.parent_tree = new_tree

	# TOP LEVEL DIRECTORIES

	var core = CVarDirectory.new(new_tree, &"core", perm_core_rw , "core cvars", UUID.new(PackedByteArray([1])))
	var user = CVarDirectory.new(new_tree, &"user", perm_core_rw, "user cvars", UUID.new(PackedByteArray([2])))
	var server = CVarDirectory.new(new_tree, &"server", perm_core_rw, "server cvars", UUID.new(PackedByteArray([3])))
	var client = CVarDirectory.new(new_tree, &"client", perm_core_rw, "client cvars", UUID.new(PackedByteArray([4])))
	var other = CVarDirectory.new(new_tree, &"other", perm_core_rw, "other cvars", UUID.new(PackedByteArray([5])))

	new_tree.root_dir.add(core)
	new_tree.root_dir.add(user)
	new_tree.root_dir.add(server)
	new_tree.root_dir.add(client)
	new_tree.root_dir.add(other)

	var mods = CVarDirectory.new(new_tree, &"mods", perm_core_rw, "mod-specific cvars", UUID.new(PackedByteArray([5,1])))
	var maps = CVarDirectory.new(new_tree, &"maps", perm_core_rw, "map-specific cvars", UUID.new(PackedByteArray([5,2])))
	var mutators = CVarDirectory.new(new_tree, &"mutators", perm_core_rw, "mutator-specific cvars", UUID.new(PackedByteArray([5,3])))

	other.add(mods)
	other.add(maps)
	other.add(mutators)

	### LOG STYLES

	var logs = CVarDirectory.new(new_tree, &"logs", perm_core_rw, "logger configuration")
	var styles = CVarDirectory.new(new_tree, &"styles", perm_core_rw, "rich print style BBtag strings to be used for console and stdout as prefixes")
	core.add(logs)
	logs.add(styles)

	var information = CVar.new(&"information",	"[color=d0d0d0][b][INF][/b] [i]")
	var default = CVar.new(&"default",			"[color=ffdd44]")
	var error = CVar.new(&"error",				"[color=ff4444][b][ERR][/b] [i]")
	var warning = CVar.new(&"warning",			"[color=ffff44][b][WRN][/b] [i]")
	var error_stack = CVar.new(&"error_stack", 	"[color=909090]\t")
	var radio = CVar.new(&"radio", 				"[color=b0b0ff][b][RDO][/b] [i]")

	styles.add(information)
	styles.add(default)
	styles.add(error)
	styles.add(error_stack)
	styles.add(radio)

	# BALANCE
	if false:
		var balance = CVarDirectory.new(new_tree, &"balance", perm_core_rw, "game balance configuration")
		var weapons = CVarDirectory.new(new_tree, &"weapons", perm_core_rw, "weapons balancing")
		server.add(balance)
		balance.add(weapons)

		var rl = CVarDirectory.new(new_tree, &"rocket_launcher", perm_core_rw, "rocket launcher balance")
		var ar = CVarDirectory.new(new_tree, &"assault_rifle", perm_core_rw, "assault rifle balancing")

		weapons.add(rl)
		weapons.add(ar)

		var bd = CVar.new("base_damage", "40", "rocket launcher base damage")
		var ms = CVar.new("magazine_size", "1", "how many rockets in a mag")
		var rt = CVar.new("reload_time_seconds", "0.6", "magazine reload time in seconds")
		rl.add([bd, ms, rt])

		var ar_bd = CVar.new("base_damage", "15", "assault rifle base damage")
		var ar_ms = CVar.new("magazine_size", "28", "assault rifle magazine size")
		var ar_rpm = CVar.new("rounds_per_minute", "450", "assault rifle RPM  (1/RPM = time per round)")
		var ar_rt = CVar.new("reload_time_seconds", "1.5", "magazine reload time in seconds")
		ar.add([ar_bd, ar_ms, ar_rpm, ar_rt])

	new_tree.update_index()

	return new_tree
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
		push_error("Unable to resolve CVarRef with uuid: \"%s\" and path \"%s\"" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	return cvar


#func _reset_cvar_tree():
	#_initialize_default_cvar_tree()
	#tree.save_to_file()


#func _ready() -> void:
	#super()
	#var perm_core_rw := Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ
	#services.Commands.add_command(_lfa_token, &"config_reset", perm_core_rw, _reset_cvar_tree,\
			#[], 0, "Resets the configuration to defaults (creates a new CVarTree)")
