@tool
# This class contains a heirarchy of CVars that can be attached to or overlaid on top of another
class_name CVarTree extends CVarDirectory

var file_path = "user://config.cvt"

#var file : FileAccess


func save_to_file(file_path : String = file_path):
	var file : FileAccess
	file = FileAccess.open(file_path, FileAccess.WRITE)

	var dict = self.to_dict()
	file.store_string(var_to_str(dict))
	var err = file.get_error()
	return err


static func load_from_file(file_path: String) -> CVarTree:
	var file : FileAccess
	file = FileAccess.open(file_path, FileAccess.READ)

	var dict = str_to_var(file.get_as_text())
	var err = file.get_error()
	if err != OK:
		return err
	file.close()

	return CVarTree.from_dict(dict)
