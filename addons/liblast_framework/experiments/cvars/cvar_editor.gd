class_name CVarEditor extends Control

var services = {}
var _lfa_token : PackedByteArray

@export var cvar : CVar
@export var cvar_directory : CVarDirectory
@export var cvar_ref : CVarRef

var adding_cvar : bool = false
var added_cvar_parent : TreeItem

var items : Array

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%CVarProperties.hide()
	%CVarDirectoryProperties.hide()
	%CVarProperties.hide()
	%CVarTreeLayerList.hide()

	# need to wait for services to get populated from outside
	while services.is_empty():
		await get_tree().process_frame

	var root : TreeItem = %Tree.create_item()
	%Tree.hide_root = true
	root.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	root.set_custom_color(0, Color(0.6, 0.4, 0.4))
	root.set_text(0, "root")

	walk_cvar_dir(root, services.CVars.tree.root_dir)


func walk_cvar_dir(root : TreeItem, dir: CVarDirectory):
	for i in dir.contents.keys():
		var item : TreeItem = %Tree.create_item(root)
		item.set_text(0, i)
		item.set_metadata(0, dir.contents[i]) # save reference to the CVar object to custom metadata
		if dir.contents[i] is CVarDirectory:
			item.set_custom_color(0, Color.DARK_GRAY)
			walk_cvar_dir(item, dir.contents[i])
		else:
			item.set_custom_color(0, Color.WHITE)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_tree_cell_selected() -> void:
	var item : TreeItem = %Tree.get_selected()
	var cvar_item = item.get_metadata(0)

	%AddCVarButton.visible = adding_cvar

	if adding_cvar:
		if cvar_item is CVarDirectory:
			added_cvar_parent = item
			%CVarPath.text = cvar_item.get_current_path()
			return
		else:
			# prevent selecting a cell that is not a CVarDirectory
			%Tree.set_selected(added_cvar_parent, 0)
			return

	%CVarPath.text = cvar_item.get_current_path()

	# show appropriate property list
	%CVarProperties.visible = cvar_item is CVar
	%CVarDirectoryProperties.visible = cvar_item is CVarDirectory

	# Only when a Directory is selected can the user create a new Cvar or CVarDirectory
	%NewCVarButton.disabled = not cvar_item is CVarDirectory
	%NewCVarDirButton.disabled = not cvar_item is CVarDirectory

	if cvar_item is CVar:
		#%CVarPath.text = cvar_item.cvar_path
		%CVarName.text = cvar_item.cvar_name
		%CVarValue.text = str(cvar_item.value)

	if cvar_item is CVarDirectory:
		%CvarDirectoryName.text = cvar_item.directory_name




func _on_c_var_name_text_submitted(new_text: String) -> void:
	## Renaming a CVar
	var item : TreeItem = %Tree.get_selected()
	var cvar_item = item.get_metadata(0)

	cvar_item.cvar_name = new_text


func _on_c_var_value_text_submitted(new_text: String) -> void:
	var value : Variant = str_to_var(new_text)

	if value == null:
		%CVarValue.select_all()
		return

	## Changing CVar value
	var item : TreeItem = %Tree.get_selected()
	var cvar_item = item.get_metadata(0)

	cvar_item.value = value

	%CVarValue.deselect()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			services.CVars.tree.save_to_file()


func _on_save_tree_pressed() -> void:
	print("Saving CVarTree...")
	services.CVars.tree.save_to_file()


func _on_delete_saved_tree_pressed() -> void:
	DirAccess.remove_absolute(services.CVars.tree.file_path)


func _on_new_c_var_button_pressed() -> void:
	## Creating a new CVar
	adding_cvar = true

	%CVarProperties.show()
	%CVarDirectoryProperties.hide()
	%AddCVarButton.show()

	# get the currently selected CVarDirectory
	added_cvar_parent = %Tree.get_selected()
	#var dir = added_cvar_parent.get_metadata(0)
	#%CVarPath.text = dir.get_current_path()

	%CVarName.clear()
	%CVarValue.clear()
	%CVarDescription.clear()

func _on_add_c_var_button_pressed() -> void:
	var new_cvar = CVar.new(%CVarName.text as StringName, str_to_var(%CVarValue.text),\
			%CVarDescription.text, UUID.new(), UUID.new(PackedByteArray(), true))

	var parent_dir : CVarDirectory = added_cvar_parent.get_metadata(0)

	parent_dir.add(new_cvar)

	var new_item : TreeItem = %Tree.create_item(added_cvar_parent)
	new_item.set_text(0, new_cvar.cvar_name as String)
	new_item.set_custom_color(0, Color.WHITE)
	new_item.set_metadata(0, new_cvar) # save reference to the CVar object to custom metadata

	%AddCVarButton.hide()
	adding_cvar = false
	%Tree.set_selected(new_item, 0)
