extends CanvasLayer

signal finished

var _aborted: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch:
		if event.pressed:
			if %AnimationPlayer.is_playing():
				abort() # finish early


func start() -> void:
	Log.log("IntroSequence: start")

	# the animation itself now has a track to call finish() early
	# the line below would be required if that wasn't the case
	# otherwise, the intro screen would never give way
	#%AnimationPlayer.animation_finished.connect(finish)
	%AnimationPlayer.play(&"intro")
	_aborted = false


func finish(arg) -> void:
	Log.log("IntroSequence: finished animation (%s)" % [str(arg)], Log.Type.INFO)
	ScreenFade.fade_out(1.0, Color.BLACK, self.queue_free, "IntroSequence: finish(%s)" % str(arg))#, %AnimationPlayer.stop)
	finished.emit()


func abort() -> void:
	if _aborted:
		return
	_aborted = true
	$SubViewportContainer/SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Log.log("IntroSequence: aborting", Log.Type.INFO)
	var fade = ScreenFade.fade_out(0.25, Color.WHITE, func(): %AnimationPlayer.stop(); self.queue_free(), "IntroSequence: abort")
	Log.log("IntroSequence: aborted", Log.Type.INFO)
	fade.finished.connect(func(): finished.emit())
