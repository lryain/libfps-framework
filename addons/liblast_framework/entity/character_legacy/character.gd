@tool
class_name Character
extends Biped

enum Medium {GROUND, AIR, WATER}

signal jumped
signal landed(y_velocity_loss : float)

@export_group("General")
@export var camera: Camera3D
@export var camera_alt: Camera3D
@onready var camera_base_fov = camera.fov
@onready var camera_alt_base_fov = camera_alt.fov
@export var camera_zoom_factor: float = 3.0
@export var camera_zoom_speed: float = 300.0
@export var head: Node3D
@export var collision: Array [CollisionShape3D]
@export var height := 2.0 #m

@export var world_model_is_view_model: bool = true ## use world model as view model

@export_range(0.0, 1.0) var mouse_sensitivity = 0.05

@export_group("Movement")
@export var movement_speed := 8.0
@export var sprint_factor := 1.75
@export var jump_velocity := 10.0
@export var gravity_factor := 2.0
@export var joypad_look_sensitivity := 1.0
@export var joypad_deadzone := 0.1
@export var step_height := 0.4
@export var step_depth := 0.3
@export var footstep_frequency_bpm: float = 130

@onready var left_hand_ik: CCDIK3D = %LeftHandIK
@onready var right_hand_ik: CCDIK3D = %RightHandIK

@export var world_model_animation_player: AnimationPlayer = %WorldModel/bot01/AnimationPlayer
@export var world_model_animation_tree: AnimationTree = %WorldModel/AnimationTree

@export var feet_audio: Node

@export var aim_spread_angle_degrees: float = 5
#@export var aim_base_spread_angle_degrees: float = 5

var is_current: bool = false: ## tracks if the character is currently controlled / spectated
	set = _set_is_current
var is_first_person: bool = true: ## tracks if character uses a 1st person view (alternative is 3rd person):
	set = _set_is_first_person

var aim: Vector2:
	set(value):
		aim = value
		if not host:
			return
		host.rotation.y = aim.x
		
		_start_aim_animation()
		world_model_animation_player.seek(remap(aim.y, deg_to_rad(-89),deg_to_rad(89), 1, 0), true)


var seated := false # the character is sitting in a Seat
var input_active := false

var current_speed: float ## currently used movement speed - depends on movement mode (walk, run, swim) and medium (ground, air, water)
var floor_plane := Plane.PLANE_XZ
var speedometer: float ## length of current lateral physical velocity vector along the ground
var input_dir: Vector2
var direction: Vector3
var jump_active: bool = false
var previous_velocity: Vector3

@export var medium_accel: Dictionary[Medium, float] = {
	Medium.GROUND : 50.0,
	Medium.AIR : 20.0,
	Medium.WATER : 35.0,
}

var medium : Medium

signal input_action(action_name: String)

var control_signals : Array[String]

var interactor_target: Node3D


func setup_control_signals():
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			for suffix in ["_pressed", "_released"]:
				var signal_name = action + suffix
				control_signals.append(signal_name)
				add_user_signal(signal_name)


func _init():
	super()
	setup_control_signals()


func _start_aim_animation():
	world_model_animation_player.play("aim_vertical_act")
	world_model_animation_player.seek(0.5) ## aim horizontally
	world_model_animation_player.pause()


func _ready():
	if Engine.is_editor_hint():
		return
	self.debug = true
	super()
	Log.log("CharacterEntity's host is %s" % [str(host)])
	_start_aim_animation()
	aim.x = host.rotation.y

	feet_audio.character_entity = self
	feet_audio._ready()

	hud_update_crosshair()

	host.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	#if multiplayer.has_multiplayer_peer():
		#if self.name == str(get_multiplayer_authority()):
			#set_current(true)
		#else:
			#set_current(false)


func _set_is_first_person(value: bool):
	is_first_person = value

	Log.log("Character: _set_is_first_person- %s" % str(is_first_person))
	if not is_node_ready():
		await ready

	_update_current_and_camera()


# switch the character from being viewed from 1st of 3rd person perspective
func _set_is_current(value: bool):
	is_current = value
	Log.log("Character: _set_is_current - %s" % str(is_current))
	if not is_node_ready():
		await ready

	_update_current_and_camera()
