extends Actor


func _init_state(state):
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process sensors, actuators, logic and physics:
	pass
