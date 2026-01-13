#@tool
class_name RigidBodySFX
extends AudioStreamPlayer3D

const ANG_VELOCITY_MULTIPLIER : float = 1
const MAX_SOUNDS_PLAYING = 2048

@export var gain_db : float = 0
@export var friction_gain_db : float = 0

@onready var friction : AudioStreamPlayer3D = $FrictionSFX

@export_range(0.0, 1.0, 0.05, "or_greater") var vibration_factor: float = 0.0

@export var enabled : bool = true
@export var debug : bool = false

@export var friction_impulse_threshold : float = 0.01
@export var impact_impulse_threshold : float = 0.5

static var counter : Node3D ## usually first instance of the scene takes over counting global instance number and

static var sounds_playing_mutex : Mutex
static var sounds_playing : int = 0:
	set(value):
		sounds_playing_mutex.lock()
		sounds_playing = value

		if sounds_playing > most_sounds_playing:
			most_sounds_playing = sounds_playing
		sounds_playing_mutex.unlock()

static var most_sounds_playing: int = 0

var rigid_body : RigidBody3D

var colliding_bodies : Array[Node3D]
var prev_colliding_bodies : Array[Node3D]

var velocity_delta_magnitude : float
var ang_velocity_delta_magnitude : float
var prev_velocity : Vector3
var prev_ang_velocity : Vector3
var prev_velocity_delta_magnitude : float
var prev_ang_velocity_delta_magnitude : float

var total_impulse_magnitude : float
var prev_total_impulse_magnitude : float

#static var collision_sounds: Array[AudioStream] = [
	#preload("res://data/audio/sfx/physics/collision_01.wav"),
	#preload("res://data/audio/sfx/physics/collision_02.wav"),
	#preload("res://data/audio/sfx/physics/collision_03.wav"),
	#preload("res://data/audio/sfx/physics/collision_04.wav"),
	#]

#@export_range(1,4,1) var collision_sound_type: int = 1:
	#set(value):
		#collision_sound_type = value
		#stream = collision_sounds[value - 1]


static func _static_init() -> void:
	sounds_playing_mutex = Mutex.new()


func _ready() -> void:
	if not counter:
		counter = self

	if Engine.is_editor_hint():
		return

	assert(get_parent_node_3d() is RigidBody3D,\
			"RigidBodySfx needs to be a direct child of a rigid body to work")
	rigid_body = get_parent_node_3d()

	rigid_body.contact_monitor = true
	rigid_body.max_contacts_reported = 3

	finished.connect(on_sound_stopped)

	friction.volume_db = -80


func _exit_tree() -> void:
	if debug:
		print("RigidBoidySFX most concurrent voices: %d" % [most_sounds_playing])


