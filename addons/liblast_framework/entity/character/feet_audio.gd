class_name CharacterFeetAudioComponent
extends Node3D

var character : Character
var base_volume_db : float
@export var current_ground_physical_material : PhysicalMaterial
@onready var player : AudioStreamPlayer3D = $AudioStreamPlayer3D

var footstep_progress : float

var was_on_floor : bool

var previous_y_velocity

## FIXME I tried adding customizable decay for footstep loudness but it doesn't
## seem to have an effect. Animating unit_size in in AnimationPLayer does work though
#@export var decay_time_sec := 0.05
#var fade_tween : Tween


func _ready() -> void:
	base_volume_db = player.volume_db

	if not is_instance_valid(character):
		Logger.log("CharacetrFeet: can't get Character reference", Logger.MessageType.WARNING)
		return

	character.connect(&"jumped", play_jump.bind(0))
	character.connect(&"landed", play_land)


func play_footstep(gain_db : float):
	player.stream = current_ground_physical_material.audio_footstep
	player.volume_db = base_volume_db + gain_db
	player.play()
	Logger.log("CharacterFeetAudio: Playing footstep sound")


func play_jump(gain_db : float):
	player.stream = current_ground_physical_material.audio_jump
	player.volume_db = base_volume_db + gain_db
	player.play()
	Logger.log("CharacterFeetAudio: Playing JUMP sound")


func play_land(y_velocity_loss : float):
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
	Logger.log("CharacterFeetAudio: Playing land sound with gain %.02f db" % gain_db)


func _physics_process(delta: float) -> void:
	if not character.is_on_floor():
		return

	footstep_progress += (character.velocity.length() / 4) * delta

	#print(footstep_progress)

	if footstep_progress >= 1.0:
		play_footstep(-12)
		footstep_progress = footstep_progress - 1.0
