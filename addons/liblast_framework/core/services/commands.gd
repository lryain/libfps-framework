## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands

static var commands: Dictionary = {}

var current_game: Game

class Command:
	var function : Callable
	var arguments : PackedStringArray
	var required : int
	var description : String

	func _init(in_function : Callable, in_arguments : PackedStringArray, in_required : int = 0, in_description : String = ""):
		function = in_function
		arguments = in_arguments
		required = in_required
		description = in_description


static func find_commands_from_string(search_term: String) -> Array:
	var matches : Array[Dictionary]

	for command in commands.keys():
		# store all commands with their similarity score to the search term
		var score = command.similarity(search_term)
		if score > 0:
			matches.append({
				"score" : score,
				"type" : "command",
				"name" : command,
				})

	#assert(not matches.is_empty(), "There are no commands available to search through")
	if matches.is_empty():
		return []

	matches.sort_custom(func(a,b): return true if a.score > b.score else false)
	#print("Command search matches (sorted): ")
	#for m in matches:
		#print(" · %.02f - %s" % [m[0], commands.find_key(m[1])])

	return matches


## Executes a command
static func run_command(command_name: StringName, args: Array = []):
	if command_name not in commands:
		return null

	var command : Command = commands[command_name]

	if args.size() < command.required:
		# Handle the case where not enough arguments were provided
		Logger.log("Error: The command requires at least %d arguments." % command.required,\
				Logger.MessageType.ERROR)
		return ERR_INVALID_PARAMETER

	return command.function.callv(args)


## Parses a string and executes command based on it
static func run_command_from_string(input : String):

	# Split the input string into command and arguments
	var input_parts : Array = input.strip_edges().split(" ")
	var command_name : StringName = input_parts[0]
	var args : Array = input_parts.slice(1, input_parts.size())

	# Check if the command exists in the commands dictionary
	if not command_name in commands:
		#push_warning("Command '%s' not recognized." % command_name)
		return null

	var command: Command = commands[command_name]

	# Return a help string for specific arguments
	if args in [ [" "], ["?"], ["help"], ["-h"], ["--help"] ]:
		return command.description

	# Execute the function with the arguments and pass over it's return value
	return run_command(command_name, args)


func add_base_commands():
	add_command("quit", command_quit, 1, 0, "Terminate the program. Will refuse if there is a game in progress. Override this behaviour with --force or -f argument.")
	add_command("play", command_play, 1, 1, "Start a local single-player server and join a map")
	add_command("join", command_join, 2, 1, "Start a client and join a remote game under a given IP address (and port)")
	add_command("host", command_host, 2, 1, "Start a local multiplayer server and join a map")
	add_command("leave", command_leave, 1, 0, "Leave current game, optionally specifying a reason")
	add_command("get_window_rect", command_get_window_rect, 0, 0, "Prints game window's rectangle(position+size), pass thje result to --rect launch argument to apply at startup")
	add_command("help", command_help, 1, 0, "Prints information about using the Console, it's commands etc.")
	add_command("debug", command_debug, 1, 0, "Provides quick access to a slew of debugging tools. ")


func _ready():
	super()
	add_base_commands()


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
		Logger.log("Play: can't find map: %s" % error_string(map_path),\
				Logger.MessageType.ERROR)
		return false

	if map_path.is_empty():
		Logger.log("Cannot find a map to play %s" % what,\
				Logger.MessageType.ERROR)

		return false

	return map_path


func command_quit(arg = "") -> bool:
	var force: bool = arg in [["-f"], ["--force"], "-f", "--force"]

	if current_game and not force:
		Logger.log("Cannot quit while a game is in progress. Add --force / -f argument to override.",\
				Logger.MessageType.WARNING)
		return false # command unsucessful
	elif current_game and force:
		command_leave("force quitting game")
		get_tree().quit()
		return true
	elif current_game == null:
		get_tree().quit()
		return true

	return false


