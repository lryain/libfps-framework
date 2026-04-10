extends Actor

var jump: bool:
	set = _set_jump

@export var jump_velocity: float = 20.0
@export var gravity: float = 9.8 * 0.01

func _init_state(state: Actor.State) -> Actor.State:
	while not is_instance_valid(host):
		await get_tree().process_frame
	state.add_attribute("pos", ^":position", Actor.Attribute.Type.VECTOR3)
	state.add_actuator("jmp", ^":jump", Actor.Attribute.Type.BOOL)
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	#host.move_and_slide()
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process sensors, actuators, logic and physics:
	if host is CharacterBody3D:
		host.velocity += Vector3.DOWN * gravity * delta
		host.get_platform_velocity()
		host.move_and_slide()


func _set_jump(value):
	jump = value
	if jump:
		(host as CharacterBody3D).velocity += Vector3.UP * jump_velocity
