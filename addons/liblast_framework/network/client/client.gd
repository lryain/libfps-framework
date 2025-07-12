class_name Client extends GamePeer

@export var host_address: String = "localhost"
@export var client_name: String = "default"

signal _game_config_updated

# lower FPS to save resources when a game client is not actively viewed
#func _notification(what: int) -> void:
	#return
	## only if the client is active. Don't want to affect a server
	#if not is_instance_valid(game_state):
		#return
#
	#match what:
		#NOTIFICATION_APPLICATION_FOCUS_OUT:
			#Engine.max_fps  = 30
		#NOTIFICATION_APPLICATION_FOCUS_IN:
			#Engine.max_fps  = 60


func _init(host_address: String, port: int):
	self.host_address = host_address
	self.port = port

	super()


func _ready() -> void:
	_connect_to_server()


func _spawn_client_game() -> void:
	game = Game.new(game_config, role)
	game.name = "Game"
	services.Commands.current_game = game
	#game.game_config = game_config
	game.game_ready.connect(func(): game_ready = true)
	self.add_child(game)
	game.load_and_spawn_map()
	await game.game_ready

	spawn_client_character.rpc_id(1)


func on_connected():
	Logger.log("Connected to server!", Logger.MessageType.SUCCESS)
	print("Spawning GameState... ")
	if not game_config:
		await _game_config_updated
	_spawn_client_game()
	print("OK")
	#DisplayServer.window_set_title("CLIENT ID " + str(multiplayer.get_unique_id()))


func on_connection_failed():
	Logger.log("Connection to server failed", Logger.MessageType.ERROR)


func on_server_disconnected():
	Logger.log("Disconnected from server!", Logger.MessageType.INFO)


@rpc("any_peer", "reliable", "call_local")
func send_message(message):
	if multiplayer.get_remote_sender_id() == multiplayer.get_unique_id():
		Logger.log("Sending a message to peers: " + str(message))
	elif multiplayer.get_remote_sender_id() == 1:
		Logger.log("Message from the server: " + str(message))
	else:
		Logger.log("Message from a peer: " + str(message))
		#create_tween().tween_interval(1)\
		#.finished.connect(func(): send_message.rpc("I got your message, what's up"))


@rpc("authority", "reliable", "call_remote")
func update_game_config(update: Dictionary):
	Logger.log("Recieved server's game config update", Logger.MessageType.SUCCESS)
	game_config = dict_to_inst(update)
	_game_config_updated.emit()


## peers use this to request joing the game
@rpc("any_peer", "reliable", "call_local")
func spawn_client_character() -> void:
	Logger.log("Client %d requests spawning a character" % [multiplayer.get_unique_id()], Logger.MessageType.INFO)


## CLIENT GETS SERVER's QUERY and SENDS REPLY
func _auth_callback(client_id: int, buf : PackedByteArray):
	var dict:Dictionary = bytes_to_var(buf)
	Logger.log(["_auth_callback recieved data ", str(dict), "from PID", client_id, "or", multiplayer.get_remote_sender_id()], Logger.MessageType.QUESTION)

	if dict.protocol != 'liblast':
		Logger.log(["Server protocol mismatch"], Logger.MessageType.ERROR)
		peer.disconnect_peer(1)

	if dict.protocol_version > PROTOCOL_VERSION:
		Logger.log(["Server protocol version too new"], Logger.MessageType.ERROR)
		peer.disconnect_peer(1)

	if dict.protocol_version < PROTOCOL_VERSION:
		Logger.log(["Server protocol version too old"], Logger.MessageType.ERROR)
		peer.disconnect_peer(1)

	if dict.host_token != 'bruh im legit':
		Logger.log(["Server SUS"], Logger.MessageType.PANIC)
		peer.disconnect_peer(1)

	dict = {
		'client_token' : "me2",
		'client_name' : client_name,
	}

	buf = var_to_bytes(dict)
	multiplayer.send_auth(1, buf)
	multiplayer.complete_auth(1)


func _connect_to_server(network_peer := ENetMultiplayerPeer.new()):
	# creating network client
	self.peer = network_peer
	custom_multiplayer = SceneMultiplayer.new()
	get_tree().set_multiplayer(custom_multiplayer, get_path())
	multiplayer.server_relay = false
	multiplayer.connected_to_server.connect(on_connected)
	multiplayer.connection_failed.connect(on_connection_failed)
	multiplayer.server_disconnected.connect(on_server_disconnected)
	multiplayer.auth_callback = _auth_callback
	var err = peer.create_client(host_address, port)
	multiplayer.multiplayer_peer = peer # custom high-level multiplayer
	if err != OK:
		push_error("Failed to create network client: ", error_string(err))
		return
	Logger.log("Created client!", Logger.MessageType.SUCCESS)
