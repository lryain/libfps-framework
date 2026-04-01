## Liblast Framework Core - internal class that acts as a starting point and glue between framework components
class_name Core
extends Node

## Liblast Framework version format
class LiblastVersion:
	var major: int
	var minor: int
	var patch: int 
	
	func _init(major: int, minor: int, patch: int):
		self.major = major
		self.minor = minor
		self.patch = patch

## Current Liblast Framework version
static var lf_version = LiblastVersion.new(
	0, # major
	1, # minor
	0, # patch
)

var services_path = "res://addons/liblast_framework/core/services/"

## Core Services
## NOTE the order of these is very particular.
## If you're adding more, you'll probably want to add them at the end
var service_paths: Array = [
	"screen_fade.tscn",
	"log.gd",
	"cvars.gd",
	"map_discovery.gd",
	"commands.gd",
	"fidelity.gd",
	"focus.gd",
	#"pool.gd", # STUB
	#"stats.gd", # STUB
	#"storage.gd", # STUB
	#"user.gd", # STUB
]

static var services: Dictionary

var console: Console

@export var entry_point_scene: PackedScene

var cvar_overrides: Dictionary[String, Variant]

var skip_intro_sequence: bool = false

var command_text: String

var default_bg_color: Color

## Color that shows up after Splash Screen and from which the first fade-in is going to happen
var blank_color := Color.BLACK


func _init() -> void:
	process_mode == ProcessMode.PROCESS_MODE_ALWAYS

	# on slower machines the default clear color gets shown between
	# the splash screen and the initial ScreenFade, so to avoid a jarring
	# change the two colors should be one and the same
	# first let's save the user-defined color for later...
	default_bg_color = RenderingServer.get_default_clear_color() # probably the same as: ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")
	# ...then override it just for the framework's boot up sequence
	RenderingServer.set_default_clear_color(blank_color)

	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_HIDDEN)

	var lf_ver : String = "%d.%d.%d" % [
		lf_version.major,
		lf_version.minor,
		lf_version.patch,
		]

	var game_ver: String = ProjectSettings.get_setting_with_override("application/config/version")
	var game_name: String = ProjectSettings.get_setting_with_override("application/config/name")

	if OS.has_feature("editor"):
		game_ver += " - " + _get_git_commit_string()

	print_rich("[b]Liblast Framework[/b] (%s)" % [lf_ver])
	print_rich("[b]%s[/b] (%s)" % [game_name, game_ver])
	var os_string = "OS: %s (%s) · %s · %s (%s)" %[
		OS.get_name(),
		OS.get_distribution_name(),
		DisplayServer.get_name(),
		RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_driver_name(),
	]
	print_rich(os_string)
	
	Log.log("loading core services...", Log.Type.INFO)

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
			Log.log("FAILED to load service from path %s " % [[i]],\
					Log.Type.ERROR)
			errors += 1

	assert(errors == 0, "%d error%s occured while loading core services" % [errors, 's' if errors > 1 else ''])

	# pass service references to other services
	for i in services.keys():
		services[i].services = services

	await ready

	#region VERSION STRING

	var version_string: String
	if OS.has_feature("editor"):
		var build_date = Time.get_datetime_string_from_system(true, true)
		version_string = "Godot (%s) · Liblast Framework (%s) · %s (%s) · %s UTC" %\
			[
				Engine.get_version_info()['string'],
				lf_ver,
				game_name,
				game_ver,
				build_date,
			]
		var version_file = FileAccess.open("res://.version", FileAccess.WRITE)
		if version_file.get_error() == Error.OK:
			version_file.store_line(version_string)
			version_file.close()
		else:
			push_error("Core: cannot save version_string: %s" % error_string(version_file.get_error()))
	else:
		var version_file = FileAccess.open("res://.version", FileAccess.READ)
		if version_file:
			if version_file.get_error() == Error.OK:
				version_string = version_file.get_line()
				version_file.close()
			else:
				push_error("Core: cannot save version_string: %s" % error_string(version_file.get_error()))


	%VersionLabel.text = version_string + " · " + os_string
	
	
	#endregion

	update_mouse_cursor()

	await get_tree().process_frame

	command_text = await process_commandline_arguments()

	if not cvar_overrides.is_empty():
		Log.log("applying CVar overrides...", Log.Type.INFO)
		services.CVars.apply_cvar_overrides(cvar_overrides)

	Log.log("instantiating console...", Log.Type.INFO)
	spawn_console()
	Log.log("instantiating performance monitor...", Log.Type.INFO)
	spawn_perf_monitor()

	var fade_out

	var bg_color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	if not skip_intro_sequence:
		Log.log("instantiating intro sequence...", Log.Type.INFO)


		ScreenFade.set_color(bg_color, "boot screen color")
		ScreenFade.fade_out(1.0, bg_color, func(): pass, "transitioning into intro")
		ScreenFade.fade_in(0.2, bg_color, func(): pass, "after boot screen")
		var pause = ScreenFade.pause(0.01)
		#await get_tree().process_frame
		await pause.finished
		ScreenFade.fade_in(0.1, bg_color)
		#await get_tree().process_frame
		await ScreenFade.pause(0.01)
		#await get_tree().process_frame
		ScreenFade.fade_in(0.1)# intro needs to start from an "open" state
		await spawn_intro_sequence()
		#await get_tree().process_frame
		Log.log("intro sequence finished...", Log.Type.INFO)
		#fade_out = ScreenFade.fade_out(1.0, bg_color) # necessary to prepare for an incoming fade out
	else:
		fade_out = ScreenFade.fade_out(1.0, bg_color) # necessary to prepare for an incoming fade out
		#await get_tree().process_frame
		#await fade_out.finished
		#await get_tree().process_frame

	%SplashScreen.queue_free()
	spawn_gui()

	#if not skip_intro_sequence:
		# the color of this fade is not going to be applied anyway

	RenderingServer.set_default_clear_color(default_bg_color)

	if not command_text.is_empty():
		Commands.run_command_from_string(command_text)
	else:
		# restore the user-defined color
		ScreenFade.fade_in(0.25, blank_color, func(): pass, "core fade IN after intro is over")


