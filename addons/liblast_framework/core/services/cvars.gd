## CVars is a global manager class that handles the CVar objects and everything related to them
@tool
class_name CVars
extends CoreService

const SERIALIZED_FORMAT_VERSION := 0
const BASE_TREE_RESERVED_UUID : String = "ffffffff-ffffffff-ffffffff-ffffffff-ffff"
enum CVAR_OBJECT_TYPE {TYPE_CVAR, TYPE_CVAR_DIR, TYPE_CVAR_REF }

static var config_paths: Array[String] = [
	"res://config/",
	"user://config/",
	]

static var is_tree_ready : bool = false

## A stack of CVarTrees holding the current configuration
static var tree_stack: Array[CVarTree]


func _init() -> void:
	add_tree_to_stack(_get_default_cvar_tree())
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
	var tree: CVarTree = CVars.tree_stack.front()
	for cvar_path in overrides.keys():
		var cvar = get_cvar_from_path(cvar_path)
		if cvar is CVar:
			Logger.log("CVars: creating override: [b]%s = %s[/b]" % [cvar_path, overrides[cvar_path]])
			tree.override_cvar(cvar, overrides[cvar_path])

	tree.update_index()
