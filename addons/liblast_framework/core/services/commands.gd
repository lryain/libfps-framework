## Provides a generalized interface to the framework's core
extends CoreService
class_name Commands


class Command:
	var function : Callable
	var arguments : PackedStringArray
	var required : int
	var description : String
	var lf_permissions: Core.LFPermissionFlags

	func _init(in_function : Callable, in_lf_permissions: Core.LFPermissionFlags, in_arguments : PackedStringArray, in_required : int = 0, in_description : String = ""):
		function = in_function
		arguments = in_arguments
		required = in_required
		description = in_description
		lf_permissions = in_lf_permissions


static var lf_perms_command_setup : int


## Executes a command
func callv_command(lfa_token: PackedByteArray, command_name: StringName, args: Array) -> Variant:
	var command : Command

	if command_name in commands:
		command = commands[command_name]
	else:
		return null

	if Core.lfa_check_access(lfa_token, command.lf_permissions, true) == false:
		Core.lf_log_error("Error: access denied")
		return null

	return callv(command_name, args)


## Parses a string and executes command based on it
static func run_command(lfa_token: PackedByteArray, input : String):
	# Split the input string into command and arguments
	var input_parts : Array = input.strip_edges().split(" ")
	var command_name : StringName = input_parts[0]
	var args : Array = input_parts.slice(1, input_parts.size())

	# Check if the command exists in the commands dictionary
	if not command_name in commands:
		Core.lf_log_error("Error: Command '%s' not recognized." % command_name)
		return ERR_DOES_NOT_EXIST

	var command: Command = commands[command_name]

	if Core.lfa_check_access(lfa_token, command.lf_permissions, true) == false:
		Core.lf_log_error("Access denied")
		return ERR_UNAUTHORIZED


	# Return a help string for specific arghments
	if args in [ [" "], ["?"], ["help"], ["-h"], ["--help"] ]:
		return command.description

	# Check if the required number of arguments is met
	if args.size() < command.required:
		# Handle the case where not enough arguments were provided
		Core.lf_log_error("Error: The command requires at least %d arguments." % command.required)
		return ERR_INVALID_PARAMETER

	# Execute the function with the arguments and pass over it's return value
	return command.function.callv(args)


func add_base_commands():
	var lf_perms_user_only : int =\
			Core.LFPermissionFlags.LFP_USER_READ +\
			Core.LFPermissionFlags.LFP_USER_WRITE
	var lf_perms_core_only : int =\
			Core.LFPermissionFlags.LFP_CORE_READ +\
			Core.LFPermissionFlags.LFP_CORE_WRITE

	add_command(_lfa_token, "quit", lf_perms_user_only, quit, 0)
	add_command(_lfa_token, "exit", lf_perms_user_only, quit, 0)
	#add_command(_lfa_token, "clear", lf_perms_user_only, clear, 0)
	add_command(_lfa_token, "play", lf_perms_user_only, play, 1, 1, "Start a local single-player server and join a map")
	add_command(_lfa_token, "join", lf_perms_user_only, join, 2, 1, "Start a client and join a remote game under a given IP address (and port)")
	add_command(_lfa_token, "host", lf_perms_user_only, host, 2, 1, "Start a server on a specified map")
	#add_command(_lfa_token, "_test_core_perms", lf_perms_core_only, test_core_perms, 1, 0, "Testing core permissions")

	#add_command("delete_history", delete_history, 0)
	#add_command("help", help, 0)
	#add_command("commands_list", commands_list, 0)
	#add_command("commands", commands, 0)
	#add_command("calc", calculate, 1)

static var commands: Dictionary = {}

func test_core_perms(args):
	print(args)

func _ready():
	super()

	lf_perms_command_setup =\
			Core.LFPermissionFlags.LFP_CORE_WRITE +\
			Core.LFPermissionFlags.LFP_CORE_READ +\
			Core.LFPermissionFlags.LFP_USER_WRITE +\
			Core.LFPermissionFlags.LFP_USER_READ

	add_base_commands()


static func add_command(lfa_token: PackedByteArray, command_name : StringName, lf_permissions: Core.LFPermissionFlags, function : Callable, arguments = [], required: int = 0, description : String = "") -> void:
	if Core.lfa_check_access(lfa_token, lf_perms_command_setup, true) == false:
		print("Adding command denied.")
		return

	if arguments is int:
		# Legacy call using an argument number
		var param_array : PackedStringArray
		for i in range(arguments):
			param_array.append("arg_" + str(i + 1))
		commands[command_name] = Command.new(function, lf_permissions, param_array, required, description)

	elif arguments is Array:
		# New array argument system
		var str_args : PackedStringArray
		for argument in arguments:
			str_args.append(str(argument))
		commands[command_name] = Command.new(function, lf_permissions, str_args, required, description)


static func remove_command(lfa_token: PackedByteArray, command_name : StringName) -> void:
	if Core.lfa_check_access(lfa_token, lf_perms_command_setup, true) == false:
		print("Adding command denied.")
		return
	commands.erase(command_name)


func quit():
	get_tree().quit()

#func clear():
	#pass


func join(addr: String = "localhost", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.CLIENT, {
		"server_addr": addr,
		"port": port,
		})
	game.name = "RemoteGame"
	get_tree().root.add_child(game)
	return game


func play(what: String) -> Game:
	var map_path = Map.find_map(what)

	if map_path is not String:
		Core.lf_log_error("Play: can't find map: %s" % error_string(map_path))
		return

	if map_path.is_empty():
		Core.lf_log_error("Cannot find a map to play %s" % what)

	var game = Game.new(Game.Role.SINGLE, {
		"map" : map_path
		})

	game.name = "SinglePlayerGame"
	get_tree().root.add_child(game)
	return game


func host(server_name: String = "my_game_server", port: int = Game.DEFAULT_PORT) -> Game:
	var game = Game.new(Game.Role.SERVER, {
		"server_name": server_name,
		"port": port,
		})

	game.name = "LocalGame"
	get_tree().root.add_child(game)
	return game
