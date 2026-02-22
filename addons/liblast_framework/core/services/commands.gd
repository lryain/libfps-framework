## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands

static var commands: Dictionary = {}

#var current_game: Node3D

## Inline class storing all information that defines a Command
class Command:
	var function: Callable
	var arguments: PackedStringArray
	var required: int
	var description: String

	func _init(in_function: Callable, in_arguments: PackedStringArray, in_required: int = 0, in_description: String = ""):
		function = in_function
		arguments = in_arguments
		required = in_required
		description = in_description


func _ready():
	super()
	add_base_commands()


static func find_commands_from_string(search_term: String) -> Array:
	var matches: Array[Dictionary]

	for command in commands.keys():
		# store all commands with their similarity score to the search term
		var score = command.similarity(search_term)
		if score > 0:
			matches.append({
				"score" : score,
				"type" : "command",
				"name" : command,
				})
	if matches.is_empty():
		return []
	matches.sort_custom(func(a,b): return true if a.score > b.score else false)
	return matches


## Executes a command
static func run_command(command_name: StringName, args: Array = []):
	if command_name not in commands:
		return null

	var command: Command = commands[command_name]

	if args.size() < command.required:
		# Handle the case where not enough arguments were provided
		Log.log("Error: The command requires at least %d arguments." % command.required,\
				Log.Type.ERROR)
		return ERR_INVALID_PARAMETER

	return command.function.callv(args)


## Parses a string and executes command based on it
static func run_command_from_string(input: String):

	# Split the input string into command and arguments
	var input_parts: Array = input.strip_edges().split(" ")
	var command_name: StringName = input_parts[0]
	var args: Array = input_parts.slice(1, input_parts.size())

	# Check if the command exists in the commands dictionary
	if not command_name in commands:
		#push_warning("Command '%s' not recognized." % command_name)
		return null

	var command: Command = commands[command_name]

	# Return a help string for specific arguments
	if args in [ [" "], ["?"], ["help"], ["-h"], ["--help"] ]:
		return command.description

	# Execute the function with the arguments and pass over it's return value
	return await run_command(command_name, args)


func add_base_commands():
	add_command("quit", command_quit, 1, 0, "Terminate the program. Will refuse if there is a game in progress. Override this behaviour with --force or -f argument.")
	add_command("play", command_play, 1, 1, "Start a local single-player server and join a map")
	add_command("join", command_join, 2, 1, "Start a client and join a remote game under a given IP address (and port)")
	add_command("host", command_host, 2, 1, "Start a local multiplayer server and join a map")
	add_command("leave", command_leave, 1, 0, "Leave current game, optionally specifying a reason")
	add_command("get_window_rect", command_get_window_rect, 0, 0, "Prints game window's rectangle(position+size), pass thje result to --rect launch argument to apply at startup")
	add_command("help", command_help, 1, 0, "Prints information about using the Console, it's commands etc.")


static func add_command(command_name : StringName, function : Callable, arguments = [], required: int = 0, description : String = "") -> void:
	if arguments is int:
		# Legacy call using an argument number
		var param_array : PackedStringArray
		for i in range(arguments):
			param_array.append("arg_" + str(i + 1))
		commands[command_name] = Command.new(function, param_array, required, description)

	elif arguments is Array:
		# New array argument system
		var str_args : PackedStringArray
		for argument in arguments:
			str_args.append(str(argument))
		commands[command_name] = Command.new(function, str_args, required, description)


static func remove_command(command_name : StringName) -> void:
	commands.erase(command_name)


func find_map_path_from_string(what: String) -> Variant:
	var map_path = MapDiscovery.find_map(what)

	if map_path is not String:
		Log.log("Play: can't find map: %s" % error_string(map_path),\
				Log.Type.ERROR)
		return false

	if map_path.is_empty():
		Log.log("Cannot find a map to play %s" % what,\
				Log.Type.ERROR)

		return false

	return map_path


### COMMANDS BELOW
func command_quit(arg = "") -> bool:
	var force: bool = arg in [["-f"], ["--force"], "-f", "--force"]

	if CVars.get_cvar_from_path("runtime.game.is_active").value and not force:
		Log.log("Cannot quit while a game is in progress. Add --force / -f argument to override.",\
				Log.Type.WARNING)
		return false # command unsucessful

	if CVars.get_cvar_from_path("runtime.game.is_active").value and force:
		command_leave("force quitting game")
		ScreenFade.fade_out(1, Color.BLACK, get_tree().quit)
		get_tree().quit()
		return true
	elif not CVars.get_cvar_from_path("runtime.game.is_active").value:
		ScreenFade.fade_out(1, Color.BLACK, get_tree().quit)
		return true
	else:
		return false


func command_join(addr: String = "localhost", port: int = GamePeer.DEFAULT_PORT) -> Variant:
	if CVars.get_cvar_from_path("runtime.game.is_active").value:
		Log.log("Cannot join a new game, another game is in progress! Leave game first.",\
				Log.Type.WARNING)
		return false
	Log.log("Creating a client and attempting connection to %s:%d" % [addr, port], Log.Type.INFO)

	var client = Client.new(addr, port)
	client.name = "GamePeer"
	client.services = services
	client.role = GamePeer.Role.CLIENT
	get_tree().root.add_child(client)
	return client


