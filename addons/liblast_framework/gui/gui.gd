extends CanvasLayer
class_name GUI

#var services : Dictionary

@onready var current_focus := CVarRef.new("runtime.focus.current", null, Focus.Target.MENU)

var game: Node3D:
	set = _set_game
var mouse_captured = false: ## TODO this logic should probably be moved higher up the framework (-u)
## In Liblast Legacy I had a global FOCUS enum that could be either GAME, MENU, CONSOLE, CHAT or AFK
## it was used to manage mouse capture state and also show info tags about player's head so that
## team mates could tell why someone isn't moving
## AFK was set by character input when player didn't give any inputs for a while, there was also LAG
## That networking could show when ping and/or packet loss exceeded a specified threshold...
	set(value):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value else Input.MOUSE_MODE_VISIBLE
		mouse_captured = value

@onready var background: CanvasLayer = $Background
@export var background_scene_file_path: String

var _background_scene: PackedScene

@onready var game_is_active_cvr := CVarRef.new("runtime.game.is_active", null, false)


func _on_game_is_active_changed(value: bool):
	%play["item_0/disabled"] = value # play
	#%play["item_1/disabled"] = value # setup game
	%play["item_1/disabled"] = not value # leave
	if value:
		_free_background_scene()
	else:
		_instantiate_background_scene()


func _free_background_scene():
	Log.log("GUI: freeing background scene")
	var bg_scene = %Background.get_child(0)
	if is_instance_valid(bg_scene):
		bg_scene.queue_free()
	else:
		push_error("GUI: failed freeing background scene! Nothing to free!")


func _instantiate_background_scene():
	Log.log("GUI: instantiating background scene")
	_background_scene = ResourceLoader.load_threaded_get(background_scene_file_path)
	if not is_instance_valid(_background_scene):
		push_error("GUI: failed to load background scene! Falling back to simple load call...")
		_background_scene = load(background_scene_file_path)
	if not is_instance_valid(_background_scene):
		push_error("GUI: fallback failed - can't load _background_scene from path \"%s\"" % background_scene_file_path)
		return false

	var background_scene_instance = _background_scene.instantiate()
	%Background.call_deferred("add_child", background_scene_instance)
	Log.log(["GUI: instantiated background scene: ", background_scene_instance])


func _ready():
	ResourceLoader.load_threaded_request(background_scene_file_path, "", true, ResourceLoader.CACHE_MODE_REUSE)

	game_is_active_cvr.setter = _on_game_is_active_changed
	current_focus.setter = _on_current_focus_changed
	
	await get_tree().process_frame
	
	if not game_is_active_cvr.value:
		_instantiate_background_scene()


func _on_current_focus_changed(new_focus_target: Focus.Target) -> void:
	if not get_node_or_null("%Menu"):
		await get_tree().process_frame
	%Menu.visible = new_focus_target == Focus.Target.MENU


func _set_game(new_game: Node3D):
	game = new_game
	if new_game:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var pop = PopupMenu.new()
		pop.name = new_game.map.name
		pop.add_item("Leave game")
		pop.connect("index_pressed", leave_game)
		%menu.add_child(pop)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _input(event):
	# Toggle menu
	if Input.is_action_just_pressed("menu"):
		Focus.toggle_menu()


func leave_game(selection):
	Commands.run_command(&"leave", ["user left the game"])


func _on_play_index_pressed(selection):
	if selection == 0:
		Commands.run_command(&"host", ["drill"])
		mouse_captured = true;
	#elif selection == 1:
		#%Game.show()
	elif selection == 1:
		Commands.run_command(&"leave", ["user left the game"])
	elif selection == 2:
		Commands.run_command(&"quit", ["-f"])


func _on_user_index_pressed(selection):
	if selection == 0:
		%CharacterConfig.show()
	if selection == 1:
		%CrosshairConfig.show()


func _on_tools_index_pressed(selection) -> void:
	if selection == 0:
		Commands.run_command(&"console", [])
	if selection == 1:
		%CVarEditor.show()
	if selection == 2:
		%PackageTools.show()


func _on_network_index_pressed(index: int) -> void:
	match index:
		0: # join server
			pass
		1: # host server
			pass


func _on_console_go_back_requested() -> void:
	pass # Replace with function body.


func _on_game_status_changed(what):
	Log.log("GUI: game status changed", Log.Type.INFO)
