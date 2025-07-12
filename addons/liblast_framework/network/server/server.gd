class_name Server extends GamePeer

var server_name: String = "Default Liblast Framework Server"

func _init(port, game_config: GameConfig, server_name: String, role: Role):
	self.port = port
	self.game_config = game_config
	is_server = true
	self.server_name = server_name
	self.role = role

	super()


func _ready() -> void:
	_create_server()


func _create_server(network_peer := ENetMultiplayerPeer.new()):
	peer = network_peer
	custom_multiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(custom_multiplayer, get_path())
	multiplayer.auth_callback = _auth_callback
	multiplayer.server_relay = false # we don't want the server to mindlessly repeat everything it knows to all peers
	multiplayer.peer_connected.connect(_on_client_connected)
	multiplayer.peer_disconnected.connect(_on_client_disconnected)
	multiplayer.peer_authenticating.connect(_on_client_authenticating)
	multiplayer.peer_authentication_failed.connect(_on_client_auth_failed)
	peer.create_server(port)
	multiplayer.multiplayer_peer = peer # custom high-level multiplayer

	Logger.log("Server created", Logger.MessageType.SUCCESS)
	if is_instance_valid(game_config):
		_spawn_server_game()
	else:
		push_warning("No valid game config provided. Cannot spawn game_state. Unless this is a test, this is incorrect behavior.")
	Logger.log("Spawned Game", Logger.MessageType.SUCCESS)
	#print("OK")


func _destroy_server():
	peer.host.refuse_new_connections(true)
	for client in peer.host.get_peers():
		client.peer_disconnect_later()
	peer.poll()
	peer.host.flush()
	peer.host.destroy()
	services.Commands.current_game = null
	queue_free()


func _spawn_server_game() -> void:
	game = Game.new(game_config, role)
	game.name = "Game"
	services.Commands.current_game = game
	game.game_config = game_config
	game.game_ready.connect(func(): game_ready = true)
	self.add_child(game)
	game.load_and_spawn_map()
	await game.game_ready

	# ensure random seed is unique (will have impact on the character spawns)
	randomize()

	if role != GamePeer.Role.DEDICATED_SERVER:
		spawn_client_character()


## peers use this to request joing the game
@rpc("any_peer", "reliable", "call_remote")
func spawn_client_character() -> void:
	if not multiplayer.is_server():
		return

	if not is_instance_valid(game.map):
		await game.game_ready

	var data = {
		"owner_pid" = multiplayer.get_remote_sender_id(),
		"spawn_transform" = game.map.get_spawn_transform(),
	}
	game.spawn_character(data)


## Simplest possible remote function.
@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == 1:
		print("Sending a message to peers: ", message)
	else:
		print("Recieved a message from a peer: ", message)


## SERVER SENDS AUTH QUERY
func _on_client_authenticating(client_id: int):
	Logger.log(["Client %d authenticating!" % [client_id]], Logger.MessageType.QUESTION)

	var dict : Dictionary = {
		'protocol' = PROTOCOL_NAME,
		'protocol_version' = PROTOCOL_VERSION,
		'server_name' = server_name,
		'host_token' = "bruh im legit",
		}

	var buf: PackedByteArray = var_to_bytes(dict)

	#buf = buf.compress() # Pointless, but... fun?

	multiplayer.send_auth(client_id, buf)


func _on_client_connected(client_id: int):
	Logger.log(["Client %d connected!" % [client_id]], Logger.MessageType.INFO)
	send_message.rpc_id(client_id, "Welcome! Your client ID is " + str(client_id))
	if is_instance_valid(game_config):
		# This is where the server tells the newly joined peer what the map is etc
		update_game_config.rpc_id(client_id, inst_to_dict(game_config))
	else:
		push_warning("Server spawned with no game_config. Skipping update to clients")


func _on_client_auth_failed(client_id: int):
	Logger.log(["Client %d auth failed!" % [client_id]], Logger.MessageType.ERROR)


## Server uses this to update clients
@rpc("authority", "reliable", "call_remote")
func update_game_config(update: Dictionary):
	pass # on servers this is a placeholder


func _on_client_disconnected(client_id: int):
	Logger.log(["Client %d disconnected!" % [client_id]], Logger.MessageType.INFO)
	game.destroy_character(client_id)


## CIENT's REPLY RECIEVED
func _auth_callback(client_id: int, buf: PackedByteArray):
	var dict: Dictionary = bytes_to_var(buf)
	Logger.log(["_auth_callback recieved data ", str(dict), "from PID", client_id, "or", multiplayer.get_remote_sender_id()], Logger.MessageType.QUESTION)
	if multiplayer is SceneMultiplayer:
		if dict.client_token != "me2":
			Logger.log(["Client untrustworthy"], Logger.MessageType.ERROR)
			peer.disconnect_peer(client_id)
			return
		Logger.log(["Client ", dict.client_name, "authenticated"], Logger.MessageType.SUCCESS)
		multiplayer.complete_auth(client_id)