func _get_git_commit_string() -> String:
	var dir_acc = DirAccess.open("res://.git")
	dir_acc.include_hidden = true
	if not dir_acc:
		return "no git info"
	var head = FileAccess.get_file_as_string("res://.git/HEAD")
	var branch: String
	var branch_ref: String
	var commit_hash: String
	if head.begins_with("ref:"):
		branch_ref = head.split(': ')[1].strip_edges()
		if not branch_ref.is_empty():
			var hash_file_name = "res://.git/%s" % branch_ref
			Log.log("Core: getting git info - commit hash file path is \"%s\"" % hash_file_name)
			if FileAccess.file_exists(hash_file_name):
				commit_hash = FileAccess.get_file_as_string(hash_file_name)
		branch = branch_ref.split('/')[-1]
	return "%s : %s" % [branch, commit_hash.left(10)]


func spawn_intro_sequence() -> void:
	var intro_sequence = ResourceLoader.load("res://addons/liblast_framework/gui/intro_sequence/intro_sequence.tscn").instantiate()
	add_child(intro_sequence)
	if not intro_sequence.is_node_ready():
		await intro_sequence.ready
	intro_sequence.start()
	await intro_sequence.finished


## renders mouse cursor at a desired scale
func update_mouse_cursor():
	var cursor_file_path = ProjectSettings.get_setting("display/mouse_cursor/custom_image")
	if not cursor_file_path:
		Log.log("No custom mouse cursor set", Log.Type.INFO)
		return

	var scale = DisplayServer.screen_get_scale(DisplayServer.window_get_current_screen())
	var dpi = DisplayServer.screen_get_dpi(DisplayServer.window_get_current_screen())
	var cursor_reference_dpi = 140
	var dpi_ratio = float(dpi) / float(cursor_reference_dpi)
	Log.log("Scren DPI: %d reference: %d, ratio: %2.2f" % [dpi, cursor_reference_dpi, dpi_ratio], Log.Type.INFO)
	scale *= ProjectSettings.get_setting("display/window/stretch/scale")
	scale *= ProjectSettings.get_setting("gui/theme/default_theme_scale")
	scale *= dpi_ratio # scaling by relative DPI
	Log.log("Compount cursor scale: %2.2f" % float(scale), Log.Type.INFO)

	var cursor_tex = DPITexture.create_from_string(FileAccess.get_file_as_string(cursor_file_path), scale)
	Log.log("Loaded custom cursor texture: %s" % str(cursor_tex))

	DisplayServer.cursor_set_custom_image(cursor_tex)
	DisplayServer.mouse_set_mode(DisplayServer.MOUSE_MODE_VISIBLE)



