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
var game : Game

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
	get_tree().paused = true
	if CVars.get_cvar_from_path("runtime.game.is_active").value:
		Log.log("GamePeer: attempting to spawn a game while another one is active. Aborting!", Log.Type.PANIC)
		queue_free()
		return

	CVars.get_cvar_from_path("runtime.game.is_active").value = true
	CVars.get_cvar_from_path("runtime.game.node_path").value = get_path()
	CVars.get_cvar_from_path("runtime.game.map_path").value = game_config.map_path
	CVars.get_cvar_from_path("runtime.game.is_server").value = is_server
	var game_scene = load("res://addons/liblast_framework/game/game.tscn")
	game = game_scene.instantiate()
	game.shared_time = _shared_time
	game.name = "Game"
	game.game_peer = self
	game.game_config = game_config
	game.role = role
	game.game_ready.connect(func(): game_ready = true)
	self.add_child(game)
	game.load_and_spawn_map()
	await game.game_ready


## Stop the game in progress
func leave(reason: String):

	if not game_ready:
		push_error("GamePeer: cannot leave a game while it's loading! Try again later!")
		return false

	## HACK - this is just temporary for debugging game world state history
	#if RECORD_GAME_STATE_HISTORY:
		#var file = FileAccess.open("res://game.rec", FileAccess.WRITE)
#
		#if multiplayer.is_server():
			#for tick in world_state_history.keys():
				#file.store_buffer(var_to_bytes(world_state_history[tick]))
			#file.close()

	match role:
		GamePeer.Role.SINGLE: # TODO
			Log.log("Stopping single-player game", Log.Type.INFO)
		GamePeer.Role.CLIENT: # TODO
			Log.log("Disconnecting from server", Log.Type.INFO)
		GamePeer.Role.SERVER: # TODO
			Log.log("Disconnecting all clients and stopping server", Log.Type.INFO)
		GamePeer.Role.DEDICATED_SERVER: # TODO
			Log.log("Disconnecting all clients and stopping dedicated server", Log.Type.INFO)

	if not reason.is_empty():
		Log.log("Reason given: %s" % reason, Log.Type.INFO)

	# tell the Framework that the game is over
	CVars.get_cvar_from_path("runtime.game.is_active").value = false
	CVars.get_cvar_from_path("runtime.game.node_path").value = null


	game.map.queue_free()
	game.queue_free()
	queue_free()