func command_play(what: String) -> Variant:
	Log.log("Creating a single-player game on map %s" % [what], Log.Type.INFO)

	var game_config = GameConfig.new()
	game_config.map_path = find_map_path_from_string(what)
	game_config.game_name = "Local Game"

	var server = Server.new(null, game_config, "Liblast Framework Single Player Game", GamePeer.Role.SINGLE)
	server.name = "GamePeer"
	server.services = services
	get_tree().root.add_child(server)
	return server

	#var game = Game.new(Game.Role.SINGLE, {
		#"map_path" : find_map_path_from_string(what),
		#})
#
	#game.name = "SinglePlayerGame"
	#game.services = services
	#get_tree().root.add_child(game)
	#current_game = game
	#return game


func command_host(what: String, port: int = GamePeer.DEFAULT_PORT) -> Variant:
	if CVars.get_cvar_from_path("runtime.game.is_active").value:
		Log.log("Cannot host a new game, another game is in progress! Leave game first.",\
				Log.Type.WARNING)
		return false

	Log.log("Creating a server on map %s (port %d)" % [what, port], Log.Type.INFO)

	var game_config = GameConfig.new()
	game_config.map_path = find_map_path_from_string(what)
	game_config.game_name = "Local Game"

	var server = Server.new(port, game_config, "Liblast Framework Game Server", GamePeer.Role.SERVER)
	server.name = "GamePeer"
	server.services = services
	get_tree().root.add_child(server)
	return server


func command_leave(reason: String = "") -> bool:
	if not CVars.get_cvar_from_path("runtime.game.is_active").value:
		Log.log("No game in progress, cannot leave!",\
				Log.Type.WARNING)
		return false

	var game_peer = get_node(CVars.get_cvar_from_path("runtime.game.node_path").value) as GamePeer
	if not game_peer:
		push_error("Commands.Leave: invalid game peer nodepath! %s" % var_to_str(game_peer))
		return false

	ScreenFade.fade_out(0.5, Color.BLACK, func(): pass, "fading out before leaving the game")
	await services.ScreenFade.queue_cleared
	#await ScreenFade.pause(0.001, "pause after fade out to leave the game")
	game_peer.leave(reason)
	ScreenFade.pause(0.015, "black out") # this helps mitigating stutters during the fade out
	ScreenFade.fade_in(0.25, Color.BLACK, func(): pass, "fading into the menu after leaving the game")
	return true


func command_get_window_rect() -> bool:
	Log.log("Window position and size:\n--rect %d,%d,%d,%d" % [
			DisplayServer.window_get_position().x,
			DisplayServer.window_get_position().y,
			DisplayServer.window_get_size().x,
			DisplayServer.window_get_size().y,
			], Log.Type.INFO)
	return true


func get_action_event_text(action_name: StringName) -> String:
	return "[b]" + InputMap.action_get_events(action_name)[0].as_text() + "[/b]"


func command_help(topic: String = "") -> bool:
	if topic.is_empty():
		var help_text = Log.INVISIBLE_PREFIX + "Welcome to Liblast Framework Console!\n\
This is a power tool that's mostly useful for development, \
debugging and tweaking.\nYou can toggle the console by hitting "
		help_text += get_action_event_text(&"console") + ". "
		help_text += "\nWhen you enter as little as 2 characters and hit "\
			+ get_action_event_text(&"console_suggest") +\
" you should see a suggestion box. You can then navigate the list using "
		help_text += get_action_event_text(&"ui_up") + "\\"
		help_text += get_action_event_text(&"ui_down") + " "
		help_text += "keys or your mouse and pick something with "
		help_text += get_action_event_text(&"ui_accept") + "."
		help_text += "\nYou can back off from te suggestions by hitting "
		help_text += get_action_event_text(&"ui_cancel") + "."

		Log.log(help_text, Log.Type.INFO)
	else:
		var command_match := false
		var desc: String
		for command_name in commands.keys():
			if topic == command_name:
				desc = commands[command_name].description
				if desc.is_empty():
					push_warning("Command [i]\"%s\"[/i] does not have any description to show" % command_name)
				Log.log(desc, Log.Type.INFO)
				return true

		if not command_match:
			var best_match_command_name: String
			var best_match_command_score: float = -1
			var command_score: float
			for command_name in commands.keys():
				command_score = command_name.similarity(topic)
				if command_score > best_match_command_score:
					best_match_command_name = command_name
					best_match_command_score = command_score
			if best_match_command_score > 0:
				Log.log("Unrecognized command [i]\"%s\"[/i], did you mean [i]\"%s\"[/i]?" % [
						topic,
						best_match_command_name,
					], Log.Type.QUESTION)
				return true
			else:
				Log.log("Unrecognized command [i]\"%s\"[/i]" % topic, Log.Type.ERROR)
				return false

	return true
