extends MeshInstance3D

@onready var tween = create_tween()

func _ready():
	animate_properties()

func _process(delta):
	rotation.y += 0.003

func animate_properties():
	var mesh_instance = get_child(0)
	var grow_amount_target = randf_range(-1.5, 1.5)
	var rotation_target = Vector3(randf_range(0.5, 2.5), randf_range(0.5, 2.5), randf_range(0.5, 2.5))
	
	if tween.is_running():
		pass
	else:
		tween.kill()
		tween = create_tween()
	# Animate grow_amount
	tween.tween_property(mesh_instance.mesh.material, "grow_amount", grow_amount_target, randf_range(0.5, 2.5))
	
	
	tween.tween_property(mesh_instance.mesh.material, "emission", Color.from_hsv(randf_range(0.0,255.0), 1.0, 1.0), randf_range(0.5, 2.5))

	# Animate rotation
	tween.tween_property(mesh_instance, "rotation", rotation_target, randf_range(0.5, 2.5))

	# Restart the animation when done
	tween.finished.connect(animate_properties)
	#tween.kill()
	#print("done")
