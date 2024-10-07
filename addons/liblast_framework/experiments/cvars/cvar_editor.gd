class_name CVarEditor extends Control

var services = {}
var _lfa_token : PackedByteArray

@export var cvar : CVar
@export var cvar_directory : CVarDirectory
@export var cvar_ref : CVarRef

var items : Array


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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

	# show appropriate property list
	%CVarProperties.visible = cvar_item is CVar
	%CVarDirectoryProperties.visible = cvar_item is CVarDirectory

	if cvar_item is CVar:
		#%CVarPath.text = cvar_item.cvar_path
		%CVarName.text = cvar_item.cvar_name
		%CVarValue.text = str(cvar_item.value)

	if cvar_item is CVarDirectory:
		%CvarDirectoryName.text = cvar_item.directory_name

	%CVarPath.text = cvar_item.get_current_path()

func read_item_properties(item):
	pass
