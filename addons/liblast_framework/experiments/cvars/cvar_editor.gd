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

	#var dir1 : TreeItem = %Tree.create_item(root)
	#dir1.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#dir1.set_text(0, "dir_1")
	#var dir2 : TreeItem = %Tree.create_item(root)
	#dir2.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#dir2.set_text(0,"dir_2")
	#var dir3 : TreeItem = %Tree.create_item(root)
	#dir3.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#dir3.set_text(0, "dir_4")
#
	#var sdir1 : TreeItem = %Tree.create_item(dir2)
	#sdir1.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#sdir1.set_text(0, "dir_01")
	#var sdir2 : TreeItem = %Tree.create_item(dir2)
	#sdir2.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#sdir2.set_text(0,"dir_02")
	#var sdir3 : TreeItem = %Tree.create_item(dir3)
	#sdir3.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	#sdir3.set_text(0, "dir_03")


func walk_cvar_dir(root : TreeItem, dir: CVarDirectory):
	for i in dir.contents.keys():
		var item : TreeItem = %Tree.create_item(root)
		item.set_text(0, i)
		if dir.contents[i] is CVarDirectory:
			walk_cvar_dir(item, dir.contents[i])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
