## Spawns and manages a Game, state and networking

extends Node
class_name GamePeer

## GamePeer Multiplayer Role
enum Role {
	NONE,
	SINGLE,
	CLIENT,
	SERVER,
	DEDICATED_SERVER,
	}

const DEFAULT_PORT = 31191 # unfa's YT channel subscriptions as of 2025-07-09 when I'm writing this ( -unfa)

const PROTOCOL_NAME = "liblast"
const PROTOCOL_VERSION : int = 0

var services : Dictionary

var role : Role

var is_server : bool

var port : int
var bind_ip : String
var bind_ip_cvr : CVarRef
var game_config : GameConfig
var game : Node3D

var world_state_history : Dictionary[int, Dictionary]

static var entities_by_id : Dictionary[int, Entity]
static var _next_entity_id : int = 0
static var enlist_lock : Semaphore

var custom_multiplayer: MultiplayerAPI
var peer: ENetMultiplayerPeer
var game_ready := false

#var local_player_name: String
var local_character: Character

static var shared_time: Node

static var server_tick : int:
	get:
		return shared_time.server_tick

static var server_tick_msec : int:
	get:
		return shared_time.server_tick_msec


static func enlist_entity(entity : Entity) -> int:
	enlist_lock.wait()
	var id = _next_entity_id
	_next_entity_id += 1
	entities_by_id[id] = entity
	Logger.log("GamePeer: Enlisted Entity #%d, name \"%s\"" % [id, entity.name], Logger.MessageType.INFO)
	enlist_lock.post(1)
	return id


static func delist_entity(entity : Entity):
	pass


static func _static_init() -> void:
	enlist_lock = Semaphore.new()
	enlist_lock.post(1)



func _init() -> void:
	bind_ip_cvr = CVarRef.new("core.net.bind_ip", null, "*")
	bind_ip_cvr.link_property(self, &"bind_ip")

	shared_time = preload("res://addons/liblast_framework/network/shared_time.tscn").instantiate()
	add_child(shared_time)


func get_world_state() -> Dictionary:
	var buf = {}
	buf["tick"] = server_tick
	buf["tick_msec"] = server_tick_msec
	buf["peer_id"] = peer.get_unique_id()
	buf["peer_role"] = role
	buf["entity_states_by_id"] = {}


	for id in entities_by_id.keys():
		buf["entity_states_by_id"][id] = entities_by_id[id].get_state_snapshot()

	return buf


func _spawn_game_scene():
	var game_scene = load("res://addons/liblast_framework/game/game.tscn")
	game = game_scene.instantiate()
	game.shared_time = shared_time
	game.name = "Game"
	services.Commands.current_game = game
	game.game_config = game_config
	game.role = role
	game.game_ready.connect(func(): game_ready = true)
	self.add_child(game)
	game.load_and_spawn_map()
	await game.game_ready


func _physics_process(delta: float) -> void:
	var world_state_snapshot = get_world_state()
	world_state_history[server_tick] = world_state_snapshot
	print(world_state_snapshot)
