extends CoreService
class_name GUI

var _console_lfa_token : PackedByteArray
var _cvar_editor_lfa_token : PackedByteArray

var game : Game : set = game_changed
var mouse_captured = false


func _input(event):
	# Check if the "ui_cancel" action is pressed to toggle mouse capture.
	if Input.is_action_just_pressed("ui_cancel"):
		if mouse_captured:
			mouse_captured = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			mouse_captured = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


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
#
#func _init() -> void:
	#await ready
	#%Console.services = services


func _ready() -> void:
	%Console.get_child(0).services = services
	%CVarEditor.get_child(0).services = services
	%Console.get_child(0)._lfa_token = _console_lfa_token
	%CVarEditor.get_child(0)._lfa_token = _cvar_editor_lfa_token
	%Console.get_child(0).request_ready()
	%CVarEditor.get_child(0).request_ready()

	if services.size() <= 1:
		print("No core services available")
		return

	#services.Commands.callv_command(_lfa_token, &"_test_core_perms", ["ghghg"])

func _on_play_index_pressed(selection):
	if selection == 0:
		services.Commands.callv_command(_lfa_token, &"play", ["res://addons/liblast_framework/data/maps/liblab_map.tscn"])
	if selection == 1:
		%Game.show()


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
