## Provides a CVar system that handles game configuration variables
@tool
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION := 0
const BASE_TREE_RESERVED_UUID : String = "ffffffff-ffffffff-ffffffff-ffffffff-ffff"
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

static var config_paths: Array[String] = [
	"res://config/",
	"user://config/",
	]


static var is_ready : bool = false

## A stack of CVarTrees holding the current configuration

static var tree_stack: Array[CVarTree] ## directory_name : CVarDirectory / cvar_name : CVar

## Global CVar lookup tables
#static var uuid_map: Dictionary # maps uuids to CVars/CVarDirs
#static var hash_map: Dictionary # maps path hashes to CVars/CVarDirs
#static var path_map: Dictionary # maps cvar_paths to CVars


static func _static_init() -> void:
	# Get the first layer of config - hardcoded framework defaults
	add_tree_to_stack(_get_default_cvar_tree(), true)
	#print_debug("tree stack: ", tree_stack)
	#print_debug("base tree path map: ", tree_stack[0].path_map)

	is_ready = true

	# Testing TREE overlays
	var tree2 = CVarTree.new()
	tree2.tree_name = "test tree"
	tree2.root_path = "user"
	#var client = CVarDirectory.new(tree2, &"client")

	tree2.add_cvar(CVar.new(&"display_name", "Player", "name used to identify player in the game"),"user")
	tree2.add_cvar(CVar.new(&"primary_color", "40ff20", "primary color used to identify player in the game"),"user")
	tree2.add_cvar(CVar.new(&"secondary_color", "808020", "secondary color used to identify player in the game"),"user")
	#tree2.root_dir.add(client)

	tree2.update_index()
	add_tree_to_stack(tree2)

	var tree3 = CVarTree.new()
	tree3.tree_name = "override test tree"
	tree3.root_path = "user"

	tree3.override_cvar(tree2.get_from_path("user.display_name"), "Overriden Player Name")
	tree3.override_cvar(tree2.get_from_path("user.primary_color"), "ff00ff")
	tree3.override_cvar(tree2.get_from_path("user.secondary_color"), "00ff00")

	tree3.update_index()
	add_tree_to_stack(tree3)


static func add_tree_to_stack(tree: CVarTree, force:bool = false):
	if not is_ready and not force:
		push_error("CVars: attempting to add a Tree to stack but CVars is not ready yet")
		return
	# the first tree added is the base tree
	if tree_stack.is_empty():
		# if so, let's make sure it's priority is 0:
		tree.priority = 0
		tree.uuid = UUID.from_string(BASE_TREE_RESERVED_UUID)
	else:
		# all subsequent trees added must have higher priority number to avoid collisions
		tree.priority = tree_stack.size()

	var priorities = []
	for i in tree_stack:
		priorities.append(i.priority)

	if priorities.has(tree.priority):
		push_error("CVar Service cannot add tree to stack: DUPLICATE PRIORITY! Tree priority: %d, existing priorities: %s" % [tree.priority, var_to_str(priorities)])
		return ERR_ALREADY_IN_USE

	# Take care of the root directory / path
	var existing_root_dir = get_cvar_from_path(tree.root_path)

	if existing_root_dir:
		push_error("CVars: adding Tree to stack, but the root directory \"%s\" already exists!" % tree.root_path)
		var old_root_dir = tree.root_dir
		tree.root_dir = existing_root_dir
		existing_root_dir.add(old_root_dir.contents.values())
		existing_root_dir.description = old_root_dir.description

	var root_parent_path = tree.root_path.rsplit(".", 2)[0]
	var existing_root_parent_dir = get_cvar_from_path(root_parent_path)

	print("Checking if direct parent to the root (\"%s\") dir exists" % root_parent_path)
	if existing_root_parent_dir:
		existing_root_parent_dir.add(tree.root_dir)
		print( "YES")
	else:
		print("NO")

	#Logger.log("CVars - adding tree to stack: Tree's root dir is \"%s\"" % tree.root_dir)
	#Logger.log("Which has name \"%s\" and path \"%s\"" % [tree.root_dir.directory_name, tree.root_dir.get_current_path()])
	#Logger.log("CVars adding tree to stack = Tree's root path is \"%s\"" % tree.root_path)

	# we need to walk the root path of the tree and make sure each directory in the path exists
	#if false:
		#var root_path_steps := tree.root_path.split('.')
		#var rebuilt_root_path := ""
		#var root_dir_steps : Array[CVarDirectory]
		#for path_step in root_path_steps:
			#if rebuilt_root_path.is_empty():
				#rebuilt_root_path = path_step
			#else:
				#rebuilt_root_path += "." + path_step
			#var dir = get_cvar_from_path(rebuilt_root_path)
			#if dir is CVarDirectory:
				#print("Directory under path \"%s\" exists" % rebuilt_root_path)
				##if not dir.directory_name == "": # root path of the entire config tree stack
			#else:
				#print("Directory under path \"%s\" does NOT exist yet" % rebuilt_root_path)
				##root_dir_steps.back().add(dir)


	tree_stack.append(tree)
	tree_stack.sort_custom(func(a,b): return true if a.priority > b.priority else false)

	Logger.log("Tree Stack (in order):", Logger.MessageType.INFO)
	for t in tree_stack:
		Logger.log([t.priority, "\t", t.tree_name], Logger.MessageType.NONE)


