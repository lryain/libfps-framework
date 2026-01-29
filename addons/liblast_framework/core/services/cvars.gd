## CVars is a global manager class that handles the CVar objects and everything related to them
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION := 0
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

static var config_paths: Array[String] = [
	"res://config",
	"user://config",
	]

const FILE_EXTENSION = ".cvt" ## CVT = CVar Tree
const BASE_CONFIG_NAME: String = "base"
const USER_CONFIG_NAME: String = "user"

static var is_tree_ready : bool = false

## A stack of CVarTrees holding the current configuration
static var tree_stack: Array[CVarTree]


func _init() -> void:
	# ensure that config directories exist
	for path in config_paths:
		DirAccess.make_dir_recursive_absolute(path)

	add_tree_to_stack(_get_default_cvar_tree())
	
	## load all config files as overlay CVarTrees
	for config_path in config_paths:
		for config_file in DirAccess.get_files_at(config_path):
			if config_file.ends_with(FILE_EXTENSION):
				if config_file == BASE_CONFIG_NAME:
					Log.log("CVars: skipping loading %s config file, using hard-coded one instead" % BASE_CONFIG_NAME, Log.Type.INFO)
					continue
				add_tree_to_stack(CVarTree.load_from_file(config_path.path_join(config_file)))
				
	
	#if FileAccess.file_exists(config_paths[1].path_join(user_config_file_path)):

	is_tree_ready = true


static func add_tree_to_stack(tree: CVarTree):
	# is the tree being added the base tree?
	if tree_stack.is_empty():
		# if so, let's make sure it's priority is 0:
		tree.priority = 0
		Log.log("CVars: adding base tree to stack", Log.Type.INFO)

	var priorities = []
	for i in tree_stack:
		priorities.append(i.priority)

	if priorities.has(tree.priority):
		push_error("CVar Service cannot add tree to stack: DUPLICATE PRIORITY! Tree priority: %d, existing priorities: %s" % [tree.priority, var_to_str(priorities)])
		return ERR_ALREADY_IN_USE

	tree_stack.append(tree)
	_sort_tree_stack()


static func _sort_tree_stack():
	tree_stack.sort_custom(func(a,b): return true if a.priority > b.priority else false)


## Builds the DEFAULT CvarTree from scratch using HARD-CODED values
static func _get_default_cvar_tree() -> CVarTree:
	return DefaultCVarTree.new()


# TODO make this work with a stack of trees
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
	var cvar
	for tree in tree_stack:
			cvar = tree.get_from_path(cvar_path)
			if is_instance_valid(cvar):
				break
	return cvar


# TODO: make sure this works with the tree stack
static func resolve_cvar_ref(cvar_ref: CVarRef) -> CVar:
	#print("Resolving a CVar Ref")
	if not is_tree_ready:
		push_warning("Attempted to resove a CVarRef but the tree is not ready")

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
	#else:
		#push_error("CVarRef with uuid: \"%s\" and path \"%s\" does not exist!" % [cvar_ref.uuid, cvar_ref.cvar_path])
		#return null
	return cvar


func apply_cvar_overrides(overrides: Dictionary[String, Variant]) -> void:
	var override_tree = CVarTree.new()
	override_tree.tree_name = "commandline overrides"
	override_tree.file_path = CVars.config_paths[0].path_join("commandline_overrires")
	override_tree.description = "temporary CVar overrides as requested with commandline arguments"
	override_tree.read_only = true
	override_tree.priority = 1
	override_tree.uuid = UUID.new(PackedByteArray([1]))

	for cvar_path in overrides.keys():
		var cvar = get_cvar_from_path(cvar_path)
		if cvar is CVar:
			Log.log("CVars: creating override: [b]%s = %s[/b]" % [cvar_path, overrides[cvar_path]])
			override_tree.override_cvar(cvar, overrides[cvar_path])

	override_tree.update_index()
	add_tree_to_stack(override_tree)
