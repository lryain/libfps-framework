## Handles map, game state, network
class_name Game # session? game is underneath?
extends Node

var services : Dictionary

enum Role {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

enum MapLoadingState {
	NONE, # haven't even started
	LOADING, # loading the map data from disk
	SPAWNING, # instantiating the map
	FLICKER_SUPPRESSION_1ST_PASS, # waiting for the ReflectionProbes in the map to bake and stop flashing white
	FLICKER_SUPPRESSION_2ND_PASS, # waiting for the ReflectionProbes in the map to bake and stop flashing white
	READY, # the map is ready
	}

## Track the stage of the map preparation process
var map_loading_state: MapLoadingState = MapLoadingState.NONE

var flicker_suppresion_vp_texture: ViewportTexture
var fs_vp_prev_image: Image
var fs_stable_frames: int = 0
var fs_1st_pass_total_frames: int = 0
var fs_2nd_pass_total_frames: int = 0
var fs_maximum_total_frames: int = 2400 # the flicker suppression may not last longer than this no matter what
var fs_required_stable_frames: int = 200
var fs_2nd_pass_required_stable_frames: int = 200

var fs_maximum_vp_metrics_mean: float = 0.01 # this value needs to slowly creep up if there' no change
var fs_average_vp_metrics_mean: float = 0
var fs_vp_metrics_mean_history: Array [float]
var fs_vp_metrics_mean_history_max_size: int = 100

var time_start_msec: int
var time_ready_msec: int

var debug_map_loading: bool = false

const DEFAULT_PORT = 30012 # unfa subs on YT at 2024-08-25 19:07 CETImage

var multiplayer_peer : MultiplayerPeer # default should be OfflineMultiplayerPeer
var role : Role

var map_path : String = ""
var map : Map

var game_state : Dictionary
var players : Dictionary

var characters_root: Node3D

@onready var loading_screen: Node = preload("res://addons/liblast_framework/gui/loading_screen/loading_screen.tscn").instantiate()

### LIFE CYCLE


func _init(role: Role, params: Dictionary):
	time_start_msec = Time.get_ticks_msec()
	match role:
		Role.SINGLE:
			multiplayer_peer = OfflineMultiplayerPeer.new()
			map_path = params.map_path as String
			load_and_spawn_map()
		Role.CLIENT:
			multiplayer_peer = ENetMultiplayerPeer.new()
			multiplayer_peer.create_client(params.server_addr, params.port)
		Role.SERVER:
			multiplayer_peer = ENetMultiplayerPeer.new()
			map_path = params.map_path  as String
			multiplayer_peer.create_server(params.port)
			load_and_spawn_map()
		Role.DEDICATED_SERVER:
			multiplayer_peer = ENetMultiplayerPeer.new()
			map_path = params.map_path  as String
			load_and_spawn_map()
		_:
			assert(false, "Game created with unknown role")

	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	update_loading_screen()


### METHODS


func spawn_light_checker(parent: Node3D) -> void:
	var light_checker_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/core/debug/light_checker.tscn")
	var light_checker = light_checker_scene.instantiate()
	parent.add_child.call_deferred(light_checker)


func load_and_spawn_map():
	await ready

	if map_path.is_empty():
		push_error("load_and_spawn_map() was called but map_path is %s " % [str(map_path)])


	Logger.log("Loading a map from file %s" % map_path, Logger.MessageType.INFO)

	add_child(loading_screen)

	if not loading_screen.is_node_ready():
		await loading_screen.ready

	var start_time = Time.get_ticks_msec()

	# wait until we're part of the scene tree
	#await loading_screen.ready

	map_loading_state = MapLoadingState.LOADING
	loading_screen.increment_loading_stage()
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

	Logger.log("Loaded map from file %s in %0.2f seconds" % [map_path, time_elapsed / 1000.0], Logger.MessageType.INFO)

	map = map_scene.instantiate()
	map.name = "Map"
	get_tree().paused = true

	map_loading_state = MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS
	loading_screen.increment_loading_stage()
	if not loading_screen.is_node_ready():
		await loading_screen.ready
	loading_screen.subviewport.add_child(map)

	flicker_suppresion_vp_texture = loading_screen.subviewport.get_texture()

	fs_1st_pass_total_frames = 0

	while map_loading_state != MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS:
		await get_tree().process_frame
		fs_1st_pass_total_frames += 1

	loading_screen.increment_loading_stage()

	loading_screen.subviewport.remove_child(map)
	loading_screen.subviewport.get_parent().hide()
	add_child(map)

	flicker_suppresion_vp_texture = get_viewport().get_texture()

