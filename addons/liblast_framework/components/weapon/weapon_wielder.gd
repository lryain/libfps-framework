## This is where you hold and operate a Weapon, it

class_name WeaponWielder
extends Node3D

@export var character_entity : Character
@export var head : Node3D
@export var hitscan : Hitscan

# TODO change weapon logic/inventory
@export var current_weapon : WeaponProfile # set = change_weapon
@export_enum("RIGHT", "LEFT") var hand : int = 0

var audio = AudioStreamPlayer3D.new()
var current_model : Node3D
var barrel_position : Vector3

var rate_of_fire_timer = Timer.new()
var reload_timer = Timer.new()

var is_firing = false
var is_reloading = false
var is_iron_sights = false
var weapon_origin : Vector3

var footstep_frequency_bpm : float:
	get():
		return character_entity.footstep_frequency_bpm

var _initial_position : Vector3
var _initial_rotation : Vector3


func _ready():
	_initial_position = position
	_initial_rotation = rotation

	add_child(audio)
	add_child(rate_of_fire_timer)

	if current_weapon != null:
		assert(current_weapon.scene is PackedScene, "Weapon profile has no weapon scene: %s" % [var_to_str(current_weapon.scene)])
		current_model = current_weapon.scene.instantiate()
		add_child(current_model)
		rate_of_fire_timer.wait_time = current_weapon.rate_of_fire
		# Connect the timer's timeout to the actual firing action
		rate_of_fire_timer.connect("timeout", _on_fire_timer_timeout)
		character_entity.connect(&"fire_pressed", fire_pressed)
		character_entity.connect(&"fire_released", fire_released)
		character_entity.connect(&"alt_fire_pressed", alt_fire_pressed)
		character_entity.connect(&"alt_fire_released", alt_fire_released)

		character_entity.connect(&"reload_pressed", reload)

		weapon_origin = position
		
		### configure IK targets - weapon model specifices postitions for left and right hand using empties with specific names
		### WARNING the IK target node names are HARD-CODED here and this convention MUST be followed in ALL weapon models for this to work
		# first find the appropriate nodes from the weapon model
		var left_hand_handle = current_model.find_child("HandleLeftHand")
		var right_hand_handle = current_model.find_child("HandleRightHand")
		# then assign them as targets for IK bone modifiers
		# this must be doen as relative NodePath FROM the IK node to the target node
		character_entity.left_hand_ik["settings/0/target_node"] = character_entity.left_hand_ik.get_path_to(left_hand_handle)
		character_entity.right_hand_ik["settings/0/target_node"] = character_entity.left_hand_ik.get_path_to(right_hand_handle)
		# now the hands should follow the model, including swing


func reload():
	is_reloading = true
	reload_timer.connect("timeout", finished_reloading)
	audio.stream = current_weapon.sound_reload
	audio.play()
	reload_timer.start()


func finished_reloading():
	is_reloading = false
	audio.stream = current_weapon.sound_fire


func fire_pressed():
	if not is_firing or not is_reloading:
		is_firing = true
		audio.stream = current_weapon.sound_fire
		# Start the timer to repeatedly call _on_fire_timer_timeout()
		rate_of_fire_timer.start()
		_on_fire_timer_timeout() # Fire immediately on press


func fire_released():
	is_firing = false
	# Stop the timer to stop firing
	rate_of_fire_timer.stop()

func alt_fire_pressed():
	pass
func alt_fire_released():
	pass


func _on_fire_timer_timeout():
	# Logic to fire the weapon
	#barrel_position = current_model.get_node("Barrel").global_position
	audio.play()
	if get_node_or_null("$MuzzleExit/GPUParticles3D"):
		$MuzzleExit/GPUParticles3D.emitting = true
	var cube = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.1, 0.1, 0.1)
	cube.mesh = mesh
	cube.position = hitscan.get_collision_point()
	character_entity.get_parent_node_3d().add_child(cube)


func swing(time_msec):
	# sideways swing - one cycle per walk cycle (goes right for left leg, goes left for right leg)
	position.x = _initial_position.x + ((sin(float(time_msec * (character_entity.current_speed/2 + 1.5)) / 1000.0) / 500) * (character_entity.host.velocity.length() / 4) * 3 if character_entity.host.is_on_floor() else 0)
	#rotation.y = _initial_rotation.y + ((sin(float(tick_ms * (character.current_speed/2 + 1.5)) / 1000.0) / 500) * (character.velocity.length() / 4) * 4 if character.is_on_floor() else 0)
	# up/down swing - two cycles per walk cycle (goes up and down with every step, no matter which leg)
	position.y = _initial_position.y + ((sin(float(time_msec * (character_entity.current_speed/2 + 1.5)) / 500.0) / 500) * (character_entity.host.velocity.length() / 4) * 1 if character_entity.host.is_on_floor() else 0)\
			- smoothstep(-0.5, 0.5, character_entity.host.velocity.y / 200)/4 + 0.125 # this gives user visual feedback on jumping and other vertical velocity changes like falling
	#rotation.x = _initial_rotation.x + ((sin(float(tick_ms * (character.current_speed/2 + 1.5)) / 1000.0) / 500) * (character.velocity.length() / 4) * 4 if character.is_on_floor() else 0)\
			#- smoothstep(-0.5, 0.5, character.velocity.y / 200)*1
	# forward/back swing - another component of the sideways swing, same frequency
	position.z = _initial_position.z + ((sin(float(time_msec * (character_entity.current_speed/2 + 1.5)) / 1000.0) / 500) * (character_entity.host.velocity.length() / 4) * 1.5 if character_entity.host.is_on_floor() else 0)


func _process(delta):
	if not is_node_ready():
		await ready

	swing(Game.server_time_msec)
	transform = transform.orthonormalized() # correct for any shearing or scale drift