## instantiates the main scene of the game under core
func spawn_gui() -> void:
	var entry_point = entry_point_scene.instantiate()
	add_child(entry_point)
	Focus.change(Focus.Target.MENU)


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

	# for debug builds a standard set of debug CVars will be activated automatically
	#if OS.has_feature(&"debug"):
		#cvar_overrides["debug.performance_monitor"] = true
		#cvar_overrides["debug.indicators"] = true
		#cvar_overrides["debug.light_checker"] = true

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
				if Log.instance_identifier.is_empty():
					Log.instance_identifier = "DSV"
			"--host":
				skip_intro_sequence = true
				command = "host"
				command_arg = args[args.find(arg) + 1]
				if Log.instance_identifier.is_empty():
					Log.instance_identifier = "SRV"
			"--join":
				skip_intro_sequence = true
				command = "join"
				command_arg = args[args.find(arg) + 1]
				if Log.instance_identifier.is_empty():
					Log.instance_identifier = "CLN"
			"--play":
				skip_intro_sequence = true
				command = "play"
				command_arg = args[args.find(arg) + 1]
				if Log.instance_identifier.is_empty():
					Log.instance_identifier = "LCL"
			"--id":
				id = args[args.find(arg) + 1]
				Log.instance_identifier = id
				Log.log("Setting instance identifier to [b]%s[/b] " % [id], Log.Type.INFO)
			"--cvar":
				var arg_idx = args.find(arg, last_cvar_override_idx + 1) # keep track of how many overrides were defined
				last_cvar_override_idx = arg_idx # we need this otherwise we'll just get stuck on the 1st --cvar argument
				var cvar_value: Variant
				if not args.size() >= arg_idx + 1:
					push_warning("Core: --cvar argument passed with no value specified, assuming value true")
					cvar_value = true

				var cvar_override = args[arg_idx + 1] + " = " + args[arg_idx + 2] +\
						" (%s)" % type_string(typeof(str_to_var(args[arg_idx + 2])))
				cvar_overrides[args[arg_idx + 1]] = str_to_var(args[arg_idx + 2])
				Log.log("Registered CVar override: [b]%s[/b] " % [cvar_override], Log.Type.INFO)
			"--skip-intro":
				skip_intro_sequence = true
			_:
				pass


	# HACK trying to avoid the changes to Window position and size be reverted by Godot...
	await get_tree().process_frame

	if size != Vector2i.ZERO:
		Log.log("Setting window size to %s " % [size], Log.Type.INFO)
		get_window().size = size
	if pos != Vector2i.ZERO:
		Log.log("Setting window position to %s " % [pos], Log.Type.INFO)
		get_window().position = pos

	var window_title = "Liblast Framework | %s%s" % \
		[command.to_upper().replace("-", " "), "" if Log.instance_identifier.is_empty() else\
		 " | id: " + Log.instance_identifier]


	while get_window().title != window_title:
		await get_tree().process_frame
		get_window().title = window_title

	return (command + " " + command_arg).strip_edges()
