##TODO MARKED FOR REVIEW
## DO WE NEED THIS? SEEMS USELESS.

extends Control

var map_path = ""


func _ready():
	map_path = %MapPath.text


func _on_load_map_pressed():
	var scene = ResourceLoader.load(map_path)
	var map = scene.instantiate() as Map
	map.preview_camera.current = true
	%Preview.add_child(map)


func _on_line_edit_text_changed(new_text):
	map_path = new_text
