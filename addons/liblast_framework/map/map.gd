## The container object for the map.
extends Node3D
class_name Map

@export var content_metadata: ContentMetadata
@export var preview_camera: PreviewCamera
@export var game_mode: GameMode

#var world_3d : World3D

var global_radio = RadioChannel.new()

var debug_render_mode: CVarRef


static func get_metadata_resource_path(map_scene_file_path: String) -> String:
	return map_scene_file_path.trim_suffix(".tscn") + "_metadata.res"


func get_spawn_transform(requirements: Variant = null) -> Transform3D:
	var available_spawnpoints: Array
	available_spawnpoints = get_tree().get_nodes_in_group(&"spawnpoints").\
			filter(func(x): return x.can_spawn(requirements))
	if available_spawnpoints.is_empty():
		Log.log("Map: no spawnpoint matching given requirements (%s) is currently available. Returning a random one - this can go badly!"\
				% var_to_str(requirements), Log.Type.PANIC)
		return get_tree().get_nodes_in_group(&"spawnpoints").pick_random().get_global_transform()
	return available_spawnpoints.pick_random().get_global_transform()


func _set_debug_render_mode(value):
	get_viewport().debug_draw = value
	Log.log("Map: setting Viewport Debug Draw mode to %s " %\
			str(value as RenderingServer.ViewportDebugDraw), Log.Type.INFO)


func _ready():
	#if Engine.is_editor_hint():

	debug_render_mode = CVarRef.new("debug.render_mode", null, RenderingServer.ViewportDebugDraw.VIEWPORT_DEBUG_DRAW_DISABLED)
	debug_render_mode.setter = _set_debug_render_mode
	for spawnpoint in get_tree().get_nodes_in_group(&"spawnpoints"):
		Log.log("Spawnpoint found: \"%s\" (%s)" % [spawnpoint.label, spawnpoint.name], Log.Type.INFO)

	if OS.has_feature("editor"):
		await render_preview_image()


func render_preview_image() -> void:
	if not is_instance_valid(content_metadata):
		Log.log("Map %s has no Metadata. Generating one. Please review it!" % scene_file_path, Log.Type.PANIC)
		content_metadata = ContentMetadata.new()
		content_metadata.content_uuid = UUID.new()
		content_metadata.description = "<metadata generated automatically>"
		content_metadata.authors.append("Liblast Contributors")

	Log.log("Map: rendering preview image", Log.Type.INFO)
	var start_time = Time.get_ticks_msec()
	var prev_image : Image
	prev_image = await _get_preview_image()
	#prev_image.resize(2048, 1024, Image.INTERPOLATE_LANCZOS)
	prev_image.resize_to_po2(false, Image.INTERPOLATE_LANCZOS)
	await get_tree().process_frame
	Log.log("Generate Map Preview mipmaps: %s" % error_string(prev_image.generate_mipmaps()))
	await get_tree().process_frame
	prev_image.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_SRGB)
	#prev_image.resize(320, 180, Image.INTERPOLATE_LANCZOS)
	content_metadata.preview_image = prev_image

	# for debugging
	#prev_image.save_webp(scene_file_path.trim_suffix(".tscn") + "_preview.webp", false, 1.0)
	await get_tree().process_frame
	ResourceSaver.save(content_metadata, get_metadata_resource_path(scene_file_path), ResourceSaver.FLAG_BUNDLE_RESOURCES & ResourceSaver.FLAG_COMPRESS)
	#ResourceSaver.save(PackedScene., scene_file_path) # overwrite map scene to include reference to the resource
	Log.log("Map: completed preview image render in %0.3f seconds" % [float(Time.get_ticks_msec() - start_time) / 1000.0], Log.Type.SUCCESS)


func _get_preview_image() -> Image:
	var vp : SubViewport = get_viewport()
	preview_camera.make_current()
	var scale = vp.scaling_3d_scale
	var scale_mode = vp.scaling_3d_mode
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 4.0 # oversampling
	var taa = vp.use_taa
	vp.use_taa = true
	var size = vp.size
	vp.size = Vector2i(1920,1080) * 2
	var col_hint = get_tree().debug_collisions_hint
	get_tree().debug_collisions_hint = false
	vp.debug_draw = Viewport.DEBUG_DRAW_DISABLED
	# give TAA some time to do it's magic
	Log.log("Map: rendering preview image", Log.Type.INFO)
	for i in range(0, 4):
		await get_tree().process_frame
	# capture frame
	var image =  vp.get_texture().get_image()
	# restore previous viewport settings
	vp.scaling_3d_scale = scale
	vp.scaling_3d_mode = scale_mode
	vp.size = size
	vp.use_taa = taa
	get_tree().debug_collisions_hint = col_hint
	Log.log("Map: OK", Log.Type.SUCCESS)
	return image


func _init():
	pass
	#global_radio.channel_id = 0
	#global_radio.channel_name = str(name) + "global chat"
	#global_radio.welcome_message = "welcome!"
