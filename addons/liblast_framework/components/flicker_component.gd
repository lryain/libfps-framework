class_name FlickerComponent
extends EntityComponent

var light : Light3D


func _init():
	light = host_entity as Light3D
	if not is_instance_valid(light):
		light = get_parent() as Light3D
	if not is_instance_valid(light):
		if is_instance_valid(get_parent()):
			for i in get_parent().get_children(true):
				if i is Light3D:
					light = i
	if not is_instance_valid(light):
		push_error("FlickerComponent couldn't find suitable Light3D to control!")
	else:
		Log.log("FlickerComponent is controlling %s" % light.name, Log.Type.SUCCESS)
	
