class_name MoverComponent
extends EntityComponent

@onready var debug_indicator : DebugIndicator = get_node_or_null("DebugIndicator")

var move_progress : float = 0.0:
	set(value):
		move_progress_previous = move_progress
		move_progress = value
		if not is_node_ready():
			await ready
		update_debug_indicator_text()
		if debug_indicator:
			debug_indicator.dot_color.b = clamp(move_progress, 0, 1)
		host_entity.set(&"position", lerp(start_position, target_position, _applied_speed(move_progress)))

var move_progress_previous : float

var start_position : Vector3
var target_position : Vector3
@export var target_offset : Vector3

signal start_reached # reached?
signal target_reached

## The included trigger coponent uses this to communicate with the mover entity
var active : bool = 0:
	set(value):
		if value == active:
			return
		active = value

		if direction == 0 and\
			is_zero_approx(move_progress) and\
			active:
				direction = 1
		elif direction == 0 and\
			is_equal_approx(move_progress, 1.0) and\
			not active:
				direction = -1


@export var direction : int = 0:
	set(value):
		if value == direction:
			return # skip non-updates
		direction = value

		#if active:
			#$AudioLoop.play()
		#else:
			#$AudioLoop.stop()

		if not debug_indicator:
			return
		update_debug_indicator_text()
		match direction:
			1:
				debug_indicator.dot_color = Color.GREEN
			-1:
				debug_indicator.dot_color = Color.YELLOW
			0:
				debug_indicator.dot_color = Color.BLUE

@export var move_duration_seconds : float = 5.0
#@export var destination_rest_duration_seconds : float = 1.5
#var auto_return_at_tick_msec : int = -1
#@export var auto_return : bool = true


@export var move_bezier_easing_offset : float = 0
@export var move_progress_curve : Curve


@export_category("Audio")

@export var audio_loop_stream : AudioStream
@export var audio_start_stream : AudioStream
@export var audio_stop_stream : AudioStream

@export var audio_volume_db = -12
@export var audio_loop_pitch : float = 1.0

var audio_loop_tween : Tween


func _init_state(state : Entity.State) -> EntityComponent.State:
	#state.add_attribute("pos", &"position", Entity.Attribute.Type.VECTOR3)
	state.add_attribute("dir", &"direction", Entity.Attribute.Type.INTEGER)
	state.add_attribute("mps", &"move_progress", Entity.Attribute.Type.FLOAT)
	return state


func update_debug_indicator_text():
	if is_instance_valid(debug_indicator):
		debug_indicator.label_text = "Mover direction: %d, progress: %1.2f" % [direction, move_progress]
	else:
		push_warning("Mover tried to update DebugIndicator that was not there")


func _ready() -> void:
	while not is_instance_valid(host_entity):
		find_host_entity()
		await get_tree().process_frame

	start_position = host_entity.get(&"position")
	target_position = host_entity.get(&"position") + (host_entity.get(&"global_transform").basis * target_offset) # local space offset

	var tries = 10

	while get_node_or_null("%AudioLoop") == null:
		await get_tree().process_frame
		tries -= 1
		if tries == 0:
			push_error("MoverComponent %s cound't locate $AudioLoop sound player!" % [name])

	%AudioLoop.stream = audio_loop_stream
	%AudioLoop.play(randf_range(0, audio_loop_stream.get_length()))
	%AudioLoop.stream_paused = true

	if move_progress_curve:
		move_progress_curve.bake()

	audio_loop_tween = create_tween()
	super()


func _speed(move_progress : float):
	if move_progress_curve:
		var sample_spread = 0.005
		var sample_undershot = move_progress_curve.sample_baked(move_progress - sample_spread / 2.0)
		var sample_overshot = move_progress_curve.sample_baked(move_progress + sample_spread / 2.0)
		return abs((sample_overshot - sample_undershot) / sample_spread)

	else:
		return abs(bezier_derivative(0,
				move_bezier_easing_offset,
				1.0 - move_bezier_easing_offset,
				1, move_progress))


func _applied_speed(move_progress : float):
	if move_progress_curve:
		#print("Move progress curve sampled at %0.3f gives %0.3f" %\
				#[move_progress,
				#move_progress_curve.sample_baked(move_progress)])
		return move_progress_curve.sample_baked(move_progress)
	else:
		return bezier_interpolate(0,
				move_bezier_easing_offset,
				1.0 - move_bezier_easing_offset,
				1, move_progress)


func _process_tick(delta: float, tick: int, tick_msec: int) -> void:
	if direction == 1 and move_progress < 1:
		%AudioLoop.stream_paused = false
		#$AudioLoop.pitch_scale = clamp(0.001, 2, speed)
		move_progress += delta / move_duration_seconds
	elif direction == -1 and move_progress > 0:
		%AudioLoop.stream_paused = false
		move_progress -= delta / move_duration_seconds

	if move_progress == 0 and direction == -1:
		start_reached.emit()
		%AudioLoop.stream_paused = true
		%AudioOneShot.stream = audio_stop_stream
		%AudioOneShot.play()
		direction = 0

	if move_progress == 1 and direction == 1:
		target_reached.emit()
		%AudioLoop.stream_paused = true
		%AudioOneShot.stream = audio_stop_stream
		%AudioOneShot.play()
		# remain stationary if the trigger is active still
		if active:
			direction = 0
		else: # otherwise return to starting position
			direction = -1

	move_progress = clampf(move_progress, 0, 1)
	if get_node_or_null("%AudioLoop") == null:
		return
	if not %AudioLoop.stream_paused:
		#print("Mover progress: %0.2f \tspeed: \t%0.2f" % [move_progress, speed])
		%AudioLoop.pitch_scale = clamp(0.01, 2, _speed(move_progress)) * audio_loop_pitch
		%AudioLoop.volume_db = audio_volume_db + linear_to_db(_speed(move_progress))
		#print("mover volume_db: ", $AudioLoop.volume_db)

		#var calculated_speed = _applied_speed(move_progress) - _applied_speed(move_progress_previous)
		#print("Calculated mover speed: %0.2f" % _speed(move_progress))
