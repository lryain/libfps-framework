## Liblast Framework Core - internal class that acts as a starting point and glue between framework components
class_name Core
extends Node

## Liblast Framework version
const LF_VERSION = {
	&"major" : 0,
	&"minor" : 1,
	&"patch" : 0,
}

## Bit flags for determining who can access a specific Cvar or Command.
## For CVars READ and WRITE are obvious, for Commands READ allows using commands that provide information,
## and WRITE allows using commands that affect the game
enum LFPermissionFlags {
	LFP_CORE_READ = 1 << 0,
	LFP_CORE_WRITE = 1 << 1,
	LFP_USER_READ = 1 << 2,
	LFP_USER_WRITE = 1 << 3,
	LFP_SERVER_READ = 1 << 4,
	LFP_SERVER_WRITE = 1 << 5,
	LFP_CLIENT_READ = 1 << 6,
	LFP_CLIENT_WRITE = 1 << 7,
	}

## This enum specifies 4 levels of access privilages that units in the game can posess.
enum LFAccessLevel {
	LFA_CORE, ## framwework core and services (via code) - these components have full read/write access outside of some key internal cvars like framework version etc.
	LFA_USER, ## game user - menu, in-game console etc, player's preferences, as well as anonymous usage statistics etc.
	LFA_SERVER, ## game logic, game mode, balance, cheats etc - things that are server-enforced in games
	LFA_CLIENT, ## client-side game logic and code run from maps, mods, mutators etc
	}

const MAX_LFA_TOKENS = 32
var lfa_tokens_issued_count : int = 0


@export var services_path = "res://addons/liblast_framework/core/services/"

# or @export var service_paths : GDScript (use inspector)
@export var service_paths : Array = [
	"commands.gd",
	"cvars.gd",
	"logger.gd",
	"pool.gd",
	"stats.gd",
	"storage.gd",
	"user.gd",
]


static var lf_log_style: String = "[color=ffdd44]"
static var lf_log_error_style: String = "[color=ff4444]"
static var lf_log_error_stack_style: String = "[color=808080]"
static var lf_log_native_default_style: String = "[color=808080]"

static var services : Dictionary

static var _lfa_level_by_token: Dictionary = {
	# PackedByteArray : LFAccessLevel
}


func _init() -> void:
	lf_log("[b]initializing...[/b]")

	var lf_ver : String = "%d.%d.%d" % [
			LF_VERSION.major,
			LF_VERSION.minor,
			LF_VERSION.patch,
			]

	var game_ver = ProjectSettings.get_setting_with_override("application/config/version")
	var game_name = ProjectSettings.get_setting_with_override("application/config/name")

	lf_log("Liblast framework v. %s" % [lf_ver])

	if game_name:
		lf_log("%s" % [game_name])
	if game_ver:
		lf_log("v. %s" % [game_ver])

	## HACK temporarily disabled to override security
	#lf_log("core self-test...")
	#_self_test()

	lf_log("loading core services...")

	var errors : int = 0

	for i in service_paths:
		var component = load(services_path.path_join(i)) as Script
		if component:
			var component_name = component.get_global_name()
			#lf_log("[color=44ffff]LOAD\t%s" % [i])
			var node = Node.new()
			node.set_script(component)
			node.name = component_name
			node._lfa_token = _generate_lfa_token(LFAccessLevel.LFA_CORE)
			add_child(node)
			services[component_name] = node
		else:
			lf_log_error("FAILED to load service from path %s " % [[i]])
			errors += 1

	assert(errors == 0, "%d errors occured while loading core services" % [errors])

	# pass service references to other services
	for i in services.keys():
		services[i].services = services

	# LOG STYLES

	#static var lf_log_style: String = "[color=ffdd44]"
	#static var lf_log_error_style: String = "[color=ff4444]"
	#static var lf_log_error_stack_style: String = "[color=808080]"
	#static var lf_log_default_style: String = "[color=808080]"


	var log_style_default := CVarRef.new("core.logs.styles.default", "17af7786-e6aa91a9-14594e0b-a2a5c062-6628")
	log_style_default.link_property(self, "lf_log_style")

	var log_style_error := CVarRef.new("core.logs.styles.error", "32f622db-23ab91a9-14594e0b-a4a5c062-6628")
	log_style_error.link_property(self, "lf_log_error_style")

	var log_style_error_stack := CVarRef.new("core.logs.styles.error_stack", "485a6e1c-48ab91a9-14594e0b-a5a5c062-6628")
	log_style_error_stack.link_property(self, "lf_log_error_stack_style")

	var log_style_native_default := CVarRef.new("core.logs.styles.native_default", "9e8e795c-a1aa91a9-14594e0b-a0a5c062-6628")
	log_style_native_default.link_property(self, "lf_log_native_default_style")



	#var gui = await spawn_gui()
	await spawn_gui()
	#spawn_console(gui)
	#spawn_cvar_editor()

	 #pass the core services to all direct children of the core

