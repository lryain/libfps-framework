extends Actor


func _init_state(state: Entity.State) -> Entity.State:
	while not is_instance_valid(host):
		await get_tree().process_frame
	state.add_attribute("pos", NodePath(str(host.get_path()) + ":global_position"), Entity.Attribute.Type.VECTOR3)
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process sensors, actuators, logic and physics:
	if host is CharacterBody3D:
		host.velocity += Vector3.DOWN * 9.8 * delta
		host.get_platform_velocity()
		host.move_and_slide()
