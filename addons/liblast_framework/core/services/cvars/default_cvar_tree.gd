class_name DefaultCVarTree
extends CVarTree


func _init():
	self.tree_name = "base"
	self.file_path = CVars.RO_CONFIG_PATH.path_join("base")
	self.uuid = UUID.new(PackedByteArray([0]))
	self.priority = 0 # reserved priority
	self.description = "hard-coded framework defaults"
	self.root_path = "" ##  mount path
	self.root_dir = CVarDirectory.new(self, "", "root of the built-in default config tree", UUID.new(PackedByteArray([0]))) ## override the default
	self.root_dir.parent_tree = self
	self.read_only = true

	# ROOT LEVEL DIRECTORIES

	var core = CVarDirectory.new(self, &"core", "core cvars",UUID.new(PackedByteArray([1])))
	var user = CVarDirectory.new(self, &"user", "user cvars",UUID.new(PackedByteArray([2])))
	var server = CVarDirectory.new(self, &"server", "server cvars",UUID.new(PackedByteArray([3])))
	var client = CVarDirectory.new(self, &"client", "client cvars",UUID.new(PackedByteArray([4])))

	var flicker_suppression = CVarDirectory.new(self, &"flicker_suppression", "configuration of map loading process", UUID.new(PackedByteArray([4,1])))\
	.with(CVar.new(&"enabled", true, "should the game use mitigations to remove flickering after a new game starts?", Variant.Type.TYPE_BOOL))

	client.add(flicker_suppression)


	var fidelity = CVarDirectory.new(self, &"fidelity", "Audiovisual wuality and performance preferences", UUID.new(PackedByteArray([4,3]))).with([
		CVarDirectory.new(self, &"render", "3D visuals").with([
			CVarDirectory.new(self, &"shadows", "shadow rendering").with([
				CVarDirectory.new(self, &"positional", "dynamic positional shadow rendering").with([
					CVar.new(&"enabled", true, "dynamic positional shadow rendering"),
					CVar.new(&"size", 2048, "dynamic shadow atlas resolution"),
					CVar.new(&"16-bit", true, "use lower Z-buffer bit depth"),
					CVar.new(&"quality", 3, "enable or disable dynamic positional shadow rendering")]),
				CVarDirectory.new(self, &"directional", "dynamic directional shadow rendering").with([
					CVar.new(&"enabled", true, "dynamic directional shadow rendering"),
					CVar.new(&"size", 2048, "dynamic shadow atlas resolution"),
					CVar.new(&"16-bit", true, "use lower Z-buffer bit depth"),
					CVar.new(&"quality", 3, "quality of shadow rendering"),
					]),
					]),
			CVarDirectory.new(self, &"scale", "3D rendering scale").with([
				CVar.new(&"enabled", false, "if disabled, overrides render scale to 1.0"),
				CVar.new(&"factor", 0.5, "3D render scale below 1.0 is subsampling, above 1.0 is supersampling"),
				CVar.new(&"mode", Viewport.Scaling3DMode.SCALING_3D_MODE_BILINEAR, "mode of 3D scaling. Bilinear, FSR 1.0 or FSR 2.2"),
				]),
				]),
			])

	client.add(fidelity)

	var accessibility = CVarDirectory.new(self, &"accessibility", "reducing friction and broadening audience", UUID.new(PackedByteArray([4,4])))\
	.with(CVarDirectory.new(self, &"flashing", "reducing light flashing and flickering in the game")\
		.with(CVar.new(&"min_smoothness", 0.0, "minimum allowed flashing smoothness", Variant.Type.TYPE_FLOAT))\
		.with(CVar.new(&"min_time_factor", 50.0, "minimum allowed flashing speed", Variant.Type.TYPE_FLOAT))
		.with(CVar.new(&"disabled", false, "flashing is completely disabled", Variant.Type.TYPE_BOOL))
		)

	client.add(accessibility)

	var other = CVarDirectory.new(self, &"other", "other cvars", UUID.new(PackedByteArray([5])))
	var runtime = CVarDirectory.new(self, &"runtime", "runtime cvars", UUID.new(PackedByteArray([6])))

	# RUNTIME

	var game = CVarDirectory.new(self, &"game", "information about current game", UUID.new(PackedByteArray([6,1]))).with([
			CVar.new(&"is_active", false, "is there a game loaded at the moment?", Variant.Type.TYPE_BOOL),
			CVar.new(&"is_server", false, "is the local game peer hosting the current game?", Variant.Type.TYPE_BOOL),
			CVar.new(&"is_replay", false, "is the game played back from a replay file?", Variant.Type.TYPE_BOOL),
			CVar.new(&"map_path", "", "path to current map scene (if a game is active)", Variant.Type.TYPE_STRING),
			CVar.new(&"replay_path", "", "path to current re4play file (if relevant)", Variant.Type.TYPE_STRING),
			CVar.new(&"node_path", null, "node path to the active GamePeer (if a game is active)", Variant.Type.TYPE_NODE_PATH),
	])

	runtime.add(game)

	var focus = CVarDirectory.new(self, &"focus", "current domain of user attention", UUID.new(PackedByteArray([6,2])))\
			.with([
			CVar.new(&"current", 0, "where is user's attention currently?", Variant.Type.TYPE_INT),
			CVar.new(&"previous", 0, "where did user's current attention come from?", Variant.Type.TYPE_INT),
			CVar.new(&"user_active", true, "is the user paying attention?", Variant.Type.TYPE_BOOL),
			CVar.new(&"window_focused", true, "is the game window currently focused?", Variant.Type.TYPE_BOOL),
			CVar.new(&"window_visible", true, "is the game window currently visible on screen?", Variant.Type.TYPE_BOOL),
			CVar.new(&"last_activity", 0.0, "time since the last input from the user was registered (seconds)?", Variant.Type.TYPE_FLOAT),
			CVar.new(&"inactivity_timeout", 5.0, "what is the time since last input after which the user is declared inactive? (seconds)?", Variant.Type.TYPE_FLOAT),
			#CVar.new(&"options", [&'menu', &'game', &'chat', &'away'], "can the user freely change focus?", Variant.Type.TYPE_BOOL),
			])

	runtime.add(focus)

	var debug = CVarDirectory.new(self, &"debug", "debug cvars",UUID.new(PackedByteArray([7])))

	# DEBUG SWITCHES

	var perf_mon = CVar.new("performance_monitor", false, "performance monitor overlay",\
			Variant.Type.TYPE_BOOL)
	var indicators = CVar.new("indicators", false, "makes debug value indicators visible in-game",\
			Variant.Type.TYPE_BOOL)
	var light_checker = CVar.new("light_checker", false, "enables a lighting checker tool",\
			Variant.Type.TYPE_BOOL)
	var render_mode = CVar.new("render_mode", RenderingServer.VIEWPORT_DEBUG_DRAW_DISABLED,\
			"controls special debugging render modes")
	var screen_fade = CVar.new("screen_fade", false,\
			"enables Screen Fade debug information overlay, 50% opacity and verbose logging")
	var shared_time = CVar.new("shared_time", false, "controls the debug display for the Shared Time module",\
			Variant.Type.TYPE_BOOL)

	var frequency = CVar.new("frequency", 1, "how many times per second should the debug printout be updated?", Variant.Type.TYPE_INT)
	frequency.value_min = 1
	frequency.value_max = 60
	frequency.value_step = 1

	var game_state = CVarDirectory.new(self, "game_state", "settings for debugging state of entities in the game\
 By default only entites marked with a debug flag are listed", UUID.new(PackedByteArray([7,1]))).with([
	CVar.new("enabled", false, "should game state debug be used?", Variant.Type.TYPE_BOOL),
	frequency,
	CVar.new("record", false, "if enabled, game state snapshots will be recorded and saved to a file in user://logs/gamestate_*.txt", Variant.Type.TYPE_BOOL),
	])


	var override = CVarDirectory.new(self, "override", "game state overrides for debugging purposes", UUID.new(PackedByteArray([7,1]))).with(
			CVar.new("spawnpoint", "", "if used, forces client's actor to spawn at a specific spawnpoint identified by label",\
			Variant.Type.TYPE_STRING)
			)

	var fast_load = CVar.new("fast_load", false, "skips flicker suppression and rendering map preview during loading to speed up test cycles", Variant.Type.TYPE_BOOL)

	debug.add(perf_mon)
	debug.add(indicators)
	debug.add(light_checker)
	debug.add(render_mode)
	debug.add(screen_fade)
	debug.add(shared_time)
	debug.add(game_state)
	debug.add(override)
	debug.add(fast_load)


	self.root_dir.add(core)
	self.root_dir.add(user)
	self.root_dir.add(server)
	self.root_dir.add(client)
	self.root_dir.add(other)
	self.root_dir.add(runtime)
	self.root_dir.add(debug)

	# attempt to get user's name form the OS
	var username: String = OS.get_environment("USER")
	if not username:
		username = OS.get_environment("USERNAME")
	if not username: # fallback
		username = "player"
	var display_name = CVar.new(&"display_name", username)

	user.add(display_name)

	var mods = CVarDirectory.new(self, &"mods", "mod-specific cvars", UUID.new(PackedByteArray([5, 1])))
	var maps = CVarDirectory.new(self, &"maps", "map-specific cvars", UUID.new(PackedByteArray([5, 2])))
	var mutators = CVarDirectory.new(self, &"mutators", "mutator-specific cvars", UUID.new(PackedByteArray([5, 3])))

	other.add(mods)
	other.add(maps)
	other.add(mutators)

	var net = CVarDirectory.new(self, &"net", "common network configuration", UUID.new(PackedByteArray([1, 1]))).with(
		CVar.new(&"bind_ip", "*", "IP address all network peers should bind to", Variant.Type.TYPE_STRING),
		#CVar.new(&"bind_ip", "*", "IP address all network peers should bind to", Variant.Type.TYPE_STRING)
	)

	core.add(net)


	var balance = CVarDirectory.new(self, &"balance", "game balance configuration", UUID.new(PackedByteArray([3, 1])))
	var weapons = CVarDirectory.new(self, &"weapons", "weapons balancing")

	balance.add(weapons)
	server.add(balance)

	var tick_rate = CVar.new(&"tick_rate", 10, "server tick rate in Hertz", Variant.Type.TYPE_INT)
	server.add(tick_rate)

	var rl = CVarDirectory.new(self, &"rocket_launcher", "rocket launcher balance")
	var ar = CVarDirectory.new(self, &"assault_rifle", "assault rifle balancing")

	weapons.add(rl)
	weapons.add(ar)

	var bd = CVar.new("base_damage", 40, "rocket launcher base damage")
	var ms = CVar.new("magazine_size", 1, "how many rockets in a mag")
	var rt = CVar.new("reload_time_seconds", 0.6, "magazine reload time in seconds")
	rl.add([bd, ms, rt])

	var ar_bd = CVar.new("base_damage", 15, "assault rifle base damage")
	var ar_ms = CVar.new("magazine_size", 28, "assault rifle magazine size")
	var ar_rpm = CVar.new("rounds_per_minute", 450, "assault rifle RPM  (1/RPM = time per round)")
	var ar_rt = CVar.new("reload_time_seconds", 1.5, "magazine reload time in seconds")
	ar.add([ar_bd, ar_ms, ar_rpm, ar_rt])

	# make sure the tree is ready to answer queries
	self.update_index()
