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
	_test_tree_overlays()

	is_tree_ready = true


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

	print("Tree Stack (in order):")
	for t in tree_stack:
		print(t.priority, "\t", t.tree_name)


## Builds the DEFAULT CvarTree from scratch using HARD-CODED values
static func _get_default_cvar_tree() -> CVarTree:
	var base_tree = CVarTree.new()
	base_tree.tree_name = "base"
	base_tree.file_path = config_paths[0].path_join("base")
	base_tree.uuid = UUID.from_string(BASE_TREE_RESERVED_UUID)  # reserved UUID
	base_tree.priority = 0  # reserved priority
	base_tree.description = "hard-coded framework defaults"
	base_tree.root_path = ""  ##  mount path
	base_tree.root_dir = CVarDirectory.new(
		base_tree, "", "root of the built-in default config tree", UUID.new(PackedByteArray([0]))
	)  ## override the default root_dir

	# TOP LEVEL DIRECTORIES

	var core = CVarDirectory.new(base_tree, &"core", "core cvars", UUID.new(PackedByteArray([1])))
	var user = CVarDirectory.new(base_tree, &"user", "user cvars", UUID.new(PackedByteArray([2])))
	var server = CVarDirectory.new(
		base_tree, &"server", "server cvars", UUID.new(PackedByteArray([3]))
	)
	var client = CVarDirectory.new(
		base_tree, &"client", "client cvars", UUID.new(PackedByteArray([4]))
	)
	var other = CVarDirectory.new(
		base_tree, &"other", "other cvars", UUID.new(PackedByteArray([5]))
	)
	var runtime = CVarDirectory.new(
		base_tree, &"runtime", "runtime cvars", UUID.new(PackedByteArray([5]))
	)

	base_tree.root_dir.add([core, user, server, client, other, runtime])

	var mods = CVarDirectory.new(
		base_tree, &"mods", "mod-specific cvars", UUID.new(PackedByteArray([5, 1]))
	)
	var maps = CVarDirectory.new(
		base_tree, &"maps", "map-specific cvars", UUID.new(PackedByteArray([5, 2]))
	)
	var mutators = CVarDirectory.new(
		base_tree, &"mutators", "mutator-specific cvars", UUID.new(PackedByteArray([5, 3]))
	)

	other.add([mods, maps, mutators])

	var logs = CVarDirectory.new(base_tree, &"logs", "logger configuration")
	var styles = CVarDirectory.new(
		base_tree,
		&"styles",
		"rich print style BBtag strings to be used for console and stdout as prefixes"
	)
	core.add(logs)
	logs.add(styles)

	var information = CVar.new_var(
		&"information", "Information", TYPE_STRING, "[color=d0d0d0][b][INF][/b] [i]"
	)
	var default = CVar.new_var(&"default", "Information", TYPE_STRING, "[color=ffdd44]")
	var error = CVar.new_var(&"error", "Information", TYPE_STRING, "[color=ff4444][b][ERR][/b] [i]")
	var warning = CVar.new_var(
		&"warning", "Information", TYPE_STRING, "[color=ffff44][b][WRN][/b] [i]"
	)
	var error_stack = CVar.new_var(&"error_stack", "Information", TYPE_STRING, "[color=909090]\t")
	var radio = CVar.new_var(&"radio", "Information", TYPE_STRING, "[color=b0b0ff][b][RDO][/b] [i]")

	styles.add(information)
	styles.add(default)
	styles.add(error)
	styles.add(warning)
	styles.add(error_stack)
	styles.add(radio)

	var balance = CVarDirectory.new(base_tree, &"balance", "game balance configuration")
	var weapons = CVarDirectory.new(base_tree, &"weapons", "weapons balancing")
	server.add(balance)
	balance.add(weapons)

	var rl = CVarDirectory.new(base_tree, &"rocket_launcher", "rocket launcher balance")
	var ar = CVarDirectory.new(base_tree, &"assault_rifle", "assault rifle balancing")

	weapons.add(rl)
	weapons.add(ar)

	var bd = CVar.new_var("base_damage", "rocket launcher base damage", TYPE_FLOAT, 40.0)
	var ms = CVar.new_var("magazine_size", "how many rockets in a mag", TYPE_INT, 1)
	var rt = CVar.new_var("reload_time_seconds", "magazine reload time in seconds", TYPE_FLOAT, 0.6)
	rl.add([bd, ms, rt])

	var ar_bd = CVar.new_var("base_damage", "assault rifle base damage", TYPE_FLOAT, 15.0)
	var ar_ms = CVar.new_var("magazine_size", "assault rifle magazine size", TYPE_INT, 28)
	var ar_rpm = CVar.new_var(
		"rounds_per_minute", "assault rifle RPM  (1/RPM = time per round)", TYPE_FLOAT, 450.0
	)
	var ar_rt = CVar.new_var(
		"reload_time_seconds", "magazine reload time in seconds", TYPE_FLOAT, 1.5
	)
	ar.add([ar_bd, ar_ms, ar_rpm, ar_rt])

	# make sure the tree is ready to answer queries
	base_tree.update_index()

	return base_tree


# TODO make it work with a stack of trees
static func find_cvar(search_term: String):
	var matches : Array

	var best_match_path : String
	var best_match_score : float = -1

	for match_path in tree_stack[0].path_map.keys():
		var score = search_term.similarity(match_path)
		matches.append({score : match_path})
		if score > best_match_score:
			best_match_score = score
			best_match_path = match_path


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
	return cvar


static func _test_tree_overlays() -> void:
	# Testing TREE overlays
	var tree2 = CVarTree.new()
	tree2.priority = 1
	tree2.tree_name = "second tree"

	tree2.add_cvar(
		CVar.new_var(
			&"display_name", "name used to identify player in the game", TYPE_STRING, "Player"
		),
		"user"
	)

	tree2.add_cvar(
		CVar.new_var(
			&"primary_color",
			"primary color used to identify player in the game",
			TYPE_STRING,
			"40ff20"
		),
		"user"
	)

	tree2.add_cvar(
		CVar.new_var(
			&"secondary_color",
			"secondary color used to identify player in the game",
			TYPE_STRING,
			"808020"
		),
		"user"
	)
	add_tree_to_stack(tree2)

	var tree3 = CVarTree.new()
	tree3.priority = 2
	tree3.tree_name = "third tree"

	add_tree_to_stack(tree3)

	is_tree_ready = true
