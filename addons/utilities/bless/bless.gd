class_name Bless
extends SceneTree

# Script configuration
var script_dir: String = get_script_path()
var is_headless: bool = OS.has_feature("headless")
#var test_path = script_dir + "/profiles"

# Script dependencies
var profile: BlessProfile
var project_dir
var logger = Logger.new()
var export = false

# Get the script's path and initialize dependencies
func get_script_path() -> String:
	if is_headless:
		var executable_path = OS.get_executable_path().get_base_dir()
		return executable_path.path_join("bless.gd")
	else:
		return get_script().resource_path.get_base_dir()

func _init():
	project_dir = DirAccess.open("res://")
	# Load profile based on context
	var profile_path = script_dir.path_join("profiles/default_profile.tres")
	profile = load(profile_path) as BlessProfile
	
	if is_headless:
		_process_command_line()
	else:
		_initialize_editor()

func _process_command_line():
	var args = OS.get_cmdline_args()
	# Trim unwanted args passed to godot executable
	for arg in Array(args):
		args.remove_at(0)
		if "bless.gd" in arg:
			break
	
	for arg in args:
		var key = arg.to_lower()
		match key:
			"export":
				export = true
			_:
				logger.indent()
				logger.info("incorrect argument: " + key)
	
	if export:
		_export_game_definition()

func _initialize_editor():
	logger.indent()
	logger.info("Running inside Godot editor")
	# Add any editor-specific initialization here

func _export_game_definition():
	logger.indent()
	logger.info("exporting...")
	logger.indent()
	
	var game_definition = {}
	
	game_definition["game"] = {
		"name": profile.game,
		"project_id": ProjectSettings.get("bless/project_uuid"),
		"version": ProjectSettings.get_setting("application/config/version"),
		"engine": profile.game_engine,
		"engine_version": Engine.get_version_info()["build"]
	}
	
	game_definition["classes"] = read_scripts_from_profile()
	BlessUtility.store_json(game_definition, test_path)

func map_custom_classes():
	var class_map = []
	for classification in ProjectSettings.get_global_class_list():
		class_map.append(classification)
	return class_map

func read_scripts_from_profile():
	var classes = {}

	for script_file in profile.scripts:
		var is_base_script = script_file.get_base_script() == null
		var is_tool = script_file.is_tool()
		var class_reference = script_file.get_global_name()

		if not classes.has(class_reference):
			classes[class_reference] = []

		var fabricated_class = ClassFactory.create(class_reference)
		
		for property in script_file.get_script_property_list():
			var property_name = property.name
			var property_hint = property.hint_string
			var default_value = fabricated_class.get(property_name)
			var property_type = type_string(typeof(default_value))
			var usage = property.usage
			
			if usage & PROPERTY_USAGE_DEFAULT == PROPERTY_USAGE_DEFAULT:
				classes[class_reference].append({
					"name": property_name,
					"type": property_type,
					"hint": property_hint,
					"default": default_value,
				})

	logger.info(ProjectSettings.globalize_path("res://"))
	logger.indent()
	logger.info("export completed.")
	return classes

# Helper function to convert type to string (you'll need to implement this)
func what_type(type_id: int) -> String:
	match type_id:
		TYPE_NIL: return "null"
		TYPE_BOOL: return "bool"
		TYPE_INT: return "int"
		TYPE_FLOAT: return "float"
		TYPE_STRING: return "String"
		TYPE_VECTOR2: return "Vector2"
		TYPE_VECTOR3: return "Vector3"
		# Add other types as needed
		_: return "variant"
