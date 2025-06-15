class_name Spawnpoint
extends Marker3D

var bodies_in_perimeter: Array

var number_of_bodies_in_perimeter: int = 0

var is_available: bool = true

var map: Map

#@export var active_in_game_modes: Array[StringName]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint():
		return

	#%Gizmo.hide()


func _on_perimeter_body_entered(body: Node3D) -> void:
	bodies_in_perimeter.append(body)
	is_available = bodies_in_perimeter.size() == 0
	number_of_bodies_in_perimeter = bodies_in_perimeter.size()
	Logger.log("Spawnpoint %s: body %s entered perimeter. Spawnpoint available = %s" % [name, body.name, str(is_available)], Logger.MessageType.INFO)


func _on_perimeter_body_exited(body: Node3D) -> void:
	bodies_in_perimeter.erase(body)
	is_available = bodies_in_perimeter.size() == 0
	number_of_bodies_in_perimeter = bodies_in_perimeter.size()
	Logger.log("Spawnpoint %s: body %s exited perimeter. Spawnpoint available = %s" % [name, body.name, str(is_available)], Logger.MessageType.INFO)
