extends Node
class_name GUI

var services : Dictionary

var game : Game : set = game_changed
var mouse_captured = false: ## TODO this logic should probably be moved higher up the framework (-u)
## In Liblast Legacy I had a global FOCUS enum that could be either GAME, MENU, CONSOLE, CHAT or AFK
## it was used to manage mouse capture state and also show info tags about player's head so that
## team mates could tell why someone isn't moving
## AFK was set by character input when player didn't give any inputs for a while, there was also LAG
## That networking could show when ping and/or packet loss exceeded a specified threshold...
	set(value):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value else Input.MOUSE_MODE_VISIBLE
		mouse_captured = value


func _input(event):
	# Toggle mouse capture
	if Input.is_action_just_pressed("ui_cancel"):
		mouse_captured = ! mouse_captured


func game_changed(new_game: Game):
	if new_game:
		# TODO what?
		print("hey")
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var pop = PopupMenu.new()
		pop.name = new_game.map.name
		pop.add_item("Leave game")
		pop.connect("index_pressed", leave_game)
		%menu.add_child(pop)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func leave_game(selection):
	if selection == 0:
		game.queue_free()


func _init() -> void:
	# wait for services
	if not is_node_ready():
		await ready

	assert(not services.is_empty(), "GUI has no core services available")


	%Console.get_child(0).services = services
	%CVarEditor.get_child(0).services = services

	%Console.get_child(0).request_ready()
	%CVarEditor.get_child(0).request_ready()


#func _ready() -> void:



	#services.Commands.callv_command(_lfa_token, &"_test_core_perms", ["ghghg"])

func _on_play_index_pressed(selection):
	if selection == 0:
		services.Commands.run_command(&"play",\
				["res://addons/liblast_framework/data/maps/test_map.tscn"])
		mouse_captured = true;
	elif selection == 1:
		%Game.show()
	elif selection == 2:
		services.Commands.run_command(&"leave", ["user left the game"])
	elif selection == 3:
		services.Commands.run_command(&"quit", ["-f"])


func _on_user_index_pressed(selection):
	if selection == 0:
		%CharacterConfig.show()
	if selection == 1:
		%CrosshairConfig.show()


func _on_tools_index_pressed(selection) -> void:
	if selection == 0:
		%Console.show()
	if selection == 1:
		%CVarEditor.show()


func _on_network_index_pressed(index: int) -> void:
	match index:
		0: # join server
			services.Commands
		1: # hoxst server
			pass
