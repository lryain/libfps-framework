## Handles map, game state, network
class_name Game # session? game is underneath?
extends Node

var services : Dictionary

enum Role {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

const DEFAULT_PORT = 30012 # unfa subs on YT at 2024-08-25 19:07 CET

var multiplayer_peer : MultiplayerPeer # default should be OfflineMultiplayerPeer
var role : Role

var map_path : String = ""
var map : Map

var game_state : Dictionary
var players : Dictionary

var characters_root : Node


func load_and_spawn_map():
	Logger.log("Loading a map from file %s" % map_path, Logger.MessageType.INFO)
	if map_path.is_empty():
		push_error("load_and_spawn_map() was called but map_path is %s " % [str(map_path)])

	var start_time = Time.get_ticks_msec()
	ResourceLoader.load_threaded_request(map_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	var map_scene = ResourceLoader.load_threaded_get(map_path)

	var end_time = Time.get_ticks_msec()

	var time_elapsed = end_time - start_time

	if map_scene is not PackedScene:
		push_error("Map failed to load from file %s" % map_path)
		return ERR_FILE_NOT_FOUND

	Logger.log("Loaded map from file %s in %0.2f seconds" % [map_path, time_elapsed / 1000.0], Logger.MessageType.SUCCESS)

	map = map_scene.instantiate()
	map.name = "Map"
	add_child(map)


func spawn_character(owner_pid: int = 1) -> Character:
	if not is_node_ready():
		await ready
	var res_path: String = "res://addons/liblast_framework/entity/character/character.tscn"
	ResourceLoader.load_threaded_request(res_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	var char = ResourceLoader.load_threaded_get(res_path).instantiate()
	char.global_transform = map.get_spawn_transform()
	char.services = services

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

	Logger.log("Reason given: %s" % reason, Logger.MessageType.INFO)
	queue_free()


func _init(role: Role, params: Dictionary):
	match role:
		Role.SINGLE:
			multiplayer_peer = OfflineMultiplayerPeer.new()
			map_path = params.map_path
			load_and_spawn_map()
		Role.CLIENT:
			multiplayer_peer = ENetMultiplayerPeer.new()
			multiplayer_peer.create_client(params.server_addr, params.port)
		Role.SERVER:
			multiplayer_peer = ENetMultiplayerPeer.new()
			map_path = params.map_path
			multiplayer_peer.create_server(params.port)
			load_and_spawn_map()
		Role.DEDICATED_SERVER:
			multiplayer_peer = ENetMultiplayerPeer.new()
			map_path = params.map_path
			load_and_spawn_map()
		_:
			assert(false, "Game created with unknown role")


	var characters_root = Node.new()
	characters_root.name = "Characters"
	add_child(characters_root)
