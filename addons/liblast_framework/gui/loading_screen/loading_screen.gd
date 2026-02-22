class_name LoadingScreen
extends CanvasLayer

signal finished

@export var progress: float = -1:
	set = _set_progress
@onready var subviewport = $SubViewportContainer/SubViewport
@export var loading_stages_colors: Array[Color]
@export var animation_target_framerate: int = 30 # prevents the animation from using too much GPU time

var _max_progress_since_last_stage_change: float = 0
var loading_stage: int = -1:
	set = _set_loading_stage

var _animation_last_frame_update_time: float = 0


func _ready() -> void:
	%ProgressBar.value = -1
	# mute SFX during loading
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), true)
	Focus.change(Focus.Target.LOADING)


func _set_progress(value):
	progress = value
	_max_progress_since_last_stage_change = max(_max_progress_since_last_stage_change, value)

	if value >= 0:
		# snap down
		%ProgressBar.indeterminate = false
		if _max_progress_since_last_stage_change < %ProgressBar.value:
			%ProgressBar.value = _max_progress_since_last_stage_change

		if $AnimationSubViewportContainer.visible:
			%Particles.emitting = true
			%Particles.process_material.set_shader_parameter(&"emission_box_extents",\
					Vector3(%ProgressBar.size.x * _max_progress_since_last_stage_change / 2.0, %ProgressBar.size.y, 0))
			%Particles.amount_ratio = _max_progress_since_last_stage_change
			%Particles.process_material.set_shader_parameter(&"emission_shape_offset",\
					Vector3(%ProgressBar.position.x - (%ProgressBar.size.x * (1 - _max_progress_since_last_stage_change)) / 2.0, 0, 0))
			#%Particles.set_instance_shader_parameter(&"initial_color_pos") = loading_stage
			%Particles.process_material.set_shader_parameter(&"initial_color", loading_stages_colors[loading_stage])
	else:
		%ProgressBar.indeterminate = true
		if $AnimationSubViewportContainer.visible:
			%Particles.emitting = false

	if $AnimationSubViewportContainer.visible:
		%ProgressBar2.value = %ProgressBar.value


func _set_loading_stage(value):
	loading_stage = value
	_set_progress_bar_color_from_stage()


func set_destination_string(destination: String):
	%DestinationLabel.text = destination


func set_loading_description_string(description: String):
	%LoadingDescriptionLabel.text = description


func increment_loading_stage():
	loading_stage += 1
	_max_progress_since_last_stage_change = -1


func _set_progress_bar_color_from_stage():
	%ProgressBar.modulate = loading_stages_colors[loading_stage]
	if $AnimationSubViewportContainer.visible:
		%ProgressBar2.modulate = loading_stages_colors[loading_stage]


#func _init() -> void:
	#visible = false
	#await ScreenFade.fade_out(0.1, Color.BLUE)


## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#visible = true
	#ScreenFade.fade_in(0.1, Color.RED)
	process_mode = Node.PROCESS_MODE_ALWAYS


## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if %ProgressBar.indeterminate:
		return

	# lerp up
	if _max_progress_since_last_stage_change > %ProgressBar.value:
		%ProgressBar.value = lerp(%ProgressBar.value, _max_progress_since_last_stage_change, delta * 16.0)

	if not $AnimationSubViewportContainer.visible:
		%AnimationSubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	else:
		_animation_last_frame_update_time += delta
		if _animation_last_frame_update_time >= (1.0 / animation_target_framerate):
			_animation_last_frame_update_time -= 1.0 / animation_target_framerate
			%AnimationSubViewport.render_target_update_mode = SubViewport.UPDATE_ONCE

	%ConsoleLogLastLine.clear()
	%ConsoleLogLastLine.push_mono()
	%ConsoleLogLastLine.append_text(Log._log_history.back()['styled_message'])

	var prev_progress = %PreviewImage.material.get_shader_parameter(&"progress")
	if loading_stage and %ProgressBar.value:
		%PreviewImage.material.set_shader_parameter(&"progress",\
				max(prev_progress,\
						lerp(prev_progress,\
								clamp(float(loading_stage) * 0.225 + float(%ProgressBar.value) * 0.5, 0.0, 1.0),\
						delta * 2.0),
					)
				)
	#else:
		#%PreviewImage.material.set_shader_parameter(&"LOD", 10.0)

## MapLoader calls this function, when it's done with it's stuff and is ready to un-pause the game and start it up
## This hook lets the loading screen nicely disappear with smooth animation (MapLoader should not cause high system load at this point)
## The LoadingScreen:
## 1. starts a fade to black
## 2. then hides itself
## 3. queues itself for deletion in next process frame
## 4. emits the finished signal which MapLoader is awaiting in the background
## 5. lastly - schedules a fade IN that will fade from black to the game
func finish():
	if CVars.get_cvar_from_path("debug.fast_load").value == true:
		Log.log("LoadingScreen: fast_load enabled, skipping transitions...")
		var black_out = ScreenFade.pause(0.01, "black out") # make sure we're on a fully black frame
		# before proceeding, because the following will cause a lag spike
		await black_out.finished
		self.hide()
		self.queue_free()
		ScreenFade.fade_in(0.05, Color.BLACK, func(): pass, "post-loading screen game fade IN")
		AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), false)
		self.finished.emit()
	else:
		ScreenFade.fade_out(0.5, Color.BLACK, func(): pass, "loading screen fade OUT")
		var black_out = ScreenFade.pause(0.01, "black out") # make sure we're on a fully black frame
		# before proceeding, because the following will cause a lag spike
		await black_out.finished
		AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), false)
		self.hide()
		self.queue_free()
		ScreenFade.fade_in(2.0, Color.BLACK, func(): pass, "post-loading screen game fade IN")
		self.finished.emit()
