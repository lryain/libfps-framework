@icon("res://addons/liblast_framework/entity/ambient_sound/ambient_sound.svg")
class_name AmbientSound
extends Entity

@export var dry: AudioStreamPlayer3D
@export var wet: AudioStreamPlayer3D
@export var raycast: RayCast3D

@export var stream: AudioStream: #check for nulls before assigning, some orphenned node caused issues otherwise
	set(value): stream = value; if dry: dry.stream = stream; if wet: wet.stream = stream

@export var pitch_scale: float = 1.0:
	set(value): pitch_scale = value; dry.pitch_scale = pitch_scale; wet.pitch_scale = pitch_scale

@export var volume_db: float = -12.0:
	set(value): volume_db = value; dry.volume_db = volume_db; wet.volume_db = volume_db

@export var unit_size: float = 4.0:
	set(value): pitch_scale = value; dry.pitch_scale = pitch_scale; wet.pitch_scale = pitch_scale

@export var max_distance: float = 32.0:
	set(value): max_distance = value; dry.max_distance = max_distance; wet.max_distance = max_distance

@export var dry_distance_factor: float = 0.25 ## the wet steream will be paused if the ear is closer than max_distance * dry_distance_factor

@export var autoplay: bool = true:
	set(value): autoplay = value; dry.autoplay = autoplay; wet.autoplay = autoplay

@export var playing: bool = false:
	set(value):
		playing = value
		if dry:
			dry.playing = playing
		if wet:
			wet.playing = playing

var ear: Node3D
var ear_distance: float = INF
var is_occluded: bool = true
var is_out_of_range: bool = true


#func _init():
#

func _init_state(state) -> Entity.State:
	state.add_attribute("ply", "playing", Entity.Attribute.Type.BOOL)
	#state.add_attribute("vdb", "volume_db", Entity.Attribute.Type.FLOAT)

	return state



func _ready():
	if not is_instance_valid(stream):
		push_error("AmbientSound: starting without valid audio stream set!")

	# inititalizing audio stream players
	if not Engine.is_editor_hint():
		playing = playing or autoplay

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
	dry.playing = playing
	wet.playing = playing


func _process_frame(delta : float, tick : int, tick_msec: int):
	if Engine.is_editor_hint():
		return

	ear = get_viewport().get_audio_listener_3d()
	if not is_instance_valid(ear):
		ear = get_viewport().get_camera_3d()

	ear_distance = self.global_position.distance_to(ear.global_position)
	is_out_of_range = ear_distance > max_distance

	# the following avoids updating audio stream players unless there is a change needed
	if is_out_of_range and not dry.stream_paused:
		# check if we're playing sound while out of range
		dry.stream_paused = true
		wet.stream_paused = true
		#return
	elif not is_out_of_range and dry.stream_paused:
		dry.stream_paused = false
		wet.stream_paused = false
	elif not is_out_of_range and not is_occluded:
		if wet.stream_paused and ear_distance > max_distance * dry_distance_factor:
			wet.stream_paused =  false
		elif not wet.stream_paused and ear_distance <= max_distance * dry_distance_factor:
			wet.stream_paused =  true

	elif not is_out_of_range and not is_occluded and wet.stream_paused:
		wet.stream_paused =  ear_distance <= max_distance * dry_distance_factor

	if is_out_of_range:
		# only check for occlusion if the sound in in hearing range
		raycast.target_position = Vector3.ZERO
		raycast.enabled = false
		return
	else:
		raycast.enabled = true

	# still here? let's check for occlusion
	raycast.target_position = ear.global_position - self.global_position
	is_occluded = raycast.is_colliding()

	if is_occluded and not dry.stream_paused:
		dry.stream_paused = true
	elif not is_occluded and dry.stream_paused:
		dry.seek(wet.get_playback_position()) # dry will go out of sync with wet otherwise
		dry.stream_paused = false


func _process_tick(delta : float, tick : int, tick_msec: int):
	pass
