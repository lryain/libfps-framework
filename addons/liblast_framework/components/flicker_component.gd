class_name FlickerComponent
extends EntityComponent

var light : Light3D

func _init():
	light = entity as Light3D
	if is_instance_valid(light):
			light = entity.components.filter()