#func _ready():
	#pass


func _update_current_and_camera():
	if is_current and is_first_person: # controlled 1st person view
		camera_alt.set_current(false)
		camera.set_current(true)
		input_active = true
		#camera.set_cull_mask_value(10, true) # Current World Model
		#camera.get_cull_mask_value(10) # Current World Model
		#%WorldModel.hide()
		if not world_model_is_view_model:
			host.get_node("%ViewModel").show()
			for model in host.get_node("%WorldModel").find_children("", "MeshInstance3D"):
				model.cast_shadow = GeometryInstance3D.ShadowCastingSetting.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	elif is_current and not is_first_person: # controlled 3rd person
		camera.set_current(false)
		camera_alt.set_current(true)
		input_active = true
		#camera.set_cull_mask_value(10, false) # Current World Model
		#camera.get_cull_mask_value(10) # Current World Model
		#%WorldModel.hide()
		if not world_model_is_view_model:
			host.get_node("%ViewModel").hide()
			for model in host.get_node("%WorldModel").find_children("", "MeshInstance3D"):
				model.cast_shadow = GeometryInstance3D.ShadowCastingSetting.SHADOW_CASTING_SETTING_ON
	else: # not controled, 3rd person
		camera.set_current(false)
		camera_alt.set_current(false)
		input_active = false
		#camera.set_cull_mask_value(10, false) # Current World Model
		#camera.get_cull_mask_value(10) # Current World Model
		#%WorldModel.hide()
		if not world_model_is_view_model:
			host.get_node("%ViewModel").hide()
			for model in host.get_node("%WorldModel").find_children("", "MeshInstance3D"):
				model.cast_shadow = GeometryInstance3D.ShadowCastingSetting.SHADOW_CASTING_SETTING_ON


func _input(event):
	if Engine.is_editor_hint():
		return
	if not input_active:
		return

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and event is InputEventMouseMotion:
		look(-event.screen_relative.x * mouse_sensitivity, -event.screen_relative.y * mouse_sensitivity)

	#process_control_signals()

	# if this character is currently viewed, react to camera switching
	if is_current and Input.is_action_just_pressed("camera_switch"):
		is_first_person = not is_first_person


func _process_frame(delta : float, tick : int, tick_msec: int):
	if Engine.is_editor_hint():
		return

	#Log.log("Character %d \"%s\" is_physics_interpolated_and_enabled: %s" % [self.id, host.name, host.is_physics_interpolated_and_enabled()], Log.Type.INFO)
	#host.global_transform = host.get_global_transform_interpolated()

	var camera_new_fov = move_toward(camera.fov, camera_base_fov / camera_zoom_factor if Input.is_action_pressed("camera_zoom") else camera_base_fov, delta * camera_zoom_speed)

	if is_equal_approx(camera.fov, camera_new_fov):
		# no change
		return

	camera.fov = camera_new_fov
	camera_alt.fov = move_toward(camera_alt.fov, camera_alt_base_fov / camera_zoom_factor if Input.is_action_pressed("camera_zoom") else camera_alt_base_fov, delta * camera_zoom_speed)

	#aim_spread_angle_degrees = move_toward(aim_spread_angle_degrees, aim_base_spread_angle_degrees * camera_zoom_factor if Input.is_action_pressed("camera_zoom") else aim_base_spread_angle_degrees, delta * camera_zoom_speed)

	hud_update_crosshair()
	
	if speedometer > 1: # if we're moving
		world_model_animation_player.play("run_forward_rocket_act")
	else:
		world_model_animation_player.play("idle_rocket_act")


