@tool
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
class_name CVarTree extends CVarDirectory

var file_path = "user://tree.cvt"

#var file : FileAccess


func save():
	pass


static func load_from_file(file_path: String) -> CVarTree:
	var file : FileAccess
	file = FileAccess.open(file_path, FileAccess.READ)

	var dict = str_to_var(file.get_as_text())

	dict.tree

	var tree = CVarTree.new("", Core.LFPermissionFlags.LFP_CORE_READ & Core.LFPermissionFlags.LFP_USER_READ, "Root of a CVar tree")

	return tree
