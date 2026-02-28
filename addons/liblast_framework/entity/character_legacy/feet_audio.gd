class_name FeetAudioComponent
extends Node3D

var character_entity : Character
var base_volume_db : float
@export var default_ground_physical_material : PhysicalMaterial\
	= preload("res://addons/liblast_framework/data/materials/physical_materials/asphalt_01.tres")
var current_ground_physical_material : PhysicalMaterial = default_ground_physical_material

@onready var player : AudioStreamPlayer3D = $AudioStreamPlayer3D

@export var ground_raycast : RayCast3D

var footstep_progress : float

var was_on_floor : bool

var previous_y_velocity

var debug : bool = true

var floor : Node3D

## FIXME I tried adding customizable decay for footstep loudness but it doesn't
## seem to have an effect. Animating unit_size in in AnimationPLayer does work though
#@export var decay_time_sec := 0.05
#var fade_tween : Tween


func _ready() -> void:
	current_ground_physical_material = default_ground_physical_material
	base_volume_db = player.volume_db

	var tries = 10
	while not is_instance_valid(character_entity):
		await get_tree().process_frame
		tries -= 1
		assert( tries > 0, "CharacetrFeet: can't get Character reference in 10 tries, what the heck?")

	if not character_entity.jumped.is_connected(play_jump):
		character_entity.connect(&"jumped", play_jump.bind(0))
	if not character_entity.landed.is_connected(play_land):
		character_entity.connect(&"landed", play_land)


func play_footstep(gain_db : float):
	probe_ground_material()
	player.stream = current_ground_physical_material.audio_footstep
	player.volume_db = base_volume_db + gain_db
	player.play()
	if debug:
		Log.log("CharacterFeetAudio: Playing footstep sound")


func play_jump(gain_db : float):
	probe_ground_material()
	player.stream = current_ground_physical_material.audio_jump
	player.volume_db = base_volume_db + gain_db
	player.play()
	if debug:
		Log.log("CharacterFeetAudio: Playing JUMP sound")


func play_land(y_velocity_loss : float):
	probe_ground_material()
	var gain_db = remap(y_velocity_loss, 0, -15, -24, 0)
	player.stream = current_ground_physical_material.audio_land
	player.volume_db = base_volume_db + gain_db
	player.play()

	## FIXME below is the non-working foostep fadeout attempt
	#if fade_tween:
		#fade_tween.kill()
	#fade_tween = create_tween()
	#fade_tween.tween_property(player, "unit_size", 0.1, decay_time_sec).from(10)
	#fade_tween.play()
	if debug:
		Log.log("CharacterFeetAudio: Playing land sound with gain %.02f db" % gain_db)


func _physics_process(delta: float) -> void:
	if not character_entity.host.is_on_floor():
		return

	footstep_progress += (character_entity.host.velocity.length() / 4) * delta

	#print(footstep_progress)

	if footstep_progress >= 1.0:
		play_footstep(-12)
		footstep_progress = footstep_progress - 1.0


func probe_ground_material() -> void:
	#if not character.is_on_floor():
		#Log.log("FeetAudioComponent: attepmpting to probe ground material, but character._is_on_floor() returns %s" % (str(character._is_on_floor())), Log.Type.ERROR)
		#return
	ground_raycast.force_raycast_update()

	if not ground_raycast.is_colliding():
		current_ground_physical_material = default_ground_physical_material
		print("reverted current physical material to ", current_ground_physical_material.material_name)
		return

	floor = ground_raycast.get_collider()

	print("Floor is ", floor)

	if floor is CSGShape3D: # for prototyping only
		var mat
		mat = floor.get_material_override()
		if not mat:
			if floor.has_method(&"get_active_material"):
				mat = floor.get_active_material()
			elif floor["material"]:
				mat = floor["material"]
			else:
				push_error("FeetAudio: Can't figure out what is the floor material!")
		if mat is ExtendedMaterial:
			var phys_mat = mat.physical_material
			if is_instance_valid(phys_mat):
				current_ground_physical_material = phys_mat
				print("updated current physical material to ", current_ground_physical_material.material_name)

	for mesh in floor.find_children("*Mesh*", "", true, true):
		if mesh is MeshInstance3D or mesh is MeshComponent:
			if mesh.has_method(&"get_physical_material"):
				current_ground_physical_material = mesh.get_physical_material()
				print("updated current physical material to ", current_ground_physical_material.material_name)
		else:
			push_warning("Failed to get Physical Material from %s", str(floor))
			current_ground_physical_material = default_ground_physical_material

	#if not is_instance_valid(floor):
		#Log.log("FeetAudioComponent: attepmpting to probe ground material, but floor is %s" % str(floor), Log.Type.ERROR)
		#return
	#
	#if floor
