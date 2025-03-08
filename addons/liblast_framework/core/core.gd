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


var service_paths : Array = [
	"commands.gd",
	"cvars.gd",
	"logger.gd", # STUB
	"pool.gd", # STUB
	"stats.gd", # STUB
	"storage.gd", # STUB
	"user.gd", # STUB
]

static var services : Dictionary

@export var entry_point_scene: PackedScene


func _init() -> void:
	print_rich("[b]initializing...[/b]")

	var lf_ver : String = "%d.%d.%d" % [
			LF_VERSION.major,
			LF_VERSION.minor,
			LF_VERSION.patch,
			]

	var game_ver = ProjectSettings.get_setting_with_override("application/config/version")
	var game_name = ProjectSettings.get_setting_with_override("application/config/name")

	print("Liblast framework v. %s" % [lf_ver])

	if game_name:
		print("%s" % [game_name])
	if game_ver:
		print("v. %s" % [game_ver])

	print("loading core services...")

	var errors : int = 0

	for i in service_paths:
		var component = load(services_path.path_join(i)) as Script
		if component:
			var component_name = component.get_global_name()
			var node = Node.new()
			node.set_script(component)
			node.name = component_name
			add_child(node)
			services[component_name] = node
		else:
			push_error("FAILED to load service from path %s " % [[i]])
			errors += 1

	assert(errors == 0, "%d errors occured while loading core services" % [errors])

	# pass service references to other services
	for i in services.keys():
		services[i].services = services

	await ready
	start_game()


## instantiates the main scene of the game under core
func start_game():
	var entry_point = entry_point_scene.instantiate()
	entry_point.services = services
	add_child(entry_point)
