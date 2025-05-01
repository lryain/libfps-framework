## Class handling a console scene, that provides a text-based interface to the framework's
## (and by extension - game's) inner world. Indispensable as a development, debugging and modding tool
class_name Console
extends CanvasLayer

@export var console_input: LineEdit ## Handles user input as well as processing it
@export var console_output: RichTextLabel ## Handles printing text

var visibility_parent: Node = null


func _init() -> void:
	# if there are none, add the console actions
	if InputMap.has_action(&"console_toggle"):
		return
	else:
		InputMap.add_action(&"console_toggle")
		var key = InputEventKey.new()
		key.keycode = KEY_QUOTELEFT

		InputMap.action_add_event(&"console_toggle", key)


func _input(event: InputEvent) -> void:
	#FIXME this does not work in a global context if the parent is a window
	if Input.is_action_just_pressed(&"console_toggle"):
		visibility_parent.visible = ! visibility_parent.visible
		get_viewport().set_input_as_handled()


func command_clear():
	%ConsoleOutput.clear()
	return true


func _ready() -> void:
	# if we're child of a window we should be toggling visibility of that window, not ourselves in it
	var parent: Node = self
	while not visibility_parent:
		parent = parent.get_parent()
		if parent is Window:
			visibility_parent = parent
		elif parent is CanvasLayer:
			visibility_parent = parent
		elif parent is Panel:
			visibility_parent = parent
		elif parent == null:
			break

	# if we failed to find anything suitable, last resort is using self
	if not is_instance_valid(visibility_parent):
		visibility_parent = self

	print("console visibility parent: ", str(visibility_parent))

	visibility_parent.hide() # start the console hidden

	Commands.add_command(&"clear", command_clear, [], 0, "clears the console log")


func _process(_delta: float) -> void:
	console_input.grab_focus()
	console_input.grab_click_focus()


func _on_visibility_changed() -> void:
	console_input.grab_focus()
	console_input.grab_click_focus()


func _on_console_output_draw() -> void:
	# update the animated background to seem like it's scrolling together with the text
	%Background.material.set("shader_parameter/scroll",\
			%ConsoleOutput.get_v_scroll_bar().value / (-35000.0 + 1.0))
