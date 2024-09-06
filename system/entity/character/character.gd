class_name Character
extends CharacterBody3D

@export_group("General")
@export var camera: Camera3D
@export var collision: CollisionShape3D
@export var height := 2.0 #m


@export_group("Movement")
@export var movement_speed := 8.0
@export var sprint_factor := 2.0
@export var jump_force := 10.0
@export var mouse_sensitivity := 0.05
@export var gravity_factor := 2.0
@export var joypad_look_sensitivity := 1.0
@export var joypad_deadzone := 0.1

var sprint_speed: float
var seated := false # the character is sitting in a Seat

@export_group("Components")
@export var interaction: Interaction
@export var weapon: Weapon
@export var radio: Radio

<<<<<<< Updated upstream:src/core_prototype/system/entity/character/character.gd
@export var weapon : Weapon
signal fire_pressed
signal fire_released
signal alt_fire_pressed
signal alt_fire_released
signal reload
#signal scope_pressed
#signal scope_released
#signal next_weapon
#signal previous_weapon

@export var radio : Radio
signal chat


var control_signals : Array[String]

func setup_control_signals():
	for sig in get_signal_list():
		if sig["name"] == "input_event":
			break # filter and use only internal signals.
		control_signals.append(sig["name"])
		
func _init():
	setup_control_signals()
	
func _ready():
	sprint_speed = movement_speed * sprint_factor
	



func _input(event):
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			%Head.rotation_degrees.x = clamp(%Head.rotation_degrees.x - event.relative.y * mouse_sensitivity, -89, 89)
			rotation_degrees.y -= event.relative.x * mouse_sensitivity
	
	for control in control_signals:
		if control.ends_with("_pressed"):
			if Input.is_action_just_pressed(control.replace("_pressed", "")):
				emit_signal(control)
				print(control)
		elif control.ends_with("_released"):
			if Input.is_action_just_released(control.replace("_released", "")):
				emit_signal(control)
				print(control)
		else:
			if Input.is_action_just_pressed(control):
				emit_signal(control)
				print(control)
			
	
=======
var control_signals: Array[String]

func _init():
	sprint_speed = movement_speed * sprint_factor

func _ready():
	setup_control_signals()
>>>>>>> Stashed changes:src/game/core/system/entity/character/character.gd

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * gravity_factor * delta

	if Input.is_action_pressed("move_jump") and is_on_floor():
		velocity.y = jump_force
<<<<<<< Updated upstream:src/core_prototype/system/entity/character/character.gd
		
	if Input.is_action_pressed("move_sprint"):
		movement_speed = movement_speed + sprint_factor
	if Input.is_action_just_released("move_sprint"):
		movement_speed = movement_speed / sprint_factor

	# Get the input direction and handle the movement/deceleration.
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * movement_speed
			velocity.z = direction.z * movement_speed
		else:
			velocity.x = move_toward(velocity.x, 0, movement_speed)
			velocity.z = move_toward(velocity.z, 0, movement_speed)
	
	# if the character is operating a vehicle then we freeze it in place
	if seated:
		pass # we freeze the character in place
=======

	var current_speed = movement_speed * (sprint_factor if Input.is_action_pressed("move_sprint") else 1.0)

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		var horizontal_velocity = Vector3(direction.x * current_speed, 0, direction.z * current_speed)
		velocity = Vector3(horizontal_velocity.x, velocity.y, horizontal_velocity.z)
>>>>>>> Stashed changes:src/game/core/system/entity/character/character.gd
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	if not seated:
		move_and_slide()

	# Keep the gamepad look controls, but invert the input
	var look = Vector2(
		Input.get_action_strength("look_left") - Input.get_action_strength("look_right"),
		Input.get_action_strength("look_up") - Input.get_action_strength("look_down")
	).limit_length(1.0)

	rotate_camera(look.x * joypad_look_sensitivity, look.y * joypad_look_sensitivity)

	process_control_signals()

func rotate_camera(x: float, y: float):
	%Head.rotation.x = clamp(%Head.rotation.x + y * mouse_sensitivity, deg_to_rad(-89), deg_to_rad(89))
	rotation.y += x * mouse_sensitivity

func setup_control_signals():
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			for suffix in ["_pressed", "_released"]:
				var signal_name = action + suffix
				add_user_signal(signal_name)
				control_signals.append(signal_name)

func process_control_signals():
	for control in control_signals:
		var action = control.trim_suffix("_pressed").trim_suffix("_released")
		var is_pressed = control.ends_with("_pressed")
		var check_func = Input.is_action_just_pressed if is_pressed else Input.is_action_just_released
		if check_func.call(action):
			print("input :", control)
			emit_signal(control)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_camera(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)