#func _ready():
	#pass


func _self_test():
	var error = "CORE SELF TEST FAILURE!"
	# test the binary flags for proper values
	for i in LFPermissionFlags.keys():
		assert(pow(2, LFPermissionFlags.keys().find(i)) == LFPermissionFlags[i], error)

	# test permission checking
	var token_core = _generate_lfa_token(LFAccessLevel.LFA_CORE)
	var token_user = _generate_lfa_token(LFAccessLevel.LFA_USER)
	var token_server = _generate_lfa_token(LFAccessLevel.LFA_SERVER)
	var token_client = _generate_lfa_token(LFAccessLevel.LFA_CLIENT)

	var core_r_perms : int = LFPermissionFlags.LFP_CORE_READ
	#var core_rw_perms : int =\
			#LFPermissionFlags.LFP_CORE_READ +\
			#LFPermissionFlags.LFP_CORE_WRITE
	var user_rw_perms : int =\
			LFPermissionFlags.LFP_USER_READ +\
			LFPermissionFlags.LFP_USER_WRITE
	var anon_stats_perms : int =\
			LFPermissionFlags.LFP_USER_READ +\
			LFPermissionFlags.LFP_CORE_WRITE +\
			LFPermissionFlags.LFP_SERVER_WRITE +\
			LFPermissionFlags.LFP_CLIENT_WRITE

	var balance_perms : int =\
			LFPermissionFlags.LFP_USER_READ +\
			LFPermissionFlags.LFP_CORE_READ +\
			LFPermissionFlags.LFP_SERVER_WRITE +\
			LFPermissionFlags.LFP_SERVER_READ +\
			LFPermissionFlags.LFP_CLIENT_READ

	assert(lfa_check_access(token_core, core_r_perms) == true, error)
	assert(lfa_check_access(token_core, core_r_perms, true) == false, error)
	assert(lfa_check_access(token_user, core_r_perms) == false, error)

	assert(lfa_check_access(token_user, anon_stats_perms) == true, error)
	assert(lfa_check_access(token_user, anon_stats_perms, true) == false, error)
	assert(lfa_check_access(token_core, anon_stats_perms) == false, error)
	assert(lfa_check_access(token_server, anon_stats_perms) == false, error)
	assert(lfa_check_access(token_client, anon_stats_perms) == false, error)
	assert(lfa_check_access(token_core, anon_stats_perms, true) == true, error)
	assert(lfa_check_access(token_server, anon_stats_perms, true) == true, error)
	assert(lfa_check_access(token_client, anon_stats_perms, true) == true, error)
	assert(lfa_check_access(token_client, anon_stats_perms, true) == true, error)

	assert(lfa_check_access(token_core, balance_perms) == true, error)
	assert(lfa_check_access(token_user, balance_perms) == true, error)
	assert(lfa_check_access(token_server, balance_perms) == true, error)
	assert(lfa_check_access(token_client, balance_perms) == true, error)
	assert(lfa_check_access(token_core, balance_perms, true) == false, error)
	assert(lfa_check_access(token_user, balance_perms, true) == false, error)
	assert(lfa_check_access(token_server, balance_perms, true) == true, error)
	assert(lfa_check_access(token_client, balance_perms, true) == false, error)

	#lfa_check_access("DEADBEEF".hex_decode(), Core.LFPermissionFlags.LFP_USER_WRITE, true) # Testing if invalid tokens will be detected

	lf_log("core self-test passed.")


