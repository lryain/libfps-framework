extends Control

@export var settle_frames : int = 20

@export var sub_viewport: SubViewport


func settle():
	for i in range(0, settle_frames):
		await get_tree().process_frame


func capture_frame(tag: String, time: String):
	Log.log("Capturing frame...", Log.Type.INFO)
	var filename = "user://photobooth_%s_%s.webp" % [time, tag]
	sub_viewport.get_texture().get_image().save_webp(filename, false, 1.0)
	Log.log("Saved to %s" % filename, Log.Type.SUCCESS)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var time = Time.get_datetime_string_from_system()
	sub_viewport.debug_draw = Viewport.DEBUG_DRAW_DISABLED
	await settle()
	capture_frame(time, "beauty")
	sub_viewport.debug_draw = Viewport.DEBUG_DRAW_LIGHTING
	await settle()
	capture_frame(time, "lighting")
	sub_viewport.debug_draw = Viewport.DEBUG_DRAW_WIREFRAME
	await settle()
	capture_frame(time, "wireframe")
	get_tree().quit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not Log._log_history.is_empty():
		$StatusLabel.text = Log._log_history.front()['message']
