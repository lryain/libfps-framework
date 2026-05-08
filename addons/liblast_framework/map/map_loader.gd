## Handles loading and initializing a map so that Game can use it
class_name MapLoader
extends Node

signal finished(map: Map)

enum MapLoadingState {
	NONE, # haven't even started
	LOADING, # loading the map data from disk
	SPAWNING, # instantiating the map
	FLICKER_SUPPRESSION_1ST_PASS, # waiting for the ReflectionProbes in the map to bake and stop flashing white
	FLICKER_SUPPRESSION_2ND_PASS, # waiting for the ReflectionProbes in the map to bake and stop flashing white
	READY, # the map is ready
	}

#var map_path: String
var map: Map

var _map_path: String
var _map_metadata_path: String
var _map_metadata: ContentMetadata = null
var _map_preview_texture_rect: TextureRect
var role: GamePeer.Role

var _light_checker: LightChecker

var loading_screen_scene_path: String = "res://addons/liblast_framework/gui/loading_screen/loading_screen.tscn"
var loading_screen: Node

## Track the stage of the map preparation process
var map_loading_state: MapLoadingState = MapLoadingState.NONE

var flicker_suppresion_vp_texture: ViewportTexture
var fs_vp_prev_image: Image
var fs_stable_frames: int = 0
var fs_1st_pass_total_frames: int = 0
var fs_2nd_pass_total_frames: int = 0
var fs_maximum_total_frames: int = 800 # the flicker suppression may not last longer than this no matter what
var fs_required_stable_frames: int = 20
var fs_2nd_pass_required_stable_frames: int = 20

var fs_maximum_vp_metrics_mean: float = 0.01 # this value needs to slowly creep up if there' no change
var fs_average_vp_metrics_mean: float = 0
var fs_vp_metrics_mean_history: Array [float]
var fs_vp_metrics_mean_history_max_size: int = 100

var time_start_msec: int
var time_ready_msec: int

var debug_map_loading: bool = false

## LIFECYCLE


func _init() -> void:
	time_start_msec = Time.get_ticks_msec()
	loading_screen = ResourceLoader.load("res://addons/liblast_framework/gui/loading_screen/loading_screen.tscn").instantiate()
	loading_screen.visible = false
	add_child(loading_screen)
	await loading_screen.ready
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	update_loading_screen()
	#if flicker_suppresion_vp_texture:
		#flicker_suppresion_vp_texture.get_image().save_png("user://%d.png" % Engine.get_process_frames())


### METHODS

func spawn_light_checker(parent: Node3D) -> void:
	var light_checker_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/core/debug/light_checker.tscn")
	_light_checker = light_checker_scene.instantiate()
	parent.call_deferred(&"add_child", _light_checker)


func map_name_from_path(path: String) -> String:
	return (path.rsplit("/", false, 1)[1]).trim_suffix(".tscn").capitalize()


