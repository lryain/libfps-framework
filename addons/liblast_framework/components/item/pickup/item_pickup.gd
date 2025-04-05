extends Area3D
class_name ItemPickup

#@export var item : Item
@export var scene : PackedScene


func _ready():
	get_child(0).add_child(scene.instantiate())


func _process(delta):
	rotate_y(1.0 * delta)
