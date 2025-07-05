extends CanvasLayer

signal finished


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed:
			abort() # finish early


func start() -> void:
	Logger.log("IntroSequence: start")
	%AnimationPlayer.animation_finished.connect(finish)
	ScreenFade.fade_in(0) # necessary to prepare for an incoming fade out
	%AnimationPlayer.play(&"intro")


func finish(arg) -> void:
	Logger.log("IntroSequence: finished animation (%s)" % [str(arg)], Logger.MessageType.INFO)
	await ScreenFade.fade_out(1.0, Color.BLACK, self.queue_free)#, %AnimationPlayer.stop)
	finished.emit()


func abort() -> void:
	%AnimationPlayer.pause()
	$SubViewportContainer/SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Logger.log("IntroSequence: aborting animation", Logger.MessageType.INFO)
	await ScreenFade.fade_out(0.25, Color.WHITE, func(): %AnimationPlayer.stop(); self.queue_free())
	Logger.log("IntroSequence: aborted", Logger.MessageType.INFO)
	finished.emit()
