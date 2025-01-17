## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands

static var commands: Dictionary = {}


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


## Executes a command
static func run_command(command_name: StringName, args: Array) -> Variant:
	if command_name not in commands:
		return null

	var command : Command = commands[command_name]

	if args.size() < command.required:
		# Handle the case where not enough arguments were provided
		push_error("Error: The command requires at least %d arguments." % command.required)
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
		push_error("Error: Command '%s' not recognized." % command_name)
		return ERR_DOES_NOT_EXIST

	var command: Command = commands[command_name]

	# Return a help string for specific arghments
	if args in [ [" "], ["?"], ["help"], ["-h"], ["--help"] ]:
		return command.description

	# Execute the function with the arguments and pass over it's return value
	run_command(command_name, args)


func add_base_commands():
	add_command("quit", quit, 0)
	add_command("exit", quit, 0)
	add_command("play", play, 1, 1, "Start a local single-player server and join a map")
	add_command("join", join, 2, 1, "Start a client and join a remote game under a given IP address (and port)")
	add_command("host", host, 2, 1, "Start a server on a specified map")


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


func quit():
	get_tree().quit()


func join(addr: String = "localhost", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.CLIENT, {
		"server_addr": addr,
		"port": port,
		})

	game.name = "RemoteGame"
	game.services = services
	get_tree().root.add_child(game)
	return game


func play(what: String) -> Game:
	var map_path = Map.find_map(what)

	if map_path is not String:
		push_error("Play: can't find map: %s" % error_string(map_path))
		return

	if map_path.is_empty():
		push_error("Cannot find a map to play %s" % what)

	var game = Game.new(Game.Role.SINGLE, {
		"map" : map_path
		})

	game.name = "SinglePlayerGame"
	game.services = services
	get_tree().root.add_child(game)
	return game


func host(server_name: String = "my_game_server", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.SERVER, {
		"server_name": server_name,
		"port": port,
		})

	game.name = "LocalGame"
	game.services = services
	get_tree().root.add_child(game)
	return game
