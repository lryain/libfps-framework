extends Node
class_name GamePeer

enum Role {INVALID, SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

const DEFAULT_PORT = 31191 # unfa's YT channel subscribtions as of 2025-07-09 when I'm writing this ( -unfa)

const PROTOCOL_NAME = "liblast"
const PROTOCOL_VERSION: int = 0

var services : Dictionary

var role: Role

var is_server: bool

var port: int
var game_config: GameConfig
var game: Game

var custom_multiplayer: MultiplayerAPI
var peer: ENetMultiplayerPeer
var game_ready := false

var local_player_name: String
var local_character: Character

var shared_time: Node

func _init() -> void:
	shared_time = preload("res://addons/liblast_framework/network/shared_time.tscn").instantiate()
	add_child(shared_time)
