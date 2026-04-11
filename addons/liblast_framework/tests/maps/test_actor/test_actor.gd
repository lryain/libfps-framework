extends Actor

var jump: bool:
	set = _set_jump

var is_on_floor: bool

@export var jump_velocity: float = 20.0
@export var gravity: float = 9.8 * 0.01


func _init_state(state: Actor.State) -> Actor.State:
	while not is_instance_valid(host):
		await get_tree().process_frame
	state.add_attribute("pos", ^"..:position", Actor.Attribute.Type.VECTOR3) 
	state.add_actuator("jmp", ^":jump", Actor.Actuator.Type.BOOL)
	state.add_sensor("iof", ^":is_on_floor", Actor.Sensor.Type.BOOL)
	return state


func _process_frame(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process visuals, sound, interpolation:
	#print(host.get_global_transform_interpolated())
	pass


func _process_tick(delta : float, tick : int, tick_msec: int):
## processes entity state for a given tick. Process sensors, actuators, logic and physics:
	(host as CharacterBody3D).velocity += Vector3.DOWN * gravity * delta # apply gravity
	(host as CharacterBody3D).move_and_slide()
		
		# UPDATE SENSORS
	is_on_floor = (host as CharacterBody3D).is_on_floor()


func _set_jump(value):
	jump = value
	if jump and is_on_floor:
		(host as CharacterBody3D).velocity += Vector3.UP * jump_velocity
		jump = false # bounce back after being processed
