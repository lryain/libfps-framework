@tool
class_name CVarTree extends Resource
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
#
## The base tree is always mounted at root "" path, but overlay trees can be mounted at other
## directories like in "server.balance" possibly in "mods.your_mod"

const FILE_EXTENSION = ".cvt"  ## CVarTree

# Serialized Members
##############################

const SERIALIZED_MEMBERS := ["name", "description", "root", "is_enabled", "priority"]

var name: StringName = "unnamed"
var description = "unnamed cvar tree"

## Root directory of the tree. Analogous to a root directory in a Unix-like filesystem.
var root: CVar = CVar.new_dir(&"root", "root directory")
var is_enabled: bool = true

## cannot be negative priority used to order the tree stack (lower values put the tree lower in the
## tree stack. framework defaults has lowest possible priority)
var priority: int = 1000:
	set = _set_priority

# Static Functions
########################################


static func load_from_file(file_path: String) -> CVarTree:
	var file: FileAccess
	file = FileAccess.open(file_path + FILE_EXTENSION, FileAccess.READ)

	var dict = str_to_var(file.get_as_text())

	if dict is not Dictionary:
		push_error("Failed to deserialize a dictionary from the file")
		return null

	var err = file.get_error()
	if err != OK:
		return err
	file.close()
	var tree := CVarTree.from_dict(dict)

	tree.update_index()

	tree.is_loading = false
	return tree


static func from_dict(dict: Dictionary) -> CVarTree:
	var tree = CVarTree.new()
	var has_parse_error := false
	for member in SERIALIZED_MEMBERS:
		if not dict.has(member):
			has_parse_error = true
			push_error("Error parsing CVarTree from Dictionary:\nDictionary is missing %s" % member)
		else:
			tree.set(member, dict[member])

	return tree


# Methods
########################################


## Add a CVar to to this tree at the given path.
#
# If directories in path do not exist, they will be created.
# TODO: Add option for new path creation.
func add(cvar: CVar, path: String = "") -> Error:
	var path_cvars := path.split("/", false)
	if len(path_cvars) == 0:
		self.root.add(cvar)
		return OK

	var cvar_dir: CVar = self.root
	for i: int in path_cvars.size():
		var next_name := path_cvars[i] as StringName
		var cvars := cvar_dir.value as Array
		var filtered := cvars.filter(func(x): return x.name == next_name)
		if len(filtered) > 0:
			cvar_dir = filtered[0]
		else:
			var new_dir := CVar.new_dir(next_name, next_name)
			cvar_dir.add(new_dir)
			cvar_dir = new_dir

	cvar_dir.add(cvar)
	return OK


func save_to_file(file_path: String) -> Error:
	var file := FileAccess.open(file_path + FILE_EXTENSION, FileAccess.WRITE)

	var dict := self.to_dict()
	file.store_string(var_to_str(dict))

	return file.get_error()


func to_dict() -> Dictionary:
	var dict = {}
	for member in SERIALIZED_MEMBERS:
		dict[member] = self.get(member)

	return dict


# Overrides
########################################


func _init(name: StringName = &"", description = ""):
	self.name = name
	self.description = description


# Getters and Setters
########################################


func _set_priority(val: int) -> void:
	if val < 0:
		return

	priority = val
