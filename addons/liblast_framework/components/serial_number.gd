class_name SerialNumber
extends SubViewport

@export var format_text : String = "S/N %05d-%02d-%s"

#@export var texture_size : Vector2i

func _ready() -> void:
	$Control/SerialNumberLabel.text = format_text % [randi_range(1, 25000), randi_range(23, 71), get_random_label(2)]
	render_target_update_mode = SubViewport.UpdateMode.UPDATE_ONCE
	await get_tree().process_frame
	render_target_update_mode = SubViewport.UpdateMode.UPDATE_ONCE


func get_random_label(length: int = 3) -> String:
	var result: String = ""

	for i in range(0, length):
		result += char(randi_range("41".hex_to_int(), "5A".hex_to_int())) # A-Z

	return result
