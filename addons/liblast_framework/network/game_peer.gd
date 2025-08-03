## Manages network peers, spawnes Game, pulls and pushes state updates to/from it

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

var role : Role ## multiplayer role of this game peer

var is_server : bool

var port : int
var bind_ip : String
var bind_ip_cvr : CVarRef
var game_config : GameConfig
var game : Node3D

var custom_multiplayer: MultiplayerAPI
var peer: ENetMultiplayerPeer
var game_ready := false

static var _shared_time: Node





#static func _static_init() -> void:
	#enlist_lock = Semaphore.new()
	#enlist_lock.post(1)


func _init() -> void:
	bind_ip_cvr = CVarRef.new("core.net.bind_ip", null, "*")
	bind_ip_cvr.link_property(self, &"bind_ip")
	_shared_time = preload("res://addons/liblast_framework/network/shared_time.tscn").instantiate()
	add_child(_shared_time)


func _spawn_game_scene():
	var game_scene = load("res://addons/liblast_framework/game/game.tscn")
	game = game_scene.instantiate()
	game.shared_time = _shared_time
	game.name = "Game"
	services.Commands.current_game = game
	game.game_peer = self
	game.game_config = game_config
	game.role = role
	game.game_ready.connect(func(): game_ready = true)
	self.add_child(game)
	game.load_and_spawn_map()
	await game.game_ready