func start(map_path: String):
	_map_path = map_path
	var role_str = str(GamePeer.Role.keys()[role]).capitalize()
	loading_screen.set_destination_string(role_str)
	loading_screen.set_loading_description_string("initializing")

	await ScreenFade.fade_out(0.1, Color.BLACK, func(): loading_screen.visible = true, "fade out before loading starts")
	await ScreenFade.set_color(Color.BLACK)
	ScreenFade.fade_in(0.5, Color.BLACK, func(): pass, "fade in after loading starts")

	assert("load_and_spawn_map() was called but map_path is %s " % [str(map_path)])
	Log.log("Loading a map from file %s" % map_path, Log.Type.INFO)

	#if not loading_screen.is_node_ready():
		#loading_screen.request_ready()
		#await loading_screen.ready

	var start_time = Time.get_ticks_msec()

	# wait until we're part of the scene tree
	#await loading_screen.ready

	map_loading_state = MapLoadingState.LOADING
	loading_screen.increment_loading_stage()
	loading_screen.set_loading_description_string("loading map metadata")

	_map_metadata_path = Map.get_metadata_resource_path(_map_path)
	ResourceLoader.load_threaded_request(_map_metadata_path, "", false, ResourceLoader.CACHE_MODE_REUSE)
	await get_tree().process_frame
	_map_metadata = ResourceLoader.load_threaded_get(_map_metadata_path)
	var map_name = map_name_from_path(map_path) # fallback
	if _map_metadata:
		_map_preview_texture_rect = loading_screen.get_node("%PreviewImage")
		if is_instance_valid(_map_preview_texture_rect):
			_map_preview_texture_rect.texture = ImageTexture.create_from_image(_map_metadata.preview_image)
		if not _map_metadata.name.is_empty():
			map_name = _map_metadata.name
		Log.log("Map Loader: showing map preview image", Log.Type.SUCCESS)
	else:
		push_warning("Map Loader: failed to load map metadata!")
	await get_tree().process_frame
	
	var authors
	if _map_metadata.authors:
		authors = _map_metadata.authors[0]
		if _map_metadata.authors.size() >= 2:
			authors = _map_metadata.authors[0]
			for i in range(_map_metadata.authors.size() - 2):
				authors += ", " + _map_metadata.authors[i + 1]
			authors += " & " + _map_metadata.authors[_map_metadata.authors.size() - 1]
	
	loading_screen.set_destination_string(role_str + " [b]·[/b] [font size=28]" + map_name + "[/font]" + ("" if not authors else\
	("\n[font size=12]by: " + str(authors) + "[/font]")))
	loading_screen.set_loading_description_string("loading map scene")
	ResourceLoader.load_threaded_request(map_path, "", false, ResourceLoader.CACHE_MODE_REUSE)
	set_process(true) # stat updating the loading screen

	await get_tree().process_frame

	var load_status
	while map_loading_state != MapLoadingState.SPAWNING:
		await get_tree().process_frame
		load_status = ResourceLoader.load_threaded_get_status(map_path)
		if load_status == ResourceLoader.ThreadLoadStatus.THREAD_LOAD_LOADED:
			map_loading_state = MapLoadingState.SPAWNING
			loading_screen.increment_loading_stage()
	var map_scene = ResourceLoader.load_threaded_get(map_path)
	#map_loading_state = MapLoadingState.SPAWNING

	var end_time = Time.get_ticks_msec()

	var time_elapsed = end_time - start_time

	if map_scene is not PackedScene:
		push_error("Map failed to load from file %s" % map_path)
		return ERR_FILE_NOT_FOUND

	Log.log("Loaded map from file %s in %0.2f seconds" % [map_path, time_elapsed / 1000.0], Log.Type.INFO)

	map = map_scene.instantiate()
	map.name = "Map"
	get_tree().paused = true

	if CVars.get_cvar_from_path("client.flicker_suppression.enabled").value == false or\
			CVars.get_cvar_from_path("debug.fast_load").value == true:
		add_child(map)
	else:
		if not loading_screen.is_node_ready():
			await loading_screen.ready

		loading_screen.increment_loading_stage()

		map_loading_state = MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS
		loading_screen.set_loading_description_string("initializing rendering")
		loading_screen.subviewport.add_child(map)

		flicker_suppresion_vp_texture = loading_screen.subviewport.get_texture()

		fs_1st_pass_total_frames = 0

		while map_loading_state != MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS:
			await get_tree().process_frame
			fs_1st_pass_total_frames += 1

		loading_screen.increment_loading_stage()
		loading_screen.set_loading_description_string("precaching lighting")

		loading_screen.subviewport.size = get_viewport().size / 3.0
		loading_screen.subviewport.scaling_3d_scale = 0.25

		flicker_suppresion_vp_texture = get_viewport().get_texture()

		fs_2nd_pass_total_frames = 0

		while map_loading_state != MapLoadingState.READY:
			await get_tree().process_frame
			fs_2nd_pass_total_frames += 1

		var world_3d: World3D = loading_screen.subviewport.find_world_3d()
		RenderingServer.viewport_set_scenario(get_viewport().get_viewport_rid(), world_3d.scenario)
		get_viewport().own_world_3d = true
		get_viewport().world_3d = world_3d
		map.reparent(self, true)
		loading_screen.subviewport.get_parent().hide()
		#add_child(map)
		# pass created World3D to the target viewport, as otherwise
		# the generated reflection atlas associated with scenario
		# would not be used
		get_viewport().scaling_3d_scale = ProjectSettings.get_setting("rendering/scaling_3d/scale")
		get_viewport().scaling_3d_mode = ProjectSettings.get_setting("rendering/scaling_3d/mode")

	#loading_screen.increment_loading_stage()
	loading_screen.increment_loading_stage()
	loading_screen.set_loading_description_string("spawning light checker...")
	Log.log("Spawning LightChecker...", Log.Type.INFO)
	spawn_light_checker(map)
	await get_tree().process_frame

	map_loading_state = MapLoadingState.READY
	loading_screen.set_loading_description_string("finished")
	Log.log("MapLoader finished", Log.Type.INFO)
	loading_screen.progress = 1


	#while not is_instance_valid(characters_root):
		#await get_tree().process_frame
