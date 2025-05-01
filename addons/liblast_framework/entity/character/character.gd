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

var seated := false # the character is sitting in a Seat
var input_active := false

var current_speed: float
var input_dir: Vector2
var direction: Vector3


signal input_action(action_name: String)

var control_signals : Array[String]


func setup_control_signals():
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			for suffix in ["_pressed", "_released"]:
				var signal_name = action + suffix
				control_signals.append(signal_name)
				add_user_signal(signal_name)


func _init():
	setup_control_signals()


func _ready():
	%Head.get_child(0).set_current(true) #


func _input(event):
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and event is InputEventMouseMotion:
		rotate_camera(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)

	process_control_signals()


func _physics_process(delta: float) -> void:
	# if the mouse is not in captured mode, the character should not react to any inputs (like key strokes)
	input_active = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

	if not is_on_floor():
		velocity += get_gravity() * gravity_factor * delta


	if input_active:
		if Input.is_action_just_pressed("move_jump") and is_on_floor():
			velocity.y = jump_force

		current_speed = movement_speed * (sprint_factor if Input.is_action_pressed("move_sprint") else 1.0)
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()


	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	if not seated:
		move_and_slide()

	# TODO is this not better done with Input.get_vector()? -unfa
	var look = Vector2(
		Input.get_action_strength("look_left") - Input.get_action_strength("look_right"),
		Input.get_action_strength("look_up") - Input.get_action_strength("look_down")
	).limit_length(1.0)

	rotate_camera(look.x * joypad_look_sensitivity, look.y * joypad_look_sensitivity)


func rotate_camera(x: float, y: float):
	%Head.rotation.x = clamp(%Head.rotation.x + y * mouse_sensitivity, deg_to_rad(-89), deg_to_rad(89))
	rotation.y += x * mouse_sensitivity


func process_control_signals():
	for control in control_signals:
		var action = control.trim_suffix("_pressed").trim_suffix("_released")
		var is_pressed = control.ends_with("_pressed")
		var check_func = Input.is_action_just_pressed if is_pressed else Input.is_action_just_released
		if check_func.call(action):
			emit_signal(control)