	fs_2nd_pass_total_frames = 0

	while map_loading_state != MapLoadingState.READY:
		await get_tree().process_frame
		fs_2nd_pass_total_frames += 1

	loading_screen.increment_loading_stage()
	loading_screen.progress = -1

	characters_root = Node3D.new()
	characters_root.name = "Characters"
	self.add_child(characters_root)

	spawn_light_checker(map)

	while not is_instance_valid(characters_root):
		await get_tree().process_frame

	while not characters_root.is_node_ready():
		await get_tree().process_frame

	#await get_tree().process_frame

	get_tree().paused = false
	map_loading_state = MapLoadingState.READY
	loading_screen.queue_free()

	time_ready_msec = Time.get_ticks_msec()

	Logger.log("Total map preparation time: %0.3f seconds" % [
		(time_ready_msec - time_start_msec) / 1000.0
		], Logger.MessageType.SUCCESS)

	var character = await spawn_character()
	Logger.log("Map: spawned player character: %s" % str(character), Logger.MessageType.INFO)


func update_loading_screen() -> void:
	if map_loading_state == MapLoadingState.LOADING:
		var progress: Array
		ResourceLoader.load_threaded_get_status(map_path, progress)
		loading_screen.progress = progress[0]
		#print("Map loading progress: ", progress)
	elif map_loading_state in [
		MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS,
		MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS
		]:
		if map_loading_state == MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS and not loading_screen.subviewport:
			Logger.log("Subviewport unavailable", Logger.MessageType.ERROR)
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
			fs_maximum_vp_metrics_mean = move_toward(fs_maximum_vp_metrics_mean, fs_average_vp_metrics_mean, 0.001)


		if vp_metrics.mean < fs_maximum_vp_metrics_mean:
			fs_stable_frames += 1
		else:
			fs_stable_frames = 0

		match map_loading_state:
			MapLoadingState.FLICKER_SUPPRESSION_1ST_PASS:
				if fs_stable_frames >= fs_required_stable_frames:
					Logger.log("Map loading Flicker Suppression 1st Pass finished in %d frames" % fs_1st_pass_total_frames, Logger.MessageType.INFO)
					fs_stable_frames = 0
					fs_maximum_vp_metrics_mean = 0.01
					fs_vp_metrics_mean_history.clear()
					map_loading_state = MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS
			MapLoadingState.FLICKER_SUPPRESSION_2ND_PASS:
				if fs_stable_frames >= fs_2nd_pass_required_stable_frames:
					Logger.log("Map loading Flicker Suppression 2nd Pass finished in %d frames" % fs_2nd_pass_total_frames, Logger.MessageType.INFO)
					fs_stable_frames = 0
					map_loading_state = MapLoadingState.READY

		# failsafe
		if fs_1st_pass_total_frames + fs_2nd_pass_total_frames >= fs_maximum_total_frames:
			push_warning("Map loading Flicker Suppression exceeded frame limit without satisfying requirements!")
			map_loading_state = MapLoadingState.READY

		if debug_map_loading:
			Logger.log("Map initialization: fs_maximum_vp_metrics_mean = [b]%01.2f[/b]; vp_mean_ = [b]%01.2f[/b]; vp_mean_AVERAGE = [b]%01.2f[/b] vp_stable_frames = [b]%d[/b]" % [
				fs_maximum_vp_metrics_mean,
				vp_metrics.mean,
				fs_average_vp_metrics_mean,
				fs_stable_frames,
				], Logger.MessageType.INFO)


func spawn_character(owner_pid: int = 1) -> Character:
	if not is_node_ready():
		await ready
	var res_path: String = "res://addons/liblast_framework/entity/character/character.tscn"
	ResourceLoader.load_threaded_request(res_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	var char = ResourceLoader.load_threaded_get(res_path).instantiate()
	characters_root.add_child(char)
	await char.ready
	char.global_transform = map.get_spawn_transform()
	#char.services = services
	return char


func leave(reason: String):
	match role:
		Role.SINGLE: # TODO
			Logger.log("Stopping single-player game", Logger.MessageType.INFO)
		Role.CLIENT: # TODO
			Logger.log("Disconnecting from server", Logger.MessageType.INFO)
		Role.SERVER: # TODO
			Logger.log("Disconnecting all clients and stopping server", Logger.MessageType.INFO)
		Role.DEDICATED_SERVER: # TODO
			Logger.log("Disconnecting all clients and stopping dedicated server", Logger.MessageType.INFO)

	if not reason.is_empty():
		Logger.log("Reason given: %s" % reason, Logger.MessageType.INFO)
	queue_free()
