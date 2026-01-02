extends Node
class_name GUI

#var services : Dictionary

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
	%play["item_1/disabled"] = value # setup game
	%play["item_2/disabled"] = not value # leave
	if value:
		Log.log("GUI: freeing background scene")
		var bg_scene = %Background.get_child(0)
		if is_instance_valid(bg_scene):
			bg_scene.queue_free()
		else:
			push_error("GUI: failed freeing background scene! Nothing to free!")
	else:
		Log.log("GUI: instantiating background scene")

		_background_scene = ResourceLoader.load_threaded_get(background_scene_file_path)
		if is_instance_valid(_background_scene):
			var background_scene_instance = _background_scene.instantiate()
			%Background.call_deferred("add_child", background_scene_instance)
			Log.log(["GUI: instanited background scene: ", background_scene_instance])
		else:
			push_error("GUI: failed to instantiate background scene!")


func _ready():
	ResourceLoader.load_threaded_request(background_scene_file_path, "", true, ResourceLoader.CACHE_MODE_REUSE)
	game_is_active_cvr.setter = _on_game_is_active_changed
	# trigger the setter - otherwise games started right away might unnecessarily have to load/unload the bg scene
	#game_is_active_cvr.setter.call(game_is_active_cvr.value)

#func _init():
	#pass


func _input(event):
	# Toggle mouse capture
	if Input.is_action_just_pressed("ui_cancel"):
		mouse_captured = ! mouse_captured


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


func leave_game(selection):
	Commands.run_command(&"leave", ["user left the game"])


func _on_play_index_pressed(selection):
	if selection == 0:
		Commands.run_command(&"host", ["movement_park"])
		mouse_captured = true;
	elif selection == 1:
		%Game.show()
	elif selection == 2:
		Commands.run_command(&"leave", ["user left the game"])
	elif selection == 3:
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