func _process_tick(delta : float, tick : int, tick_msec: int):
	if Engine.is_editor_hint():
		return
	# if the mouse is not in captured mode, the character should not react to any inputs (like key strokes)
	input_active = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and is_multiplayer_authority()
	Game.hud.crosshair_spread_angle_degrees = aim_spread_angle_degrees
	Game.hud.update_crosshair()
	if not host.is_on_floor():
		host.velocity += host.get_gravity() * gravity_factor * delta
		medium = Medium.AIR
	

	elif host.is_on_floor() and medium == Medium.AIR:
		# character lands on the ground
		medium = Medium.GROUND
		landed.emit(previous_velocity.y)
	
	if input_active:
		if Input.is_action_just_pressed("move_jump") and host.is_on_floor():
			jump_active = true
			host.velocity.y += jump_velocity
			jumped.emit()
		if host.is_on_floor(): # without this check one can change movement speed in mid-air
			# character speed changes gradually according to current medium acceleration
			current_speed = movement_speed * (sprint_factor if Input.is_action_pressed("move_sprint") else 1.0)
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	else:
		input_dir = Vector2.ZERO

	direction = direction.move_toward(\
			(host.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(),\
			delta * medium_accel[medium])
	
	#print("medium_accel: %0.2f" % medium_accel[medium])
	#print("direction: %s" % str(direction))
	
	var vel_xz = Vector2(host.velocity.x, host.velocity.z)
	vel_xz = vel_xz.move_toward(Vector2(direction.x, direction.z) * current_speed if direction else Vector2.ZERO, delta * medium_accel[medium])
	host.velocity.x = vel_xz.x
	host.velocity.z = vel_xz.y
	
	#print("vel_xz: %s" % str(vel_xz))
	#velocity.z = move_toward(velocity.z, direction.z * current_speed, delta * medium_accel[medium])
	#velocity.x = move_toward(velocity.x, 0, delta * medium_accel[medium])
	#velocity.z = move_toward(velocity.z, 0, delta * medium_accel[medium])

	if not jump_active:
		pass#apply_floor_snap()
	
	### STAIR CLIMBING
	if direction.length() > Vector2(host.get_real_velocity().x, host.get_real_velocity().z).length():
		#print(Engine.get_physics_frames())
		#print("Move blocked")
		if not host.test_move(host.global_transform.translated(Vector3.UP * step_height), host.velocity * delta):
			if not host.test_move(host.global_transform.translated(Vector3.UP * step_height), host.velocity.normalized() * step_depth):
				#print("STEP HEIGHT REACHABLE")
				var step_collision: KinematicCollision3D
				if host.test_move(host.global_transform.translated(Vector3.UP * step_height + host.velocity.normalized() * step_depth), Vector3.DOWN, step_collision):
					#print("STEPPING UP: ", inst_to_dict(step_collision))
					host.move_and_collide(Vector3.UP * step_height)
					host.move_and_collide(host.velocity * delta)
					host.move_and_collide(Vector3.DOWN * step_height)
					#move_and_collide(- velocity * delta) # move back so move_and_slide can do it's job
			else:
				pass
				#print("STEP TOO HIGH or TOO SHALLOW")
	
	previous_velocity = host.velocity
	host.move_and_slide()
	if host.is_on_floor():
		floor_plane = Plane(host.get_floor_normal())
	speedometer = floor_plane.project(host.velocity).length()
	
	#if not seated:


	var look = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	look(look.x * joypad_look_sensitivity, look.y * joypad_look_sensitivity)


func _get_configuration_warnings() -> PackedStringArray:
	var errs: PackedStringArray
	if not get_parent() is CharacterBody3D:
		errs.append("Character Entity node must be a child of a CharacterBody3D node!")
	if not self is Node3D:
		errs.append("Character Entity script must reside on a Node3D")
	return errs


func hud_update_crosshair():
	Game.hud.crosshair_spread_angle_degrees = aim_spread_angle_degrees
	Game.hud.update_crosshair()


func look(x: float, y: float):
	aim = Vector2(\
		aim.x + (x * mouse_sensitivity),
		clamp(aim.y + y * mouse_sensitivity, deg_to_rad(-89), deg_to_rad(89))
		)


func process_control_signals():
	for control in control_signals:
		var action = control.trim_suffix("_pressed").trim_suffix("_released")
		var is_pressed = control.ends_with("_pressed")
		var check_func = Input.is_action_just_pressed if is_pressed else Input.is_action_just_released
		if check_func.call(action):
			emit_signal(control)
