@icon("res://addons/liblast_framework/entity/ambient_sound/ambient_sound.svg")
class_name AmbientSound
extends Entity

@onready var dry: AudioStreamPlayer3D = $Dry
@onready var wet: AudioStreamPlayer3D = $Wet
@onready var raycast: RayCast3D = $RayCast3D

@export var stream: AudioStream: #check for nulls before assigning, some orphenned node caused issues otherwise
	set (value): stream = value; if dry: dry.stream = stream; if wet: wet.stream = stream

@export var pitch_scale: float = 1.0:
	set (value): pitch_scale = value; dry.pitch_scale = pitch_scale; wet.pitch_scale = pitch_scale

@export var volume_db: float = -12.0:
	set (value): volume_db = value; dry.volume_db = volume_db; wet.volume_db = volume_db

@export var unit_size: float = 4.0:
	set (value): pitch_scale = value; dry.pitch_scale = pitch_scale; wet.pitch_scale = pitch_scale

@export var max_distance: float = 32.0:
	set (value): max_distance = value; dry.max_distance = max_distance; wet.max_distance = max_distance

@export var autoplay: bool = true:
	set (value): autoplay = value; dry.autoplay = autoplay; wet.autoplay = autoplay

@export var playing: bool = false:
	set (value): playing = value; dry.playing = playing; wet.playing = playing


var ear: Node3D

var is_occluded: bool = true
var is_out_of_range: bool = true


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if not is_instance_valid(stream):
		push_error("AmbientSound: starting without valid audio stream set!")

	# inititalizing audio stream players

	while not is_instance_valid(dry):
		await get_tree().process_frame
	while not is_instance_valid(wet):
		await get_tree().process_frame

	dry.stream = stream;
	wet.stream = stream
	dry.pitch_scale = pitch_scale
	wet.pitch_scale = pitch_scale
	dry.volume_db = volume_db;
	wet.volume_db = volume_db
	dry.pitch_scale = pitch_scale
	wet.pitch_scale = pitch_scale
	dry.max_distance = max_distance
	wet.max_distance = max_distance
	dry.autoplay = autoplay
	wet.autoplay = autoplay
	dry.playing = playing or autoplay
	wet.playing = playing or autoplay


func _physics_process(delta : float) -> void:
	if Engine.is_editor_hint():
		return

	ear = get_viewport().get_audio_listener_3d()
	if not is_instance_valid(ear):
		ear = get_viewport().get_camera_3d()

	is_out_of_range = self.global_position.distance_to(ear.global_position) > max_distance

	# the following avoids updating audio stream players unless there is a change needed
	if is_out_of_range and not dry.stream_paused:
		dry.stream_paused = true
		wet.stream_paused = true
		raycast.target_position = Vector3.ZERO
		#return
	elif not is_out_of_range and dry.stream_paused:
		dry.stream_paused = false
		wet.stream_paused = false

	if is_out_of_range:
		raycast.enabled = false
		return
	else:
		raycast.enabled = true

	raycast.target_position = ear.global_position - self.global_position
	is_occluded = raycast.is_colliding()

	if is_occluded and not dry.stream_paused:
		dry.stream_paused = true
	elif not is_occluded and dry.stream_paused:
		dry.seek(wet.get_playback_position()) # dry will go out of sync with wet otherwise
		dry.stream_paused = false
