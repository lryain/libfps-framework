extends SubViewportContainer

@export var settle_frames : int = 20

@export var sub_viewport: SubViewport


func settle():
	for i in range(0, settle_frames):
		await get_tree().process_frame

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await settle()
	print("Saving frame...")
	var filename = "user://photobooth_%s.webp" % Time.get_datetime_string_from_system()
	sub_viewport.get_texture().get_image().save_webp(filename, false, 1.0)
	print("Saved %s" % filename)
	get_tree().quit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
