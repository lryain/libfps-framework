# weapon logic..

## TODO!
## this class is probably better called Holster, or Arm? etc.
## WeaponProfile is actually Weapon..
## this is where you hold and operate it.

class_name Weapon#??
extends Node3D

@export var character : Character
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


func _ready():
	add_child(audio)
	add_child(rate_of_fire_timer)

	if current_weapon != null:
		assert(current_weapon.scene is PackedScene, "Weapon profile has no weapon scene: %s" % [var_to_str(current_weapon.scene)])
		current_model = current_weapon.scene.instantiate()
		add_child(current_model)
		rate_of_fire_timer.wait_time = current_weapon.rate_of_fire
		# Connect the timer's timeout to the actual firing action
		rate_of_fire_timer.connect("timeout", _on_fire_timer_timeout)
		character.connect(&"fire_pressed", fire_pressed)
		character.connect(&"fire_released", fire_released)
		character.connect(&"alt_fire_pressed", alt_fire_pressed)
		character.connect(&"alt_fire_released", alt_fire_released)

		character.connect(&"reload_pressed", reload)

		weapon_origin = position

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
	var cube = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = Vector3(0.1, 0.1, 0.1)
	cube.mesh = mesh
	cube.position = hitscan.get_collision_point()
	character.owner.add_child(cube)