func _physics_process(delta: float) -> void:
	if not enabled:
		return

	if rigid_body.sleeping:
		friction.stop()
		stop()
		return


	#if rigid_body.get_contact_count() > 0:
	# stable decay of friction sound if there's no micro-collisions to up that. decay slower if we're touching more bodies


	#friction.pitch_scale = move_toward(friction.pitch_scale, 0.1, delta * 0.5)

	if Engine.is_editor_hint():
		return

	if OS.has_feature('debug'):
		if sounds_playing >= MAX_SOUNDS_PLAYING:
			push_error("RigidBodySFX reached a limit of max sounds played concurrently: ", sounds_playing)
			return

		if Engine.get_physics_frames() % 600 == 1:
			if counter == self:
				if OS.has_feature('debug'):
					#print("RigidBodySFX top concurrent sounds: ", most_sounds_playing)
					most_sounds_playing = 0

	#if Engine.get_physics_frames() % 15 == 0:
		#print("RigidBodySFX: velocity_delta_magnitude: ", velocity_delta_magnitude)
		#print("RigidBodySFX: ang_velocity_delta_magnitude: ", ang_velocity_delta_magnitude)
	#if rigid_body.get_contact_count() == 0:
		#return

	velocity_delta_magnitude = (prev_velocity - rigid_body.linear_velocity).length()
	ang_velocity_delta_magnitude = (prev_ang_velocity - rigid_body.angular_velocity).length()

	prev_velocity = rigid_body.linear_velocity
	prev_ang_velocity = rigid_body.angular_velocity
	prev_velocity_delta_magnitude = velocity_delta_magnitude
	prev_ang_velocity_delta_magnitude = ang_velocity_delta_magnitude

	prev_total_impulse_magnitude = total_impulse_magnitude
	total_impulse_magnitude = velocity_delta_magnitude + ang_velocity_delta_magnitude * ANG_VELOCITY_MULTIPLIER

	var event_category : String = "PAUSE"
	var do_play : bool = false

	if rigid_body.get_contact_count() == 0: ## we're mid-air
		friction.volume_db = move_toward(friction.volume_db, -80, delta * 200)
		do_play = false
	## impact below threshold
	elif total_impulse_magnitude < friction_impulse_threshold:
		if debug:
			event_category = "NEGLIGIBLE"
		do_play = false
		# decay friction sound
		friction.play(randf() * friction.stream.get_length())
		friction.volume_db = move_toward(friction.volume_db, -80, delta * 400) + friction_gain_db
	## micro-collision - increases friction sfx
	elif total_impulse_magnitude < impact_impulse_threshold:
		if debug:
			event_category = "FRICTION"
			#print("FRI0CTION\tImpulse %02.2f\tvoices: %d\t node: %s" % [total_impulse_magnitude, sounds_playing, rigid_body.name])
		do_play = false
		friction.play(randf() * friction.stream.get_length())
		friction.volume_db = move_toward(friction.volume_db,\
				pow(clamp(remap(velocity_delta_magnitude, friction_impulse_threshold, impact_impulse_threshold, 0, 1), 0, 1), 6.0), delta * 100) + friction_gain_db

		# if the friction increased, shuffle the loop to break it up
		#if total_impulse_magnitude > prev_total_impulse_magnitude:
			#event_category += "+"
			#friction.play(randf() * friction.stream.get_length())
		#friction.volume_db remap(total_impulse_magnitude, 0.0, 1.0, -80, 00) + friction_gain_db * delta

		#friction.pitch_scale += clamp(remap(total_impulse_magnitude, 0.0, 1.0, 0.1, 1.0), 0.05, 2.0) * delta# + friction_gain_db

	## distinguihsable impact - play a one-shot
	elif total_impulse_magnitude >= impact_impulse_threshold:
		do_play = true
		event_category = "DISTINCT"
		var new_volume = pow(remap(total_impulse_magnitude, impact_impulse_threshold, 4.0, 0, 1.0), 4.0)
		if do_play and sounds_playing >= MAX_SOUNDS_PLAYING:
			event_category = "REAL BUSY"
		elif do_play and ((not playing) or (new_volume > volume_linear + 1)):
			play()
			volume_linear = new_volume + db_to_linear(gain_db)
			sounds_playing_mutex.lock()
			sounds_playing += 1
			sounds_playing_mutex.unlock()
			if not is_zero_approx(vibration_factor):
				#var ongoing_vib_strength = Input.get_joy_vibration_strength(0)
				#var ongoing_vib_duration = Input.get_joy_vibration_duration(0)
				Input.start_joy_vibration(0, (vibration_factor / 2.0) * volume_linear, (vibration_factor - 0.5) * volume_linear * 2.0, vibration_factor * volume_linear * 10.0)
				Input.vibrate_handheld(vibration_factor * volume_linear * 10.0, (vibration_factor - 0.5) * volume_linear * 2.0)
				#Input.start_joy_vibration(0, 1.0 - vibration_factor, vibration_factor, vibration_factor * volume_linear * 10.0 + + ongoing_vib_duration * 0.5)
		elif do_play and playing:
			event_category = "BUSY"
			##play()
	 	#avoid subsequnt quieter impacts dimishing the volume too fast
		if new_volume < volume_linear:
			volume_linear = move_toward(volume_linear, new_volume, delta * 0.05) + db_to_linear(gain_db)
		else: # but they can increase the volume instantly
			volume_linear = new_volume + db_to_linear(gain_db)

	if friction.volume_db <= -80:
		friction.stop()

	if debug:
		print("%s\timpulse %02.2f\tvoices: %d\t node: %s\t vol dB: %0.2f\t friction vol dB: %0.2f"\
				% [event_category, total_impulse_magnitude, sounds_playing, rigid_body.name, volume_db, friction.volume_db])
	#print("RigidBodySfx: velocity delta %2.2f -> %1.2fdB" % \
			#[velocity_delta_magnitude + ang_velocity_delta_magnitude * ANG_VELOCITY_MULTIPLIER, volume_db])


func on_sound_stopped():
	sounds_playing_mutex.lock()
	sounds_playing -= 1
	sounds_playing_mutex.unlock()
