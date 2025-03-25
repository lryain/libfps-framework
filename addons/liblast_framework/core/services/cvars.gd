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


static var is_tree_ready : bool = false

## A stack of CVarTrees holding the current configuration

static var tree_stack: Array[CVarTree] ## directory_name : CVarDirectory / cvar_name : CVar


static func _static_init() -> void:
	# Get the first layer of config - hardcoded framework defaults
	add_tree_to_stack(_get_default_cvar_tree())
	#print_debug("tree stack: ", tree_stack)
	#print_debug("base tree path map: ", tree_stack[0].path_map)

	# Testing TREE overlays
	var tree2 = CVarTree.new()
	tree2.priority = 1
	#tree2.root_dir = CVarDirectory.new(tree2, "root")
	tree2.tree_name = "second tree"
	#var client = CVarDirectory.new(tree2, &"client")

	tree2.add_cvar(CVar.new(&"display_name", "Player", "name used to identify player in the game"),"user")
	tree2.add_cvar(CVar.new(&"primary_color", "40ff20", "primary color used to identify player in the game"),"user")
	tree2.add_cvar(CVar.new(&"secondary_color", "808020", "secondary color used to identify player in the game"),"user")
	#tree2.root_dir.add(client)
	add_tree_to_stack(tree2)

	var tree3 = CVarTree.new()
	tree3.priority = 2
	tree3.tree_name = "third tree"



	#tree3.override_cvar(CVar.new(&"display_name", "Player", "name used to identify player in the game"),"user")
	#tree3.override_cvar(CVar.new(&"primary_color", "40ff20", "primary color used to identify player in the game"),"user")
	#tree3.override_cvar(CVar.new(&"secondary_color", "808020", "secondary color used to identify player in the game"),"user")



	add_tree_to_stack(tree3)

	#tree.save_to_file()
	#print("CVarTree file %s is missing, recreated a default Cvar Tree" % tree_file_path)

	#tree.update_path_map() # build path map based on loaded contents
	#print(tree.path_map)

	is_tree_ready = true
	#print("CVarTree is READY")
	#print(tree.hash_map)
	#print(tree.uuid_map)

