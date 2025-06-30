extends CanvasLayer

signal finished

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed:
			abort() # finish early


func start() -> void: # call_on_finished: Callable
	Logger.log("IntroSequence: fade in")
	await ScreenFade.fade_in(1, Color.RED)
	Logger.log("IntroSequence: start")
	%AnimationPlayer.play(&"intro")
	%AnimationPlayer.animation_finished.connect(finish)
	#if call_on_finished:
		#%AnimationPlayer.animation_finished.connect(call_on_finished)


func finish(arg) -> void:
	#%AnimationPlayer.pause()
	Logger.log("IntroSequence: finished animation (%s)" % [str(arg)], Logger.MessageType.INFO)
	await ScreenFade.fade_out(0.25, Color.WHITE, %AnimationPlayer.stop)
	finished.emit()
	queue_free()


func abort() -> void:
	%AnimationPlayer.pause()
	$SubViewportContainer/SubViewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	Logger.log("IntroSequence: aborting animation", Logger.MessageType.INFO)
	await ScreenFade.fade_out(0.25, Color.WHITE, %AnimationPlayer.stop)
	Logger.log("IntroSequence: aborted", Logger.MessageType.INFO)
	finished.emit()
	queue_free()
