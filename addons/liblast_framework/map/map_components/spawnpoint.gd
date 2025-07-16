@tool
class_name Spawnpoint
extends Marker3D

@export var active: bool = true ## for manual control
@export var label: String = ""

@export var preview_camera: Camera3D

var _bodies_in_perimeter: Array

var _number_of_bodies_in_perimeter: int = 0

var _is_available: bool = true ## remains true as long as no body is within the perimeter

#@export var active_in_game_modes: Array[StringName]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint():
		if label.is_empty():
			label = get_random_label()
		if %CameraPreview.texture is ViewportTexture:
			%CameraPreview.texture = %CameraPreview.texture.duplicate()
		%Gizmo.show()
		%CameraPreview.show()
		return

	%Gizmo.hide()
	%CameraPreview.hide()

## Used to query tjhe spawnpoint
func can_spawn(requirements: Variant = null) -> bool:
	if requirements != null:
		push_warning("Spawnpoint: can_spawn query presented requirements, but the feature is not implemented! Requirements: ", requirements)

	return _is_available and active


func _on_perimeter_body_entered(body: Node3D) -> void:
	_bodies_in_perimeter.append(body)
	_is_available = _bodies_in_perimeter.size() == 0
	_number_of_bodies_in_perimeter = _bodies_in_perimeter.size()
	#Logger.log("Spawnpoint %s: body %s entered perimeter. Spawnpoint available = %s" % [name, body.name, str(_is_available)], Logger.MessageType.INFO)


func _on_perimeter_body_exited(body: Node3D) -> void:
	_bodies_in_perimeter.erase(body)
	_is_available = _bodies_in_perimeter.size() == 0
	_number_of_bodies_in_perimeter = _bodies_in_perimeter.size()
	#Logger.log("Spawnpoint %s: body %s exited perimeter. Spawnpoint available = %s" % [name, body.name, str(_is_available)], Logger.MessageType.INFO)


func get_random_label(length: int = 3) -> String:
	var result: String = ""

	for i in range(0, length):
		result += char(randi_range("41".hex_to_int(), "5A".hex_to_int())) # A-Z

	return result
