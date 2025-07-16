## Liblast Framework Core - internal class that acts as a starting point and glue between framework components
class_name Core
extends Node

## Liblast Framework version
const LF_VERSION = {
	&"major" : 0,
	&"minor" : 1,
	&"patch" : 0,
}

var services_path = "res://addons/liblast_framework/core/services/"

var service_paths: Array = [
	"screen_fade.tscn",
	"logger.gd",
	"cvars.gd",
	"map_discovery.gd",
	"commands.gd",
	#"pool.gd", # STUB
	#"stats.gd", # STUB
	#"storage.gd", # STUB
	#"user.gd", # STUB
]

var services: Dictionary

var console: Console

@export var entry_point_scene: PackedScene

var cvar_overrides: Dictionary[String, Variant]

var skip_intro_sequence: bool = false

var command_text: String


func _init() -> void:
	process_mode == ProcessMode.PROCESS_MODE_ALWAYS
	var lf_ver : String = "%d.%d.%d" % [
		LF_VERSION.major,
		LF_VERSION.minor,
		LF_VERSION.patch,
		]

	var game_ver = ProjectSettings.get_setting_with_override("application/config/version")
	var game_name = ProjectSettings.get_setting_with_override("application/config/name")

	print_rich("[b]Liblast Framework[/b] v. %s" % [lf_ver])
	Logger.log("loading core services...", Logger.MessageType.INFO)

	var errors : int = 0

	for i in service_paths:
		var component = load(services_path.path_join(i))
		var component_name: String
		var node: Node
		if component is Script:
			component_name = component.get_global_name()
			node = Node.new()
			node.set_script(component)
			node.name = component_name
			add_child(node)
			services[component_name] = node
		elif component is PackedScene:
			component_name = component.get_state().get_node_name(0)
			node = component.instantiate()
			node.name = component_name
			add_child(node)
			services[component_name] = node
		else:
			Logger.log("FAILED to load service from path %s " % [[i]],\
					Logger.MessageType.ERROR)
			errors += 1

	assert(errors == 0, "%d error%s occured while loading core services" % [errors, 's' if errors > 1 else ''])

	# pass service references to other services
	for i in services.keys():
		services[i].services = services

	await ready

	command_text = await process_commandline_arguments()

	if not cvar_overrides.is_empty():
		Logger.log("applying CVar overrides...", Logger.MessageType.INFO)
		services.CVars.apply_cvar_overrides(cvar_overrides)

	Logger.log("instantiating console...", Logger.MessageType.INFO)
	spawn_console()
	Logger.log("instantiating performance monitor...", Logger.MessageType.INFO)
	spawn_perf_monitor()

	if not skip_intro_sequence:
		Logger.log("instantiating intro sequence...", Logger.MessageType.INFO)
		ScreenFade.fade_in(0) # intro needs to start from an "open" state
		await spawn_intro_sequence()
		Logger.log("intro sequence finished...", Logger.MessageType.INFO)
	else:
		ScreenFade.fade_out(0) # necessary to prepare for an incoming fade out

	spawn_gui()

	#if not skip_intro_sequence:
		# the color of this fade is not going to be applied anyway

	if not command_text.is_empty():
		Commands.run_command_from_string(command_text)
	else:
		ScreenFade.fade_in(0.25, Color.BLACK, func(): pass, "core fade IN after intro is over")

func spawn_intro_sequence() -> void:
	var intro_sequence = ResourceLoader.load("res://addons/liblast_framework/gui/intro_sequence/intro_sequence.tscn").instantiate()
	add_child(intro_sequence)
	if not intro_sequence.is_node_ready():
		await intro_sequence.ready
	intro_sequence.start()
	await intro_sequence.finished


## instantiates the main scene of the game under core
func spawn_gui() -> void:
	var entry_point = entry_point_scene.instantiate()
	add_child(entry_point)


