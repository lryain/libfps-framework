class_name CVarEditor extends Control
## This is the LiblastFramework CVarEditor GUI

@export var cvar_test_field : CVar ## For testing future inspector widgets
@export var cvar_ref_test_field : CVarRef ## For testing future inspector widgets
@export var cvar_directory_test_field : CVarDirectory ## For testing future inspector widgets
@export var cvar_tree_test_field : CVarTree ## For testing future inspector widgets

var icon_cvardir_closed =	 	preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_closed_icon.tres")
var icon_cvardir_open = 		preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_open_icon.tres")
var icon_cvardir_closed_empty =	preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_closed_empty_icon.tres")
var icon_cvardir_open_empty = 	preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_open_empty_icon.tres")
var icon_cvar = 				preload("res://addons/liblast_framework/gui/cvar_editor/cvar_icon.tres")
var icon_cvartree =				preload("res://addons/liblast_framework/gui/cvar_editor/cvartree_icon.tres")

var is_adding_cvar : bool = false ## Some features work differently when the user has a new CVar on the table
var added_cvar_parent : TreeItem ## The usere can change the parent of the created CVar, it's kept here
var currently_selected_cvar : CVar: ## Reference to the currently selected CVar resource. A value of `null` signifies that something else is selected (a CVarDirectory for example)
	set(value):
		if value == currently_selected_cvar: # Ignore repeated clicks
			return
		if is_instance_valid(currently_selected_cvar): # If a valid CVar was previously selected
			currently_selected_cvar.value_changed.disconnect(on_cvar_value_changed) # Stop listening for changes
		if value == null: # User selected not a CVar (a CVarDirectory)
			currently_selected_cvar = null
			return
		if not is_instance_valid(value): # If the new selection is NULL, end here
			return
		# for a valid CVar keep going
		currently_selected_cvar = value
		currently_selected_cvar.value_changed.connect(on_cvar_value_changed) # Listen to changes
		# Update the UI
		%CVarName.text = currently_selected_cvar.cvar_name
		if not %CVarValue.has_focus(): # avoid changing the text while the user is typing
			%CVarValue.text = var_to_str(currently_selected_cvar.value)
		%CVarType.select(%CVarType.get_item_index(currently_selected_cvar.value_type)) # set proper data type
		if not %CVarDescription.has_focus(): # try not to
			%CVarDescription.text = currently_selected_cvar.description


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%CVarProperties.hide()
	%CVarDirectoryProperties.hide()
	%CVarProperties.hide()
	%CVarTreeLayerList.hide()

	%CVarType.clear()


	# add all variant types to the CVarType dropdown
	var type_idx: int = 1
	while true:
		var variant = type_convert(1,type_idx)
		if variant != null:
			%CVarType.add_item(type_string(typeof(variant)), type_idx)
			type_idx += 1
		else:
			break

	# need to wait for services to get populated from outside
	#while services.is_empty():
		#await get_tree().process_frame

	while not get_node_or_null("%WritePermissionState"):
		await get_tree().process_frame
	populate_ui()


func populate_ui():
	var root : TreeItem = %Tree.create_item()
	%Tree.hide_root = true
	root.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	root.set_custom_color(0, Color(0.6, 0.4, 0.4))
	root.set_text(0, "root")

	#print("CVars.tree_stack:", CVars.tree_stack)

	%TreeSelector.clear()
	for tree in CVars.tree_stack:
		%TreeSelector.add_item(tree.tree_name, tree.priority)
		var tree_idx = %TreeSelector.get_item_index(tree.priority)
		%TreeSelector.set_item_tooltip(tree_idx, tree.description)
		%TreeSelector.set_item_icon(tree_idx, icon_cvartree)
		%TreeSelector.set_item_metadata(tree_idx, tree)
		walk_cvar_tree(root, tree) # start at the CVarTree root directory

	%TreeSelector.select(%TreeSelector.item_count - 1) # select lowest level (base)
	_on_tree_selector_item_selected(%TreeSelector.selected) # update styling


