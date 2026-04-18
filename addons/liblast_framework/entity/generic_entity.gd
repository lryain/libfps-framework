## Entity that does nothing. useful for hosting components
class_name GenericEntity
extends Entity

## Define what attributes this entity class posesses
func _init_state(state):
	#state.add_attribute("pos", ^":position", Entity.Attribute.Type.VECTOR3)
	#state.add_attribute("rot", ^":rotation", Entity.Attribute.Type.VECTOR3)
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass
