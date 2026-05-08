## Handles map, game state
class_name Game
extends Node

signal game_ready

var role: GamePeer.Role
var map: Map

@onready var current_focus := CVarRef.new("runtime.focus.current", null, Focus.Target.NONE)

var game_peer: GamePeer
var game_config: GameConfig
var local_character: Character

var game_state: GameState
var world_state: Dictionary[int, Entity.State.Snapshot] # a.k.a entity_state_snapshots_by_id

static var hud: HUD

### SHARED TIME
static var shared_time: SharedTime
static var server_tick: int:
	get:
		return shared_time.server_tick
static var server_time_msec: int:
	get:
		return shared_time.server_time_msec

static var _entities_by_id: Dictionary[int, Entity]
static var _next_entity_id: int = 0
#static var enlist_lock : Semaphore

@export var characters_root: Node3D
@export var character_spawner: MultiplayerSpawner
@export var map_loader: MapLoader

var character_res_path: String = "res://addons/liblast_framework/entity/character_legacy/character.tscn"


@onready var debug := CVarRef.new("debug.game_state.enabled", null, false).with_setter(_set_debug)
@onready var debug_update_freq := CVarRef.new("debug.game_state.frequency", null, 1)
@onready var debug_record := CVarRef.new("debug.game_state.record", null, false).with_setter(_set_debug_record)

var debug_record_file: FileAccess
var debug_record_thread: Thread


func _set_debug(value: bool):
	$Debug.visible = value


## Handle user focus changes. Grab or release mouse, pause game and show pause label if applicable
func _on_current_focus_changed(new_focus_target: Focus.Target) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if new_focus_target == Focus.Target.GAME else Input.MouseMode.MOUSE_MODE_VISIBLE
	%Crosshair.visible = new_focus_target == Focus.Target.GAME

	# if this is a single-player game switching focus away from game pauses it
	if role == GamePeer.Role.SINGLE:
		%PausedLabel.visible = new_focus_target != Focus.Target.GAME
		get_tree().paused = new_focus_target != Focus.Target.GAME
	else:
		%PausedLabel.visible = false


	if local_character:
		local_character.set_process_input(new_focus_target == Focus.Target.GAME)


## Add an entity instance to the game
static func enlist_entity(entity: Entity) -> int:
	#enlist_lock.wait()
	var id = _next_entity_id
	_next_entity_id += 1
	_entities_by_id[id] = entity
	entity.id = id
	Log.log("Game: Enlisted Entity #%d\t name\t \"%s\" type \t%s" % [id, entity.name, entity.get_class()], Log.Type.INFO)
	#enlist_lock.post(1)
	return id


## Remove an entity instance from the game
static func delist_entity(entity: Entity):
	Log.log("Game: Delisting entity %s (ID %d)" % [entity, entity.id], Log.Type.SUCCESS)
	_entities_by_id.erase(entity.id)
	entity.queue_free()


static func delist_entity_by_id(entity_id: int):
	Log.log("Game: Delisting entity by ID %d" % [entity_id], Log.Type.SUCCESS)
	_entities_by_id[entity_id].queue_free()
	_entities_by_id.erase(entity_id)

## Add a game event to the queue. This is an endpoint for affectign anything in the game world. Entities are not allowed to modify game state directly.
func queue_event(event: GameEvent):
	pass


#region LIFECYCLE


func _process(delta: float) -> void:
	# trigger processing of the presentation and interpolation on all entities (if the game is running)
	if not get_tree().paused:
		_process_frame(delta, server_tick, server_time_msec)

	# is debugging active?
	if not debug.value:
		$Debug.hide()
		return

	# frequency of updating in Hertz.
	if Game.server_tick % (60 / debug_update_freq.value) != 0:
		return

	# nothing to do here
	if world_state.is_empty():
		return

	$Debug.show()
	$Debug.clear()
	$Debug.push_mono()

	# print out entity states (only entities marked withg debug flag)
	for entity_id in world_state.keys():
		if _entities_by_id[entity_id].debug:
			$Debug.append_text("[b]ENTITY #%d (%s - \"%s\"):[/b]\n" % [\
					entity_id,
					_entities_by_id[entity_id].get_script().get_global_name(),
					_entities_by_id[entity_id].name,
					])
			if not world_state[entity_id]:
				push_warning("Game: trying to print debug state of entityID %d \"%s\" but the state is %s" % [\
						entity_id,\
						_entities_by_id[entity_id].name,\
						var_to_str(world_state[entity_id]),\
						])
				$Debug.append_text("[b][color=ff8888]invalid[/color][/b]\n")
			else:
				for attribute_id in range(world_state[entity_id].attributes.size()):
					#if bytes_to_var(world_state[entity_id].attributes[attribute_id]) == null:
						#pass
					#else:
					var attribute_name = _entities_by_id[entity_id].state.attributes[attribute_id].name
					var attribute_linked_property = _entities_by_id[entity_id].state.attributes[attribute_id].linked_property
					var attribute_value = bytes_to_var(world_state[entity_id].attributes[attribute_id])
					$Debug.append_text("[b]#%d[/b] [color=#aaffaa]\"%s\"[/color] [i]([color=#ffddaa]%s[/color])[/i] = [b]%s[/b]\n" % [
						attribute_id,
						str(attribute_name),
						str(attribute_linked_property),
						var_to_str(attribute_value),
						])
					#$Debug.newline()

	if is_multiplayer_authority():
		# estimate how much network traffic or disk IO would be needed to stream full world state as is
		var world_state_buf := var_to_bytes(world_state).compress(FileAccess.CompressionMode.COMPRESSION_ZSTD)
		$Debug.newline()
		$Debug.append_text("[b]BANDWIDTH[/b]. compressed world state is approx. %.3f Kbit / second " % [((world_state_buf.size() * 8) / 1000.0) * 60.0])

		# if user requested we record the game state over time and the file we're supposed to write to is open
		if debug_record.value and debug_record_file:
			# indicate what's going on on screen
			$Debug.newline()
			$Debug.append_text("[b]RECORDING[/b] game state to file: %s " % [debug_record_file.get_path()])

			# ensure the thread that writes to file is done before we dispatch anotehr job for it
			if debug_record_thread.is_started():
				debug_record_thread.wait_to_finish()
			# dispatch a thread that will parse the world state and write to log file.
			debug_record_thread.start(_write_to_debug_record_file.bindv([server_tick, server_time_msec, world_state]), Thread.PRIORITY_LOW)


func _physics_process(delta: float) -> void:
	if not game_peer.game_ready and not get_tree().paused:
		push_warning("Not paused and Game is processing but GamePeer says it's not ready!")
		return

	# don't process when the game is paused - this includes what happens behind the loading screen, affects flicker suppression etc.
	if get_tree().paused:
		return

	# trigger processing of the game state in all entities
	_process_tick(delta, server_tick, server_time_msec)

#endregion

## Takes current time and woirld state, processes that and writes a new record to file
## This is supposed to run in a separate thread, as to not impact the game's framerate
func _write_to_debug_record_file(tick, time, world_state):
	var _world_state: Dictionary

	for eid in world_state.keys():
		var _entity_state: Dictionary
		if world_state[eid] is Entity.State:
			for aid in world_state[eid].attributes.keys():
				_entity_state[aid] = var_to_str(bytes_to_var(world_state[eid].attributes[aid]))
			_world_state[eid] = _entity_state
		else:
			_world_state[eid] = "<invalid>"

	var buf = var_to_str({
				"server_tick" : tick,
				"server_time_msec" : time,
				"world_state" : _world_state})
	debug_record_file.store_line("\nTICK BOUNDARY ------------------------------------------------------------------")
	debug_record_file.store_string(buf)
	return



func _set_debug_record(value: bool):
	if value:
		var filename = "user://logs/gamestate_%s.txt" % Time.get_datetime_string_from_system().replace(" ", "_")
		debug_record_file = FileAccess.open(filename, FileAccess.WRITE)
		if debug_record_file.get_error() == 0:
			Log.log("GameState: initialized recording game state to file \"%s\"" % filename, Log.Type.INFO)
			debug_record_thread = Thread.new()
		else:
			Log.log("GameState: failed initializing game state record file \"%s\", error: %s" %\
			[filename, error_string(debug_record_file.get_error()) ], Log.Type.PANIC)
			debug_record.value = false
	else:
		if debug_record_file:
			if debug_record_file.is_open():
				debug_record_file.close()
				Log.log("GameState: finished recording game state to file \"%s\"" % debug_record_file.get_path(), Log.Type.INFO)
			else:
				pass
		else:
			pass



@rpc("authority", "unreliable", "call_remote")
func _set_world_state(buf: PackedByteArray):
	if not multiplayer.get_remote_sender_id() == 1:
		return
	world_state = bytes_to_var(buf)
	#game_state_journal.append(bytes_to_var(buf))
	#current_snapshot_idx += 1
	#assert(current_snapshot_idx == game_state_journal.size() - 1, "Game: CurrentSnapshotIdx (%d) is not in sync with GameStateJournal size (%d)!" % [current_snapshot_idx, game_state_journal.size()])

	# propagate new entity state snapshots
	for entity_id in _entities_by_id.keys():
		var entity_state_snapshot = world_state[entity_id]
		_entities_by_id[entity_id].apply_snapshot(entity_state_snapshot)


## PROCESS TICK executes game logic on all entities in the game synchronized with the server tick rate
func _process_tick(delta:float, tick:int, time_msec: int):
	if not multiplayer.is_server():
		# clients don't process anything (yet)
		return

	#game_state_snapshot = GameStateSnapshot.new(self)
	#game_state_snapshot.elapsed_time_msec = time_msec

	for entity_id in _entities_by_id.keys():
		if _entities_by_id[entity_id].state is Entity.State:
			_entities_by_id[entity_id].state.update_attributes()
		else:
			continue # state is null of invalid, skip it
			#push_warning("Game: failed to process Entity ID %d \"%s\" - state is %s" % [entity_id, _entities_by_id[entity_id].name, var_to_str(_entities_by_id[entity_id].state)])
		# first process all components
		for component_id in _entities_by_id[entity_id]._components_by_id.keys():
			var component = _entities_by_id[entity_id]._components_by_id[component_id]
			if is_instance_valid(component):
				component._process_tick(delta, tick, time_msec)
			else:
				Log.log("Game: attempting to process tick on invalid entity (ID %d) component (ID %d): %s. ERASING!" % [entity_id, component_id, str(component)], Log.Type.PANIC)
				_entities_by_id[entity_id]._components_by_id.erase(component_id)
		# then process host entity
		_entities_by_id[entity_id]._process_tick(delta, tick, time_msec)
		var previous_tick_snapshot: Entity.State.Snapshot
		if world_state.keys().has(entity_id):
			previous_tick_snapshot = world_state[entity_id]
		else:
			previous_tick_snapshot = _entities_by_id[entity_id].create_snapshot()
		var next_tick_snapshot = _entities_by_id[entity_id].create_snapshot()
		world_state[entity_id] = next_tick_snapshot

		_entities_by_id[entity_id].state_previous = previous_tick_snapshot
		_entities_by_id[entity_id].state_next = next_tick_snapshot


	if multiplayer.is_server():
		_set_world_state.rpc(var_to_bytes(world_state))


## PROCESS FRAME interpolates between previous and current tick to provide a smooth representation of the game events to the player
## whatever happens therte has no bearing on the game state and is purely for thbe sake of presentation.
## _process_frame will NOT be called on a dedicated server to save on processing
func _process_frame(delta:float, tick:int, time_msec: int):
	for entity_id in _entities_by_id.keys():
		_entities_by_id[entity_id]._process_frame(delta, tick, time_msec)
		# first process all components
		for component_id in _entities_by_id[entity_id]._components_by_id.keys():
			var component = _entities_by_id[entity_id]._components_by_id[component_id]
			if is_instance_valid(component):
				component._process_frame(delta, tick, time_msec)
			else:
				Log.log("Game: attempting to process frame on invalid entity (ID %d) component (ID %d): %s. ERASING!" % [entity_id, component_id, str(component)], Log.Type.PANIC)
				_entities_by_id[entity_id]._components_by_id.erase(component_id)
		# then process host entity
		_entities_by_id[entity_id]._process_frame(delta, tick, time_msec)

		_entities_by_id[entity_id]._interpolate_state(Engine.get_physics_interpolation_fraction())

		# after entity processed, let's check if it's state changed and pull that into the world state snapshot
		#world_state[entity_id] = _entities_by_id[entity_id].create_snapshot()

	#if multiplayer.is_server():
		#_set_world_state.rpc(var_to_bytes(world_state))


func command_list_entities():
	Log.log(JSON.stringify(_entities_by_id, "\t"), Log.Type.INFO)


func _ready():
	Commands.add_command(&"list_entities", command_list_entities, [], 0, "prints out internal dictionary holding references to all exising entity instances in the currently running game")
	
	assert(_entities_by_id.is_empty(), "Instancing new game, but _entities_by_id Dictionary si not empty!")
	
	#tree_exiting.connect(_exiting_tree)
	current_focus.setter = _on_current_focus_changed
	debug_record.setter.call(debug_record.value) # ensure recording is started if requested before the game was spawned
	debug.setter.call(debug.value) # ensure debug richtext is shown or hidden

	game_state = GameState.new(self)

	characters_root.set_multiplayer_authority(1)
	character_spawner.set_multiplayer_authority(1)

	character_spawner.spawn_limit = game_config.player_limit
	character_spawner.spawn_function = _spawn_character

	while not is_instance_valid(hud):
		hud = get_node_or_null("%HUD")
		await get_tree().process_frame

	while not is_instance_valid(characters_root):
		await get_tree().process_frame
#
	while not characters_root.is_node_ready():
		await get_tree().process_frame




#region WORLD STATE MANAGEMENT

func _exit_tree() -> void:
	## We must clean up static variables when freeing the game,
	## otherwise newly spawned game will have to deal with previously freed entities
	#for entity_id in _entities_by_id.keys(): # iterating over Dictionary keys, (not over dictionary entries!)
		## clean up any unfreed enlisted entities
		#Log.log("Game: Attempting to delist entity ID %d (\"%s\"))" % [entity_id, _entities_by_id[entity_id].name], Log.Type.INFO) 
		#if is_instance_valid(_entities_by_id[entity_id]):
			#delist_entity(_entities_by_id[entity_id])
	# wait for all queue_free() calls to take effect
	#await get_tree().process_frame
	#if not _entities_by_id.is_empty():
		#push_warning("Game: orphaned entitity references left after delisting all valid entitiy instances: %s" % str(_entities_by_id))
	# clear anything left
	Commands.remove_command(&"list_entities")
	_entities_by_id.clear() # without this any 2nd loaded game crashes trying to process entities that no longer exist

#func get_world_state_snapshot() -> Dictionary:
	#var buf = {}
	#buf['what'] = 'world_state_snapshot'
	#buf["tick"] = server_tick
	#buf["time_msec"] = server_time_msec
	#buf["peer_id"] = multiplayer.get_unique_id()
	#buf["peer_role"] = role
	#buf["entity_states_by_id"] = {}
#
	#for id in _entities_by_id.keys():
		#var entity = _entities_by_id[id]
		#var snapshot = entity.create_snapshot()
		#buf["entity_states_by_id"][id] = snapshot
#
	#return buf


#func set_world_state(buf : Dictionary) -> void:
	##buf["tick"] = server_tick
	##buf["tick_msec"] = server_tick_msec
	#assert(buf.keys().has('what'), "World state snapshot is missing \"what\" header")
	#assert(buf.what == 'world_state_snapshot', "World state snapshot unexpected header: %s" % buf.what)
	#assert(buf.peer_id == multiplayer.get_unique_id(), "World state snapshot peer_id mismatch. Expected: %d, got: %d" % [multiplayer.get_unique_id(), buf.peer_id])
#
#
	#buf["peer_id"] = multiplayer.get_unique_id()
	#buf["peer_role"] = role
	#buf["entity_states_by_id"] = {}
#
	#for id in buf.entity_states_by_id.keys():
		#_entities_by_id[id].apply_snapshot(buf.entity_states_by_id[id])

#endregion


#func _init(game_config: GameConfig, role: GamePeer.Role):
	#self.game_config = game_config
	#self.role = role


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


#region METHODS

func load_and_spawn_map():
	Log.log("Game: load_and_spawn_map ", Log.Type.INFO)
	#var map_loader_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/map/map_loader.tscn")
	#var map_loader = map_loader_scene.instantiate()
	map_loader.role = role
	#add_child(map_loader)
	#ScreenFade.set_color(Color.BLACK)
	if not map_loader.is_node_ready():
		await map_loader.ready
	map_loader.start(game_config.map_path)
	map = await map_loader.finished

	map.reparent(self)
	map_loader.queue_free()

	#await prepare_characters_root()
	game_state.map_ready = true
	game_state.ready_to_spawn_characters = true
	game_state.is_ready_to_spawn_characters.emit()
	game_ready.emit()
	Focus.change(Focus.Target.GAME)
	#CVars.get_cvar_from_path("user.focus.current").value = UserFocus.GAME
	#var character = await spawn_character()
	#Log.log("Game: spawned player character: %s" % str(character), Log.Type.INFO)

## Hihg level method to request a character to be spawned
func spawn_character(data: Dictionary):
	if not multiplayer.is_server():
		push_error("Attempted to spawn character from a client %d" % multiplayer.get_unique_id())
		return
	character_spawner.spawn(data)


## method called under the hood to spawn a character
func _spawn_character(data: Dictionary) -> Node:
	if not game_state.ready_to_spawn_characters:
		await game_state.is_ready_to_spawn_characters

	Log.log("_spawn_character called with data: " + var_to_str(data) + " on peer %d" % multiplayer.get_unique_id(), Log.Type.INFO)
	ResourceLoader.load_threaded_request(character_res_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	var char_scene = ResourceLoader.load_threaded_get(character_res_path)
	var char = char_scene.instantiate()
	char.name = str(data.owner_pid)
	char.set_multiplayer_authority(data.owner_pid)
	char.global_transform = data.spawn_transform
	char.get_child(0).is_current = multiplayer.get_unique_id() == data.owner_pid
	return char


## Remove a character from the game world (for example when player leaves server, or the game ends)
func destroy_character(owner_pid: int):
	var char = characters_root.get_node_or_null(str(owner_pid))
	if char is not Character:
		return
	char.queue_free()


#static func is_entity(node: Node) -> bool:
	#if node == null:
		#return false
	#elif node is Entity: # 1st degree Entity
		#return true
	#elif node.get_child_count() > 0:
		#if node.get_child(0) is Entity: # 2nd degree Entity
			#return true
	## not an Entity
	#return false


## Finds the Entity that controls a given node
## For 1st degree entities it returns the node itself,
## For 2nd degree entities it returns the child entity node
static func get_entity(node: Node) -> Entity:
	if node == null:
		return null
	elif node is Entity: # 1st degree Entity
		return node
	elif node.get_child_count() > 0:
		var child = node.get_child(0) as Entity # 2nd degree Entity
		if child:
			return child
	# not an Entity
	return null


#static func get_entity_state(node: Node):
	#if not is_entity(node):
		#return null
	#elif node is Entity: # 1st degree Entity
		#return node.state
	#else: # 2nd degree Entity
		#return node.get_child(0).state


#static func get_entity_id(node: Node):
	#if not is_entity(node):
		#return null
	#elif node is Entity: # 1st degree Entity
		#return node.id
	#else: # 2nd degree Entity
		#return node.get_child(0).id
