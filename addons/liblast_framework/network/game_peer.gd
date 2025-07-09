extends Node
class_name GamePeer

enum Role {SINGLE, CLIENT, SERVER, DEDICATED_SERVER}

const DEFAULT_PORT = 31191 # unfa's YT channel subscribtions as of 2025-07-09 when I'm writing this ( -unfa)

const PROTOCOL_NAME = "liblast"
const PROTOCOL_VERSION : int = 0

var services : Dictionary

var role: Role

var is_server: bool

var port: int
var game_config: GameConfig
var game: Game

var custom_multiplayer: MultiplayerAPI
var peer: ENetMultiplayerPeer
var game_ready := false



## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