#
	#while not characters_root.is_node_ready():
		#await get_tree().process_frame

	#await get_tree().process_frame


	time_ready_msec = Time.get_ticks_msec()

	Log.log("Total map preparation time: %0.3f seconds" % [
		(time_ready_msec - time_start_msec) / 1000.0
		], Log.Type.SUCCESS)

	loading_screen.finish()
	await loading_screen.finished
	get_tree().paused = false

	finished.emit(map)


func update_loading_screen() -> void:
	if map_loading_state == MapLoadingState.LOADING:
		var progress: Array
		ResourceLoader.load_threaded_get_status(_map_path, progress)
		loading_screen.progress = float(progress[0])
		#Log.log("MapLoader progress: %s" % var_to_str(progress).strip_escapes(), Log.Type.PASSTHROUGH)
		loading_screen.set_loading_description_string("loading map")
		#print("Map loading progress: ", progress)
	elif map_loading_state in [
		MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS,
		MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS
		]:
		if map_loading_state == MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS and not loading_screen.subviewport:
			Log.log("Subviewport unavailable", Log.Type.ERROR)
			return

		loading_screen.progress = float(fs_stable_frames) / float(fs_required_stable_frames)

		var vp_img: Image

		vp_img = flicker_suppresion_vp_texture.get_image()


		var vp_metrics: Dictionary

		if fs_vp_prev_image:
			vp_metrics = vp_img.compute_image_metrics(fs_vp_prev_image, true)
		fs_vp_prev_image = vp_img

		if vp_metrics.is_empty():
			return

		if fs_vp_metrics_mean_history.size() > fs_vp_metrics_mean_history_max_size:
			fs_vp_metrics_mean_history.pop_front()
		fs_vp_metrics_mean_history.append(vp_metrics.mean)
		fs_average_vp_metrics_mean = fs_vp_metrics_mean_history.reduce(\
		func(accum: float, value: float):
			if accum == null:
				return
			return accum + value
		) / fs_vp_metrics_mean_history.size()

		if fs_average_vp_metrics_mean > fs_maximum_vp_metrics_mean:
			fs_maximum_vp_metrics_mean = move_toward(fs_maximum_vp_metrics_mean, fs_average_vp_metrics_mean, 0.0025)


		if vp_metrics.mean < fs_maximum_vp_metrics_mean:
			fs_stable_frames += 1
		else:
			fs_stable_frames = 0

		match map_loading_state:
			MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS:
				loading_screen.set_loading_description_string("initializing")
				if fs_stable_frames >= fs_required_stable_frames:
					Log.log("Map loading Flicker Suppression 1st Pass finished in %d frames" % fs_1st_pass_total_frames, Log.Type.INFO)
					fs_stable_frames = 0
					fs_maximum_vp_metrics_mean = 0.01
					fs_vp_metrics_mean_history.clear()
					map_loading_state = MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS
			MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS:
				loading_screen.set_loading_description_string("precaching")
				if fs_stable_frames >= fs_2nd_pass_required_stable_frames:
					Log.log("Map loading Flicker Suppression 2nd Pass finished in %d frames" % fs_2nd_pass_total_frames, Log.Type.INFO)
					fs_stable_frames = 0
					map_loading_state = MapLoadingState.READY

		# failsafe
		if fs_1st_pass_total_frames + fs_2nd_pass_total_frames >= fs_maximum_total_frames:
			push_warning("Map loading Flicker Suppression exceeded frame limit without satisfying requirements!")
			map_loading_state = MapLoadingState.READY

		if debug_map_loading:
			Log.log("Map initialization: fs_maximum_vp_metrics_mean = [b]%01.2f[/b]; vp_mean_ = [b]%01.2f[/b]; vp_mean_AVERAGE = [b]%01.2f[/b] vp_stable_frames = [b]%d[/b]" % [
				fs_maximum_vp_metrics_mean,
				vp_metrics.mean,
				fs_average_vp_metrics_mean,
				fs_stable_frames,
				], Log.Type.INFO)
