extends CanvasLayer

signal finished

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed:
			abort() # finish early


func start() -> void:
	Log.log("IntroSequence: start")

	# the animation itself now has a track to call finish() early
	# the line below would be required if that wasn't the case
	# otherwise, the intro screen would never give way
	#%AnimationPlayer.animation_finished.connect(finish)
	%AnimationPlayer.play(&"intro")


func finish(arg) -> void:
	Log.log("IntroSequence: finished animation (%s)" % [str(arg)], Log.Type.INFO)
	await ScreenFade.fade_out(1.0, Color.BLACK, self.queue_free, "IntroSequence: finish(%s)" % str(arg))#, %AnimationPlayer.stop)
	finished.emit()


func abort() -> void:
	%AnimationPlayer.pause()
	$SubViewportContainer/SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Log.log("IntroSequence: aborting", Log.Type.INFO)
	await ScreenFade.fade_out(0.25, Color.WHITE, func(): %AnimationPlayer.stop(); self.queue_free())
	ScreenFade.set_color(Color.BLACK)
	Log.log("IntroSequence: aborted", Log.Type.INFO)
	finished.emit()
