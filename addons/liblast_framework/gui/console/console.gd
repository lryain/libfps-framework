## Class handling a console scene, that provides a text-based interface to the framework's
## (and by extension - game's) inner world. Indispensable as a development, debugging and modding tool
class_name Console
extends CoreService

@export var console_input: LineEdit ## Handles user input as well as processing it
@export var console_output: RichTextLabel ## Handles printing text

var visibility_parent: Node = null

#var shell_current_path: String = "res://"

var shell_dir_access: DirAccess


func _init() -> void:
	process_mode == ProcessMode.PROCESS_MODE_ALWAYS
	# if there are none, add the console actions
	if InputMap.has_action(&"console_toggle"):
		return
	else:
		InputMap.add_action(&"console_toggle")
		var key = InputEventKey.new()
		key.keycode = KEY_QUOTELEFT

		InputMap.action_add_event(&"console_toggle", key)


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

	if not is_instance_valid(visibility_parent) or visibility_parent == get_tree().root:
		visibility_parent = self

	# if we failed to find anything suitable, last resort is using self

	#print("console visibility parent: ", str(visibility_parent))

	visibility_parent.hide() # start the console hidden

	Commands.add_command(&"clear", command_clear, [], 0, "clears the console log")

	Commands.add_command(&"ls", command_ls, ["directory path"], 0, "lists directory contents")
	Commands.add_command(&"cd", command_cd, ["directory path"], 1, "changes current directory")
	Commands.add_command(&"pwd", command_pwd, 0, 0, "prints working directory path")
	Commands.add_command(&"console", command_console, ["visible"], 0, "toggles or sets console visibility")

	shell_dir_access = DirAccess.open("res://")

	super()


func toggle_console():
	if CVars.get_cvar_from_path("runtime.focus.current").value == Focus.Target.CONSOLE:
		Focus.change_back()
		get_viewport().set_input_as_handled()
	else:
		Focus.change(Focus.Target.CONSOLE)
		get_viewport().set_input_as_handled()
	update_console_visibility()


func update_console_visibility():
	visibility_parent.visible = CVars.get_cvar_from_path("runtime.focus.current").value == Focus.Target.CONSOLE


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed(&"console_toggle"):
		toggle_console()




func _unhandled_key_input(event: InputEvent) -> void:
	if not visibility_parent.visible:
		return
	if %ConsoleInput.has_focus():
		return
	if event.is_action("ui_down") or event.is_action("ui_up"):
		return

	%ConsoleInput.grab_focus()
	%ConsoleInput.grab_click_focus()

	%ConsoleInput.edit()
	Log.log("Replaying unhandled key input to ConsoleInput")


func _on_visibility_changed() -> void:
	if visibility_parent:
		if visibility_parent.visible:
			console_input.grab_focus()
			console_input.grab_click_focus()

			get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			get_viewport().scaling_3d_scale *= 0.33

			Engine.max_fps = 30

		else:
			get_viewport().scaling_3d_scale = ProjectSettings.get_setting("rendering/scaling_3d/scale")
			get_viewport().scaling_3d_mode = ProjectSettings.get_setting("rendering/scaling_3d/mode")
			Engine.max_fps = ProjectSettings.get_setting("application/run/max_fps")


func _on_console_output_draw() -> void:
	# update the animated background to seem like it's scrolling together with the text
	%Background.material.set("shader_parameter/scroll",\
			%ConsoleOutput.get_v_scroll_bar().value / (-35000.0 + 1.0))

#
#func console_set_visibility(visible: bool) -> void:
	#visibility_parent.visible = visible


func command_clear():
	%ConsoleOutput.clear()
	return true


func command_ls(path: String = "") -> bool:
	var ls_path = path
	if ls_path.is_empty():
		path = shell_dir_access.get_current_dir()

	if not shell_dir_access.dir_exists(ls_path):
		Log.log("cd: invalid directory \"%s\"" % [path], Log.Type.ERROR)
		return false

	var dirs = shell_dir_access.get_directories_at(path)
	var files = DirAccess.get_files_at(path)
	#var files = ResourceLoader.list_directory(path)
	Log.log(["[color=60FFFF]", dirs, "[/color]"], Log.Type.PASSTHROUGH)
	Log.log(["[color=D0F040]", files, "[/color]"], Log.Type.PASSTHROUGH)
	return true


func command_pwd() -> bool:
	Log.log(shell_dir_access.get_current_dir(), Log.Type.INFO)
	return true


func command_cd(path: String = "") -> bool:
	var err = shell_dir_access.change_dir(path)
	if err == OK:
		return true
	else:
		Log.log("cd: invalid directory \"%s\" (%s)" % [path, error_string(err)], Log.Type.ERROR)
		return false


func command_console(visible: Variant = null) -> bool:
	if visible == null:
		toggle_console()
		return true
	elif str_to_var(visible) is bool:
		if visible == true:
			Focus.change(Focus.Target.CONSOLE)
			return true
		elif CVars.get_cvar_from_path("runtime.focus.current").value == Focus.Target.CONSOLE:
			Focus.change_back()
			return true
		else:
			push_error("Console: attempting to set focus to console, but it's already there!")
			return false
	else:
		push_error("\"console\" Command can't process argument: ", visible)
		return false


func _on_console_suggestions_visibility_changed() -> void:
	## Ensures the ConsoleSuggestions container always follows the visibility of the SuggestionsItemList
	%SuggestionsContainer.visible = %ConsoleSuggestions.visible
