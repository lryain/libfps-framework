@tool
class_name CVars
extends CoreService
## Provides a CVar system that handles game configuration variables

const SERIALIZED_FORMAT_VERSION := 0

# Emitted every time a Cvar is changed
#signal cvar_changed(cvar_uuid:PackedByteArray, value:Variant)

static var config_paths: Array[String] = [
	"res://config/",
	"user://config/",
]

static var is_tree_ready: bool = false

## A stack of CVarTrees holding the current configuration

static var tree_stack: Array[CVarTree]  ## directory_name : CVarDirectory / cvar_name : CVar


static func _static_init() -> void:
	# Get the first layer of config - hardcoded framework defaults
	add_tree_to_stack(_get_default_cvar_tree())
	_test_tree_overlays()

	is_tree_ready = true


static func add_tree_to_stack(tree: CVarTree):
	if tree_stack.is_empty():
		# First tree added is the base tree, so force the correct priority.
		tree.priority = 0

	var priorities := []
	for stack_tree: CVarTree in tree_stack:
		priorities.append(stack_tree.priority)

	if priorities.has(tree.priority):
		push_error(
			(
				"CVar Service cannot add tree to stack: DUPLICATE PRIORITY! Tree priority: %d, existing priorities: %s"
				% [tree.priority, var_to_str(priorities)]
			)
		)
		return ERR_ALREADY_IN_USE

	tree_stack.append(tree)
	tree_stack.sort_custom(
		func(a: CVarTree, b: CVarTree): return true if a.priority > b.priority else false
	)

	print("Tree Stack (in order):")
	for stack_tree: CVarTree in tree_stack:
		print(stack_tree.priority, "\t", stack_tree.name)


## Builds the DEFAULT CvarTree from scratch using HARD-CODED values
static func _get_default_cvar_tree() -> CVarTree:
	var base_tree := CVarTree.new("base", "hard-coded framework defaults")
	base_tree.priority = 0  # reserved priority
	base_tree.root = CVar.new_dir("root", "root of the built-in default config tree")

	# TOP LEVEL DIRECTORIES

	var core = CVar.new_dir(&"core", "core cvars")
	var user = CVar.new_dir(&"user", "user cvars")
	var server = CVar.new_dir(&"server", "server cvars")
	var client = CVar.new_dir(&"client", "client cvars")
	var other = CVar.new_dir(&"other", "other cvars")
	var runtime = CVar.new_dir(&"runtime", "runtime cvars")

	base_tree.root.add([core, user, server, client, other, runtime])

	var mods = CVar.new_dir(&"mods", "mod-specific cvars")
	var maps = CVar.new_dir(&"maps", "map-specific cvars")
	var mutators = CVar.new_dir(&"mutators", "mutator-specific cvars")

	other.add([mods, maps, mutators])

	var logs = CVar.new_dir(&"logs", "logger configuration")
	var styles = CVar.new_dir(
		&"styles", "rich print style BBtag strings to be used for console and stdout as prefixes"
	)
	core.add(logs)
	logs.add(styles)

	var information = CVar.new_var(&"information", "Information", "[color=d0d0d0][b][INF][/b] [i]")
	var default = CVar.new_var(&"default", "Information", "[color=ffdd44]")
	var error = CVar.new_var(&"error", "Information", "[color=ff4444][b][ERR][/b] [i]")
	var warning = CVar.new_var(&"warning", "Information", "[color=ffff44][b][WRN][/b] [i]")
	var error_stack = CVar.new_var(&"error_stack", "Information", "[color=909090]\t")
	var radio = CVar.new_var(&"radio", "Information", "[color=b0b0ff][b][RDO][/b] [i]")

	styles.add(information)
	styles.add(default)
	styles.add(error)
	styles.add(warning)
	styles.add(error_stack)
	styles.add(radio)

	var balance = CVar.new_dir(&"balance", "game balance configuration")
	var weapons = CVar.new_dir(&"weapons", "weapons balancing")
	server.add(balance)
	balance.add(weapons)

	var rl = CVar.new_dir(&"rocket_launcher", "rocket launcher balance")
	var ar = CVar.new_dir(&"assault_rifle", "assault rifle balancing")

	weapons.add(rl)
	weapons.add(ar)

	var bd = CVar.new_var("base_damage", "rocket launcher base damage", 40.0)
	var ms = CVar.new_var("magazine_size", "how many rockets in a mag", 1)
	var rt = CVar.new_var("reload_time_seconds", "magazine reload time in seconds", 0.6)
	rl.add([bd, ms, rt])

	var ar_bd = CVar.new_var("base_damage", "assault rifle base damage", 15.0)
	var ar_ms = CVar.new_var("magazine_size", "assault rifle magazine size", 28)
	var ar_rpm = CVar.new_var(
		"rounds_per_minute", "assault rifle RPM  (1/RPM = time per round)", 450.0
	)
	var ar_rt = CVar.new_var("reload_time_seconds", "magazine reload time in seconds", 1.5)
	ar.add([ar_bd, ar_ms, ar_rpm, ar_rt])

	return base_tree


# TODO make it work with a stack of trees
static func find_cvar(search_term: String):
	var matches: Array

	var best_match_path: String
	var best_match_score: float = -1

	for match_path in tree_stack[0].path_map.keys():
		var score = search_term.similarity(match_path)
		matches.append({score: match_path})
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
			break  # otherwise carry on with the search to the next tree in stack

	if not cvar:
		push_error(
			(
				'Unable to resolve CVarRef with uuid: "%s" and path "%s"'
				% [cvar_ref.uuid, cvar_ref.cvar_path]
			)
		)
	return cvar


static func _test_tree_overlays() -> void:
	# Testing TREE overlays
	var tree2 := CVarTree.new()
	tree2.priority = 1
	tree2.name = "second tree"

	tree2.add(
		CVar.new_var(&"display_name", "name used to identify player in the game", "Player"), "user"
	)

	tree2.add(
		CVar.new_var(
			&"primary_color", "primary color used to identify player in the game", "40ff20"
		),
		"user"
	)

	tree2.add(
		CVar.new_var(
			&"secondary_color", "secondary color used to identify player in the game", "808020"
		),
		"user"
	)
	add_tree_to_stack(tree2)

	var tree3 := CVarTree.new()
	tree3.priority = 2
	tree3.name = "third tree"

	tree3.add(CVar.new_var(&"favorite_number", "favorite number", 13))

	add_tree_to_stack(tree3)

	is_tree_ready = true