## Builds the DEFAULT CvarTree from scratch using HARD-CODED values
static func _get_default_cvar_tree() -> CVarTree:
	var new_tree = CVarTree.new()
	new_tree.tree_name = "base"
	new_tree.file_path = config_paths[0].path_join("base")
	new_tree.uuid = UUID.from_string(BASE_TREE_RESERVED_UUID) # reserved UUID
	new_tree.priority = 0 # reserved priority
	new_tree.description = "hard-coded framework defaults"
	new_tree.root_path = "" ##  mount path
	new_tree.root_dir = CVarDirectory.new(new_tree, "", "root of the built-in default config tree", UUID.new(PackedByteArray([0]))) ## override the default
	new_tree.root_dir.parent_tree = new_tree

	# TOP LEVEL DIRECTORIES

	var core = CVarDirectory.new(new_tree, &"core", "core cvars",UUID.new(PackedByteArray([1])))
	var user = CVarDirectory.new(new_tree, &"user", "user cvars",UUID.new(PackedByteArray([2])))
	var server = CVarDirectory.new(new_tree, &"server", "server cvars",UUID.new(PackedByteArray([3])))
	var client = CVarDirectory.new(new_tree, &"client", "client cvars",UUID.new(PackedByteArray([4])))
	var other = CVarDirectory.new(new_tree, &"other", "other cvars", UUID.new(PackedByteArray([5])))
	var runtime = CVarDirectory.new(new_tree, &"runtime", "runtime cvars", UUID.new(PackedByteArray([5])))

	new_tree.root_dir.add(core)
	new_tree.root_dir.add(user)
	new_tree.root_dir.add(server)
	new_tree.root_dir.add(client)
	new_tree.root_dir.add(other)
	new_tree.root_dir.add(runtime)


	var display_name = CVar.new(&"display_name", "player")

	user.add(display_name)

	var mods = CVarDirectory.new(new_tree, &"mods", "mod-specific cvars", UUID.new(PackedByteArray([5, 1])))
	var maps = CVarDirectory.new(new_tree, &"maps", "map-specific cvars", UUID.new(PackedByteArray([5, 2])))
	var mutators = CVarDirectory.new(new_tree, &"mutators", "mutator-specific cvars", UUID.new(PackedByteArray([5, 3])))

	other.add(mods)
	other.add(maps)
	other.add(mutators)

	var balance = CVarDirectory.new(new_tree, &"balance", "game balance configuration")
	var weapons = CVarDirectory.new(new_tree, &"weapons", "weapons balancing")
	server.add(balance)
	balance.add(weapons)

	var rl = CVarDirectory.new(new_tree, &"rocket_launcher", "rocket launcher balance")
	var ar = CVarDirectory.new(new_tree, &"assault_rifle", "assault rifle balancing")

	weapons.add(rl)
	weapons.add(ar)

	var bd = CVar.new("base_damage", 40, "rocket launcher base damage")
	var ms = CVar.new("magazine_size", 1, "how many rockets in a mag")
	var rt = CVar.new("reload_time_seconds", 0.6, "magazine reload time in seconds")
	rl.add([bd, ms, rt])

	var ar_bd = CVar.new("base_damage", 15, "assault rifle base damage")
	var ar_ms = CVar.new("magazine_size", 28, "assault rifle magazine size")
	var ar_rpm = CVar.new("rounds_per_minute", 450, "assault rifle RPM  (1/RPM = time per round)")
	var ar_rt = CVar.new("reload_time_seconds", 1.5, "magazine reload time in seconds")
	ar.add([ar_bd, ar_ms, ar_rpm, ar_rt])

	# make sure the tree is ready to answer queries
	new_tree.update_index()

	return new_tree


# TODO make it work with a stack of trees
static func find_cvar_paths_from_string(search_term: String) -> Array:
	var searched_tree = tree_stack.back()

	var matches : Array
	for match_path in searched_tree.path_map.keys():
		var score = search_term.similarity(match_path)
		if score > 0:
			var cvar = searched_tree.path_map[match_path]
			var type : String
			if cvar is CVar:
				type = "cvar"
			elif cvar is CVarDirectory:
				type = "cvardir" if not cvar.contents.is_empty() else "cvardir_empty"

			matches.append({
				"score" : score,
				"type" : type,
				"name" : match_path,
				})
	if matches.is_empty():
		return []

	matches.sort_custom(func(a,b): return true if a.score > b.score else false)

	return matches


static func get_cvar_from_path(cvar_path: String):
	if cvar_path == "" and is_ready: # special case - root dir of the entire config stack
		return tree_stack.front().root_dir
	elif cvar_path == "":
		return false

	var cvar
	#print("CVars - getting CVar from path %s" % cvar_path)
	#print("Current tree Stack is: %s" % str(tree_stack))
	var cvar_tree_stack = tree_stack
	for tree in tree_stack:
			cvar = tree.get_from_path(cvar_path)
			if is_instance_valid(cvar):
				break
	return cvar


# TODO: make sure this works with the tree stack
static func resolve_cvar_ref(cvar_ref: CVarRef) -> CVar:
	#print("Resolving a CVar Ref")
	assert(is_ready, "Attempted to resove a CVarRef but the tree is not ready")

	var cvar = null

	for tree in tree_stack:
		cvar = tree.get_from_uuid(cvar_ref.uuid)
		if not cvar:
			cvar = tree.get_from_path(cvar_ref.cvar_path)
		if is_instance_valid(cvar):
			break # otherwise carry on with the search to the next tree in stack

	if not cvar:
		push_error("Unable to resolve CVarRef with uuid: \"%s\" and path \"%s\"" % [cvar_ref.uuid, cvar_ref.cvar_path])
	elif cvar is CVarDirectory:
		push_error("CVarRef with uuid: \"%s\" and path \"%s\" resolves to a CVarDirectory!" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	else:
		push_error("CVarRef with uuid: \"%s\" and path \"%s\" does not exist!" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	return cvar
