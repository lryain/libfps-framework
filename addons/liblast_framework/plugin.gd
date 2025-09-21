@tool
extends EditorPlugin

var scene_post_import_plug_in : EditorScenePostImportPlugin


func _enter_tree():
	scene_post_import_plug_in = load("res://addons/liblast_framework/import/scene_import_postprocess.gd").instantiate()
	add_scene_post_import_plugin(scene_post_import_plug_in, true)
	self.add_tool_submenu_item("Liblast Framework", PopupMenu.new())


func _exit_tree():
	remove_scene_post_import_plugin(scene_post_import_plug_in)
	self.remove_tool_menu_item("Liblast Framework")