## Recursively explore a CVarDirectory and build TreeItems that represent it
func walk_cvar_tree(root : TreeItem, what):
	if not is_instance_valid(what):
		push_error("CVar Editor: cannot parse %s" % [what])
		return

	var dir
	if what is CVarTree:
		dir = what.root_dir
	elif what is CVarDirectory:
		dir = what


	if not is_instance_valid(dir):
		push_error("CVar Editor: item is not a CVarDirectry: %s" % [inst_to_dict(what)])
		return

	if dir.contents.is_empty():
		#push_warning("CVar Editor: CVarDirectory %s in tree %s is empty" % [dir.directory_name, dir.parent_tree.tree_name])
		return


	for i in dir.contents.keys():
		var item : TreeItem = %Tree.create_item(root)
		item.set_text(0, i)
		item.set_metadata(0, dir.contents[i]) # save reference to the CVar object to custom metadata
		if dir.contents[i] is CVarDirectory:
			if dir.contents[i].contents.is_empty():
				item.set_icon(0, icon_cvardir_open_empty)
			else:
				item.set_icon(0, icon_cvardir_open)

			walk_cvar_tree(item, dir.contents[i])
		else:
			item.set_icon(0, icon_cvar)
			if dir.contents[i].is_override:
				item.set_custom_color(0, Color.YELLOW)
			else:
				item.set_custom_color(0, Color.WHITE)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_tree_cell_selected() -> void:
	var item : TreeItem = %Tree.get_selected()
	var cvar_item = item.get_metadata(0)

	%AddCVarButton.visible = is_adding_cvar

	if is_adding_cvar:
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

	%CopyReferenceButton.disabled = not cvar_item is CVar
	%DeleteButton.disabled = not cvar_item is CVar

	# Only when a Directory is selected can the user create a new CVar or CVarDirectory
	%NewCVarButton.disabled = not cvar_item is CVarDirectory
	%NewCVarDirButton.disabled = not cvar_item is CVarDirectory

	if cvar_item is CVar:
		currently_selected_cvar = cvar_item

	if cvar_item is CVarDirectory:
		currently_selected_cvar = null
		%CvarDirectoryName.text = cvar_item.directory_name
		%CVarType.select(-1)
		%CVarDirectoryDescription.text = cvar_item.description

		## Updating CVarDir's tree item icon

	%UUID.text = str(cvar_item.uuid)
	%ParentTree.text = str(cvar_item.parent_tree.tree_name)


func _on_c_var_name_text_submitted(new_text: String) -> void:
	if is_adding_cvar:
		return
	## Renaming a CVar
	var item : TreeItem = %Tree.get_selected()
	var cvar_item = item.get_metadata(0)

	cvar_item.cvar_name = new_text


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			pass
			#CVars.tree.save_to_file()


func _on_save_tree_pressed() -> void:
	print("Saving active CVarTree...")
	var tree: CVarTree = %TreeSelector.get_selected_metadata()
	tree.save_to_file()


func _on_delete_saved_tree_pressed() -> void:
	DirAccess.remove_absolute(CVars.tree_stack.back().file_path)


func _on_new_c_var_button_pressed() -> void:
	## Creating anew CVar
	is_adding_cvar = true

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
	%CVarType.select(-1)

func _on_add_c_var_button_pressed() -> void:
	var new_cvar = CVar.new(%CVarName.text as StringName, str_to_var(%CVarValue.text),\
			%CVarDescription.text, %CVarType.get_selected_id() as Variant.Type,\
			UUID.new())

	var parent_dir : CVarDirectory = added_cvar_parent.get_metadata(0)

	parent_dir.add(new_cvar)

	var new_item : TreeItem = %Tree.create_item(added_cvar_parent)
	new_item.set_text(0, new_cvar.cvar_name as String)
	new_item.set_custom_color(0, Color.WHITE)
	new_item.set_icon(0, icon_cvar)
	new_item.set_metadata(0, new_cvar) # save reference to the CVar object to custom metadata

	%AddCVarButton.hide()
	is_adding_cvar = false
	%Tree.set_selected(new_item, 0)


func on_cvar_value_changed(value):
	if %CVarValue.has_focus():
		return
	%CVarValue.text = var_to_str(value)


