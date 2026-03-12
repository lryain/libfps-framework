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
			%CameraPreview.texture.viewport_path = %CameraPreview/PreviewViewport.get_path()
		%Gizmo.show()
		%CameraPreview.show()
	else:
		%Gizmo.hide()
		%CameraPreview.queue_free()
		%CameraPreview.texture = null


## Used to query the spawnpoint
func can_spawn(requirements: Variant = null) -> bool:
	if not active:
		return false
	if not _is_available:
		# spawnpoint is occupied
		return false
	if requirements == null:
		# no reqirements is a valid requirement that always passes
		return true
	elif requirements is Dictionary:
		if requirements.is_empty():
			return true
		elif requirements.keys().has("label"): # case-insensitive string comparison
			if label.to_upper() == requirements["label"].to_upper():
				# requested spawnpoint label matches self,
				# requiremepnt passes
				return true
			elif requirements["label"].is_empty():
				return true
			else:
				return false
		else:
			push_warning("Spawnpoint: recieved empty requirements dict. Expected null or something. Got: %s"\
			% var_to_str(requirements))
			return true

	# if the evaluation has not failed before this point, this means
	# the spawnpoint is ready to facilitate an Actor. Bring 'em on!
	Log.log("Spawnpoint %s is available!" % label, Log.Type.INFO)
	return true


func _on_perimeter_body_entered(body: Node3D) -> void:
	_bodies_in_perimeter.append(body)
	_is_available = _bodies_in_perimeter.size() == 0
	_number_of_bodies_in_perimeter = _bodies_in_perimeter.size()
	#Log.log("Spawnpoint %s: body %s entered perimeter. Spawnpoint available = %s" % [name, body.name, str(_is_available)], Log.Type.INFO)


func _on_perimeter_body_exited(body: Node3D) -> void:
	_bodies_in_perimeter.erase(body)
	_is_available = _bodies_in_perimeter.size() == 0
	_number_of_bodies_in_perimeter = _bodies_in_perimeter.size()
	#Log.log("Spawnpoint %s: body %s exited perimeter. Spawnpoint available = %s" % [name, body.name, str(_is_available)], Log.Type.INFO)


func get_random_label(length: int = 3) -> String:
	var result: String = ""

	for i in range(0, length):
		result += char(randi_range("41".hex_to_int(), "5A".hex_to_int())) # A-Z

	return result
