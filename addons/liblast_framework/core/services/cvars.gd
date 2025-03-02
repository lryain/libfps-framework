@tool
class_name CVars
extends CoreService
## Provides a CVar system that handles game configuration variables

## A stack of CVarTrees holding the current configuration
static var tree_stack: Array[CVarTree]
static var is_tree_ready: bool = false

# Overrides
########################################


static func _static_init() -> void:
	add_tree_to_stack(_get_default_cvar_tree())
	_test_tree_overlays()
	is_tree_ready = true


# Functions
########################################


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


## Get cvar at path from the lowest priority tree in the stack
##
## TODO: Handle other trees in the stack
static func get_cvar(path: String) -> CVar:
	var base_priority_matches := tree_stack.filter(func(x: CVarTree): return x.priority == 0)
	if base_priority_matches.is_empty():
		push_error("Missing a base tree in stack with priority == 0.")
		return null

	var tree := base_priority_matches[0] as CVarTree

	return tree.get_cvar(path)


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