static func add_tree_to_stack(tree: CVarTree):
	# is the tree being added a reserved default base tree?
	if tree.uuid == UUID.from_string(BASE_TREE_RESERVED_UUID):
		# in that case, the tree_stack must be empty, because that one MUST be added first
		if tree_stack.is_empty():
			# if so, let's make sure it's priority is 0:
			tree.priority = 0
		else:
			# otherwise report an error
			push_error("CVar Service cannot add a base tree if the tree stack is not empty")
			return ERR_ALREADY_EXISTS

	var priorities = []
	for i in tree_stack:
		priorities.append(i.priority)

	if priorities.has(tree.priority):
		push_error("CVar Service cannot add tree to stack: DUPLICATE PRIORITY! Tree priority: %d, existing priorities: %s" % [tree.priority, var_to_str(priorities)])
		return ERR_ALREADY_IN_USE

	tree_stack.append(tree)
	tree_stack.sort_custom(func(a,b): return true if a.priority > b.priority else false)

	#print("Tree Stack (in order):")
	#for t in tree_stack:
		#print(t.priority, "\t", t.tree_name)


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

	### LOG STYLES
	var logs = CVarDirectory.new(new_tree, &"logs", "logger configuration")
	var styles = CVarDirectory.new(new_tree, &"styles", "rich print style BBtag strings to be used for console and stdout as prefixes")
	core.add(logs)
	logs.add(styles)

	var log_styles: Array

	#log_styles.append(CVar.new(&"none",		"[color=ffdd44]")) #
	#log_styles.append(CVar.new(&"info",		"[color=d0d0d0]"))
	#log_styles.append(CVar.new(&"error",	"[b][color=ff4444]"))
	#log_styles.append(CVar.new(&"warning",	"[color=ffff44]"))
	#log_styles.append(CVar.new(&"question",	"[color=909090]"))
	#log_styles.append(CVar.new(&"success",	"[color=303090]"))
	#log_styles.append(CVar.new(&"failure",	"[color=ff8080]"))
	#log_styles.append(CVar.new(&"panic",	"[b][color=909090]"))
	#log_styles.append(CVar.new(&"radio",	"[color=b0b0ff]"))

	log_styles.append(CVarDirectory.new(new_tree, &"none").with([
		CVar.new(&"color",	Color("808080")),
		CVar.new(&"prefix", " · ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"info").with([
		CVar.new(&"color",	Color("80a0ff")),
		CVar.new(&"prefix", "[ℹ]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"error").with([
		CVar.new(&"color",	Color("ff2020")),
		CVar.new(&"prefix", "[x]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", true),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"warning").with([
		CVar.new(&"color",	Color("ffa020")),
		CVar.new(&"prefix", "[!]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"question").with([
		CVar.new(&"color",	Color("20ff2f")),
		CVar.new(&"prefix", "[ℹ]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"success").with([
		CVar.new(&"color",	Color("20ff80")),
		CVar.new(&"prefix", "[✓]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	#log_styles.append(CVaDirectoryr.new(&"failure",	"[color=ff8080]"))
	log_styles.append(CVarDirectory.new(new_tree, &"panic").with([
		CVar.new(&"color",	Color("ff2020")),
		CVar.new(&"prefix", "[↯]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"passthrough").with([
		CVar.new(&"color",	Color("808080")),
		CVar.new(&"prefix", "  ", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", true),
		]))
	log_styles.append(CVarDirectory.new(new_tree, &"radio").with([
		CVar.new(&"color",	Color("b0b0ff")),
		CVar.new(&"prefix", "[R]", "", Variant.Type.TYPE_STRING),
		CVar.new(&"bold", false),
		CVar.new(&"italics", false),
		]))


	#MessageType.NONE: " · ",
	#MessageType.INFO: '[color=80a0ff][ℹ][/color]',
	#MessageType.WARNING: "[color=ffa020][!][/color]",
	#MessageType.QUESTION: "[color=20ff2f][?][/color]",
	#MessageType.ERROR: "[color=ff2020][x][/color]",
	#MessageType.SUCCESS: "[color=20ff80][✓][/color]",
	#MessageType.PANIC: "[color=ff2020][💀]",
	#MessageType.PASSTHROUGH: "[color=808080] - [/color]",
	#MessageType.RADIO: "[color=808080] - [/color]",
	#}

	styles.add(log_styles)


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
	#print_debug("base tree path map: ", new_tree.path_map)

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
	#print("CVar search matches (sorted): ")
	#for m in matches:
		#print(" · %.02f - %s" % [m[0], m[1]])

	return matches


static func get_cvar_from_path(cvar_path: String):
	var cvar
	for tree in tree_stack:
			cvar = tree.get_from_path(cvar_path)
			if is_instance_valid(cvar):
				break
	return cvar


# TODO: make sure this works with the tree stack
static func resolve_cvar_ref(cvar_ref: CVarRef) -> CVar:
	#print("Resolving a CVar Ref")
	assert(is_tree_ready, "Attempted to resove a CVarRef but the tree is not ready")

	var cvar = null

	for tree in tree_stack:
		cvar = tree.get_from_uuid(cvar_ref.uuid)
		if not cvar:
			cvar = tree.get_from_path(cvar_ref.cvar_path)
		if is_instance_valid(cvar):
			break # otherwise carry on with the search to the next tree in stack

	if not cvar:
		push_error("Unable to resolve CVarRef with uuid: \"%s\" and path \"%s\"" % [cvar_ref.uuid, cvar_ref.cvar_path])
	if cvar is CVarDirectory:
		push_error("CVarRef with uuid: \"%s\" and path \"%s\" resolves to a CVarDirectory!" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	else:
		push_error("CVarRef with uuid: \"%s\" and path \"%s\" does not exist!" % [cvar_ref.uuid, cvar_ref.cvar_path])
		return null
	return cvar

#static func load
