## Handles map, game state, network
class_name Game # session? game is underneath?
extends Node

signal game_ready

#var services : Dictionary
#
#enum Role {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}
var role: GamePeer.Role

#var is_server: bool

var time_start_msec: int
var time_ready_msec: int

#const DEFAULT_PORT = 30012 # unfa subs on YT at 2024-08-25 19:07 CET

#var multiplayer_peer: MultiplayerPeer # default should be OfflineMultiplayerPeer

#var map_path: String = ""
var map: Map

var game_config: GameConfig
var game_state: Dictionary
var players: Dictionary

var characters_root: Node3D
var character_spawner: MultiplayerSpawner


var character_res_path: String = "res://addons/liblast_framework/entity/character/character.tscn"

### LIFE CYCLE


func _init(game_config: GameConfig, role: GamePeer.Role):
	self.game_config = game_config
	self.role = role


#func _init(_role: Role, game_config: GameConfig):
	#self.game_config = game_config
	#role = _role
	#time_start_msec = Time.get_ticks_msec()
	#match _role:
		#Role.SINGLE:
			#is_server = true
			#multiplayer_peer = OfflineMultiplayerPeer.new()
			#assert(params.map_path is String, "Can't start a Single game: no map path provided")
			#map_path = params.map_path as String
			#load_and_spawn_map()
		#Role.CLIENT:
			#is_server = false
			#multiplayer_peer = ENetMultiplayerPeer.new()
			#multiplayer_peer.create_client(params.server_addr, params.port)
		#Role.SERVER:
			#is_server = true
			#multiplayer_peer = ENetMultiplayerPeer.new()
			#assert(params.map_path is String, "Can't start a game Server: no map path provided")
			#map_path = params.map_path  as String
			#multiplayer_peer.create_server(params.port)
			#load_and_spawn_map()
		#Role.DEDICATED_SERVER:
			#is_server = true
			#multiplayer_peer = ENetMultiplayerPeer.new()
			#assert(params.map_path is String, "Can't start a dedicated game Server: no map path provided")
			#map_path = params.map_path  as String
			#load_and_spawn_map()
		#_:
			#assert(false, "Game created with unknown role")
#
	#process_mode = Node.PROCESS_MODE_ALWAYS


### METHODS

func spawn_light_checker(parent: Node3D) -> void:
	var light_checker_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/core/debug/light_checker.tscn")
	var light_checker = light_checker_scene.instantiate()
	parent.add_child.call_deferred(light_checker)


func load_and_spawn_map():
	Logger.log("Game: load_and_spawn_map ", Logger.MessageType.INFO)
	var map_loader_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/map/map_loader.tscn")
	var map_loader = map_loader_scene.instantiate()
	map_loader.role = role
	add_child(map_loader)
	#ScreenFade.set_color(Color.BLACK)
	if not map_loader.is_node_ready():
		await map_loader.ready
	map_loader.start(game_config.map_path)
	map = await map_loader.finished

	map.reparent(self)
	map_loader.queue_free()

	await prepare_characters_root()

	game_ready.emit()
	#var character = await spawn_character()
	#Logger.log("Game: spawned player character: %s" % str(character), Logger.MessageType.INFO)


func prepare_characters_root():
	characters_root = Node3D.new()
	self.add_child(characters_root)
	characters_root.name = "Characters"
	characters_root.process_mode = Node.PROCESS_MODE_ALWAYS

	character_spawner = MultiplayerSpawner.new()
	self.add_child(character_spawner)
	character_spawner.name = "CharacterSpawner"
	character_spawner.add_spawnable_scene(character_res_path)
	character_spawner.set_multiplayer_authority(1)
	character_spawner.spawn_path = characters_root.get_path()
	character_spawner.spawn_limit = game_config.player_limit
	character_spawner.spawn_function = _spawn_character
	character_spawner.process_mode = Node.PROCESS_MODE_ALWAYS

#
	#spawn_light_checker(map)
#
	while not is_instance_valid(characters_root):
		await get_tree().process_frame
#
	while not characters_root.is_node_ready():
		await get_tree().process_frame


#@rpc("authority", "call_remote", "reliable")
func spawn_character(data: Dictionary):
	character_spawner.spawn(data)
	#Logger.log("_spawn_character called with data: " + var_to_str(data) + " on peer %d" % multiplayer.get_unique_id(), Logger.MessageType.INFO)
	#ResourceLoader.load_threaded_request(character_res_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	#var char_scene = ResourceLoader.load_threaded_get(character_res_path)
	#var char = char_scene.instantiate()
	#char.name = str(data.owner_pid)
	#char.set_multiplayer_authority(data.owner_pid)
	#char.global_transform = data.spawn_transform
	#char.set_current(multiplayer.get_unique_id() == data.owner_pid)
	#characters_root.add_child(char)


func _spawn_character(data: Dictionary) -> Node:
	Logger.log("_spawn_character called with data: " + var_to_str(data) + " on peer %d" % multiplayer.get_unique_id(), Logger.MessageType.INFO)
	ResourceLoader.load_threaded_request(character_res_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	var char_scene = ResourceLoader.load_threaded_get(character_res_path)
	var char = char_scene.instantiate()
	char.name = str(data.owner_pid)
	char.set_multiplayer_authority(data.owner_pid)
	char.global_transform = data.spawn_transform
	char.set_current(multiplayer.get_unique_id() == data.owner_pid)
	return char


func destroy_character(owner_pid: int):
	var char = characters_root.get_node_or_null(str(owner_pid))
	if char is not Character:
		return
	char.queue_free()


func leave(reason: String):
	match role:
		GamePeer.Role.SINGLE: # TODO
			Logger.log("Stopping single-player game", Logger.MessageType.INFO)
		GamePeer.Role.CLIENT: # TODO
			Logger.log("Disconnecting from server", Logger.MessageType.INFO)
		GamePeer.Role.SERVER: # TODO
			Logger.log("Disconnecting all clients and stopping server", Logger.MessageType.INFO)
		GamePeer.Role.DEDICATED_SERVER: # TODO
			Logger.log("Disconnecting all clients and stopping dedicated server", Logger.MessageType.INFO)

	if not reason.is_empty():
		Logger.log("Reason given: %s" % reason, Logger.MessageType.INFO)
	queue_free()
