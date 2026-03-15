class_name RigidBodyEntity
extends Entity


func _init_state(state : Entity.State):
	state.add_attribute("pos", ^":position", Entity.Attribute.Type.VECTOR3)
	state.add_attribute("rot", ^":rotation", Entity.Attribute.Type.QUATERNION)
	state.add_attribute("vel", ^":linear_velocity", Entity.Attribute.Type.VECTOR3)
	state.add_attribute("avl", ^":angular_velocity", Entity.Attribute.Type.VECTOR3)


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass
