#extends CharacterBody3D
#class_name Projectile
#
#@export var speed := 10.0
#@export var damage := 10
#@export var lifetime := 5.0
#
#var shooter: Node3D
#var time_alive := 0.0
#
#func _ready():
	#set_as_top_level(true)
#
#func _physics_process(delta):
	#time_alive += delta
	#if time_alive > lifetime:
		#queue_free()
		#return
#
	#velocity = -transform.basis.z * speed
	#var collision = move_and_collide(velocity * delta)
	#
	#if collision:
		#var collider = collision.get_collider()
		#if collider.has_method("take_damage"):
			#collider.take_damage(damage, shooter)
		#queue_free()
#
#func set_shooter(node: Node3D):
	#shooter = node