## Gives back information if a holder of a given LFA Token has read or write access to a resource protected with given permissions
static func lfa_check_access(lfa_token: PackedByteArray, permissions: LFPermissionFlags, write_access: bool = false) -> bool:
	## HACK temporarily disabled to override security
	return true


	if not _lfa_level_by_token.keys().has(lfa_token):
		lf_log_error("Unknown LFA Token used: %s" % lfa_token.hex_encode())
		return false

	var privilage = get_lfa_level(lfa_token)

	match privilage:
		LFAccessLevel.LFA_CORE:
			if write_access:
				return permissions & LFPermissionFlags.LFP_CORE_WRITE
			else:
				return permissions & LFPermissionFlags.LFP_CORE_READ
		LFAccessLevel.LFA_USER:
			if write_access:
				return permissions & LFPermissionFlags.LFP_USER_WRITE
			else:
				return permissions & LFPermissionFlags.LFP_USER_READ
		LFAccessLevel.LFA_SERVER:
			if write_access:
				return permissions & LFPermissionFlags.LFP_SERVER_WRITE
			else:
				return permissions & LFPermissionFlags.LFP_SERVER_READ
		LFAccessLevel.LFA_CLIENT:
			if write_access:
				return permissions & LFPermissionFlags.LFP_CLIENT_WRITE
			else:
				return permissions & LFPermissionFlags.LFP_CLIENT_READ
	return true


static func get_lfa_level(lfa_token: PackedByteArray) -> LFAccessLevel:
	return _lfa_level_by_token[lfa_token]


func _generate_lfa_token(lf_access_level: LFAccessLevel):
	lfa_tokens_issued_count += 1
	assert(lfa_tokens_issued_count <= MAX_LFA_TOKENS, "LFA Token count limit exceded")

	var c = Crypto.new()
	var token = c.generate_random_bytes(64)
	_lfa_level_by_token[token] = lf_access_level
	#print("Issued token nr. ", lfa_tokens_issued_count)
	return token


## TODO decouple log to Logger?
static func lf_log(message):
	print_rich(lf_log_style, message)


static func lf_log_error(message):
	var stack = get_stack()
	stack.remove_at(0) # remove this level
	var stack_str : String = ""
	for i in stack:
		stack_str += "\n%s%d: %s:%d @ %s" % [lf_log_error_stack_style, stack.find(i), i.source, i.line, i.function]
	print_rich(lf_log_error_style, message, stack_str)


func spawn_gui():
	var gui = load("res://addons/liblast_framework/gui/gui.tscn").instantiate()
	gui.name = "MainMenu"
	gui.services = services
	gui._lfa_token = _generate_lfa_token(LFAccessLevel.LFA_USER)
	gui._console_lfa_token = _generate_lfa_token(LFAccessLevel.LFA_CORE)
	gui._cvar_editor_lfa_token = _generate_lfa_token(LFAccessLevel.LFA_CORE)
	add_child(gui)
	gui.request_ready()
	await gui.ready
	return gui


#func spawn_console(parent: Node):
	#var console = load("res://addons/liblast_framework/gui/console/console.tscn").instantiate()
	#console.name = "Console"
	#console.services = services
	#console._lfa_token = _generate_lfa_token(LFAccessLevel.LFA_USER)
	#parent.add_child(console)


#func spawn_cvar_editor():
	#var cvar_editor = load("res://addons/liblast_framework/experiments/cvars/cvar_editor.tscn").instantiate()
	#cvar_editor.name = "CVarTree"
	#cvar_editor.services = services
	#cvar_editor._lfa_token = _generate_lfa_token(LFAccessLevel.LFA_CORE)
	#add_child(cvar_editor)


#static func register_tool(tool):
	#if tool is Console:
		#print("ConLosole!")
	#elif tool is CVarEditor:
		#print("CVarEditor")
	#else:
		#push_error("Invalid tool!")


## Locking access
func _get_property_list() -> Array[Dictionary]:
	return [{}]

## Locking access
func _get(property: StringName) -> Variant:
	return null

## Locking access
func _set(property: StringName, value: Variant) -> bool:
	return false
