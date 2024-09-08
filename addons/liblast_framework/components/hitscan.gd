extends RayCast3D
class_name Hitscan


@export var IK : MarkerIK 

func _process(delta):
	##print(IK.position)
	if is_colliding():
		IK.global_position = get_collision_point()
