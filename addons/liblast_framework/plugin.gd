@tool
extends EditorPlugin

var scene_post_import_plug_in : EditorScenePostImportPlugin


func _enter_tree():
	# BUG broken after upgrade to Godot 4.5.1
	#scene_post_import_plug_in = (ResourceLoader.load("uid://dwapsts7r8pjj") as Script) as EditorScenePostImportPlugin
	#add_scene_post_import_plugin(scene_post_import_plug_in, true)
	var popup_menu = PopupMenu.new()
	add_tool_submenu_item("Liblast Framework", popup_menu)


func _exit_tree():
	# BUG broken after update to Godot 4.5.1
	#remove_scene_post_import_plugin(scene_post_import_plug_in)
	remove_tool_menu_item("Liblast Framework")
