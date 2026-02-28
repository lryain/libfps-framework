class_name Interaction
extends RayCast3D

@export var character_entity : Character
var current_target : Node3D

func _ready():
	if not is_instance_valid(character_entity):
		return

	character_entity.connect(&"use_pressed", start_interaction)
	character_entity.connect(&"use_released", finish_interaction)


var highlighted_node : MeshInstance3D


func start_interaction():
	#print("Checking interaction")
	if is_colliding():
		#print("Colliding with: ", get_collider())
		current_target = get_collider()


		if current_target.has_method("interact"):
			#print("Interacting with: ", current_target)
			current_target.interact(character_entity)

			for node in current_target.get_children():
				if node is MeshInstance3D:
					node.mesh
		else:
			print("This does nothing.")
	else:

		print("No object to use.")


func finish_interaction():
	pass