func command_join(addr: String = "localhost", port: int = Game.DEFAULT_PORT) -> Variant:
	if current_game:
		Logger.log("Cannot join a new game, another game is in progress! Leave game first.",\
				Logger.MessageType.WARNING)
		return false

	var game = Game.new(Game.Role.CLIENT, {
		"server_addr": addr,
		"port": port,
		})

	game.name = "RemoteGame"
	game.services = services
	get_tree().root.add_child(game)
	current_game = game
	return game


func command_play(what: String) -> Variant:
	if current_game is Game:
		Logger.log("Cannot play a new game, another game is in progress! Leave game first.",\
				Logger.MessageType.WARNING)
		return false

	var game = Game.new(Game.Role.SINGLE, {
		"map_path" : find_map_path_from_string(what),
		})

	game.name = "SinglePlayerGame"
	game.services = services
	get_tree().root.add_child(game)
	current_game = game
	return game


func command_host(what: String, port: int = Game.DEFAULT_PORT) -> Variant:
	if current_game is Game:
		Logger.log("Cannot host a new game, another game is in progress! Leave game first.",\
				Logger.MessageType.WARNING)
		return false

	var game = Game.new(Game.Role.SERVER, {
		"map_path": find_map_path_from_string(what),
		"server_name": "Liblast Framework Game Server",
		"port": port,
		})

	game.name = "LocalGame"
	game.services = services
	get_tree().root.add_child(game)

	current_game = game
	return game


func command_leave(reason: String = "") -> bool:
	if current_game == null:
		Logger.log("No game in progress, cannot leave!",\
				Logger.MessageType.WARNING)
		return false

	current_game.leave(reason)
	current_game = null
	return true


func command_get_window_rect() -> bool:
	Logger.log("Window position and size:\n--rect %d,%d,%d,%d" % [
			DisplayServer.window_get_position().x,
			DisplayServer.window_get_position().y,
			DisplayServer.window_get_size().x,
			DisplayServer.window_get_size().y,
			], Logger.MessageType.INFO)
	return true


func get_action_event_text(action_name: StringName) -> String:
	return "[b]" + InputMap.action_get_events(action_name)[0].as_text() + "[/b]"


func command_help(topic: String = "") -> bool:
	if topic.is_empty():
		var help_text = "Welcome to Liblast Framework Console!\n\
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

		Logger.log(help_text, Logger.MessageType.INFO)
	else:
		var command_match := false
		var desc: String
		for command_name in commands.keys():
			if topic == command_name:
				desc = commands[command_name].description
				if desc.is_empty():
					push_warning("Command [i]\"%s\"[/i] does not have any description to show" % command_name)
				Logger.log(desc, Logger.MessageType.INFO)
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
				Logger.log("Unrecognized command [i]\"%s\"[/i], did you mean [i]\"%s\"[/i]?" % [
						topic,
						best_match_command_name,
					], Logger.MessageType.QUESTION)
				return true
			else:
				Logger.log("Unrecognized command [i]\"%s\"[/i]" % topic, Logger.MessageType.ERROR)
				return false

	return true

#func command_commands() -> bool:
	#for command: Command in commands:
		#Logger.log(command, Logger.MessageType.INFO)
	#return true


func command_debug(param: String) -> bool:
	print("debug command")
	if param.is_empty():
		Logger.log("Debug command expects an argument which can be one of the following:\n
perf - toggles a performance monitor overlay" , Logger.MessageType.INFO)
		return false
	if param.to_lower().begins_with("perf"):
		var perf_mon = get_tree().root.find_child("PerfMonitor")
		if perf_mon:
			perf_mon.enabled = ! perf_mon.enabled
			return true
		else:
			var perf_mon_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/gui/widgets/performance monitor/perf_monitor.tscn")
			get_tree().root.add_child(perf_mon_scene.instantiate())
			return true
	return false