func spawn_console() -> void:
	# TODO - mergin into the list of core servies spawned by core in a loop?
	var console_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/gui/console/console.tscn")
	var console = console_scene.instantiate()
	add_child(console)


func spawn_perf_monitor() -> void:
	# TODO - mergin into the list of core servies spawned by core in a loop?
	var perf_monitor_scene: PackedScene = ResourceLoader.load("res://addons/liblast_framework/gui/widgets/performance monitor/perf_monitor.tscn")
	var perf_monitor = perf_monitor_scene.instantiate()
	add_child(perf_monitor)


func process_commandline_arguments():
	var args = OS.get_cmdline_args()

	var pos: Vector2i
	var size: Vector2i

	var command: String
	var command_arg: String
	var id: String

	var last_cvar_override_idx: int

	for arg in args:
		match arg:
			## WINDOW COMMANDS
			"--pos":
				var coords = args[args.find(arg) + 1].split_floats(",", false)
				pos = Vector2i(coords[0] as int, coords[1] as int)
			"--size":
				var coords = args[args.find(arg) + 1].split_floats(",", false)
				size = Vector2i(coords[0] as int, coords[1] as int)
			"--rect": # the above two in one
				var coords = args[args.find(arg) + 1].split_floats(",", false)
				pos = Vector2i(coords[0] as int, coords[1] as int)
				size = Vector2i(coords[2] as int, coords[3] as int)
			## GAME COMMANDS
			"--dedicated-host":
				skip_intro_sequence = true
				command = "dedicated_host"
				command_arg = args[args.find(arg) + 1]
				if Logger.instance_identifier.is_empty():
					Logger.instance_identifier = "DSV"
			"--host":
				skip_intro_sequence = true
				command = "host"
				command_arg = args[args.find(arg) + 1]
				if Logger.instance_identifier.is_empty():
					Logger.instance_identifier = "SRV"
			"--join":
				skip_intro_sequence = true
				command = "join"
				command_arg = args[args.find(arg) + 1]
				if Logger.instance_identifier.is_empty():
					Logger.instance_identifier = "CLN"
			"--play":
				skip_intro_sequence = true
				command = "play"
				command_arg = args[args.find(arg) + 1]
				if Logger.instance_identifier.is_empty():
					Logger.instance_identifier = "LCL"
			"--id":
				id = args[args.find(arg) + 1]
				Logger.instance_identifier = id
				Logger.log("Setting instance identifier to [b]%s[/b] " % [id], Logger.MessageType.INFO)
			"--cvar":
				var arg_idx = args.find(arg, last_cvar_override_idx + 1) # keep track of how many overrides were defined
				last_cvar_override_idx = arg_idx # we need this otherwise we'll just get stuck on the 1st --cvar argument
				var cvar_override = args[arg_idx + 1] + " = " + args[arg_idx + 2] +\
						" (%s)" % type_string(typeof(str_to_var(args[arg_idx + 2])))
				cvar_overrides[args[arg_idx + 1]] = str_to_var(args[arg_idx + 2])
				Logger.log("Registered CVar override: [b]%s[/b] " % [cvar_override], Logger.MessageType.INFO)
			"--skip-intro":
				skip_intro_sequence = true
			_:
				pass

	# HACK trying to avoid the changes to Window position and size be reverted by Godot...
	await get_tree().process_frame

	if size != Vector2i.ZERO:
		Logger.log("Setting window size to %s " % [size], Logger.MessageType.INFO)
		get_window().size = size
	if pos != Vector2i.ZERO:
		Logger.log("Setting window position to %s " % [pos], Logger.MessageType.INFO)
		get_window().position = pos

	var window_title = "Liblast Framework | %s%s" % \
		[command.to_upper().replace("-", " "), "" if Logger.instance_identifier.is_empty() else\
		 " | id: " + Logger.instance_identifier]


	while get_window().title != window_title:
		await get_tree().process_frame
		get_window().title = window_title


	return (command + " " + command_arg).strip_edges()