func _on_c_var_type_item_selected(index: int) -> void:
	if is_adding_cvar:
		return

	print("CVar Type is changed to ", type_string(%CVarType.get_item_id(index) as Variant.Type))

	currently_selected_cvar.value_type = %CVarType.get_item_id(index) # update cvar type
	#currently_selected_cvar.value = cvar_item.value # update the cvar value


func _on_c_var_description_text_changed() -> void:
	if is_adding_cvar:
		return
	currently_selected_cvar.description = %CVarDescription.text


func _on_c_var_value_focus_exited() -> void:
	if is_adding_cvar:
		return

	if is_instance_valid(currently_selected_cvar):
		currently_selected_cvar.value = type_convert( str_to_var(%CVarValue.text), currently_selected_cvar.value_type)


func _on_delete_button_pressed() -> void:
	if not is_instance_valid(currently_selected_cvar):
		return
	assert(%Tree.get_selected().get_metadata(0) == currently_selected_cvar,\
			"Currectly selected cvar is %s but the Tree's selection is %s" %\
			[str(currently_selected_cvar, %Tree.get_selected().get_metadata(0))])
	currently_selected_cvar.delete()
	%Tree.get_selected().free()
	currently_selected_cvar = null


func _on_copy_reference_button_pressed() -> void:
	var ref_string =\
			"@onready var %s := CVarRef.new(\"%s\", null, %s)" %[\
			currently_selected_cvar.cvar_name,
			currently_selected_cvar.cvar_path,
			currently_selected_cvar.value_default
			]

	DisplayServer.clipboard_set(ref_string)
	%CVarRefCopyPopup.popup_centered()
	%CVarRefCopyPopup/VBoxContainer/CodeEdit.text = ref_string


func _on_popup_window_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		%CVarRefCopyPopup.hide()


func _on_c_var_value_text_changed(new_text: String) -> void:
	if is_adding_cvar:
		return

	if is_instance_valid(currently_selected_cvar):
		currently_selected_cvar.value = new_text


func _on_visibility_changed() -> void:
	%Tree.clear()
	populate_ui()


func update_tree_item_to_new_cvt(ti : TreeItem, cvt : CVarTree):
	var metadata = ti.get_metadata(0)

	if is_instance_valid(metadata):
		if metadata is CVar or metadata is CVarDirectory:
			if metadata.parent_tree == cvt:
				# for all CVar items that belong to the current CVarTree, make the background green
				ti.set_custom_bg_color(0, Color(0.2, 1, 0.2, 0.1)) # hilight cvars in the currently selected tree to green
				if metadata is CVar:
					if metadata.is_override:
						ti.set_custom_color(0, Color.YELLOW)
					else:
						ti.set_custom_color(0, Color.WHITE)
				else:
					ti.set_custom_color(0, Color.WHITE)
			else:
				# for others - make the background neutral
				ti.clear_custom_bg_color(0)
		else:
			pass

	if ti.get_child_count() == 0:
		return
	for i in ti.get_children():
		update_tree_item_to_new_cvt(i, cvt)


func _on_tree_selector_item_selected(index: int) -> void:
	# confirm that the selection worked
	var new_tree = CVars.tree_stack[index] as CVarTree
	%TreeEnabled.button_pressed = new_tree.is_enabled
	%TreeEnabled.disabled = new_tree.priority == 0 # this makes the active checkbox disabled for the base tree (that as the only one can have priority 0)
	%WritePermissionState.current_tab = 0 if new_tree.read_only else 1
	# color all items that belong to the tree
	update_tree_item_to_new_cvt(%Tree.get_root(), new_tree)



func update_tree_item_style(item: TreeItem) -> void:
	var cvd = item.get_metadata(0) as CVarDirectory
	if not cvd:
		return

	if item.collapsed and cvd.contents.is_empty():
		item.set_icon(0, icon_cvardir_closed_empty)
	elif item.collapsed and not cvd.contents.is_empty():
		item.set_icon(0, icon_cvardir_closed)
	elif not item.collapsed and cvd.contents.is_empty():
		item.set_icon(0, icon_cvardir_open_empty)
	elif not item.collapsed and not cvd.contents.is_empty():
		item.set_icon(0, icon_cvardir_open)


func _on_tree_item_collapsed(item: TreeItem) -> void:
	update_tree_item_style(item)
