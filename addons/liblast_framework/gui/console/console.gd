## Class handling a console scene, that provides a text-based interface to the framework's
## (and by extension - game's) inner world. Indispensable as a development, debugging and modding tool
class_name Console
extends CoreService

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

	if not is_instance_valid(visibility_parent) or visibility_parent == get_tree().root:
		visibility_parent = self

	# if we failed to find anything suitable, last resort is using self

	print("console visibility parent: ", str(visibility_parent))

	visibility_parent.hide() # start the console hidden

	Commands.add_command(&"clear", command_clear, [], 0, "clears the console log")

	super()


#func _process(_delta: float) -> void:
	#if visibility_parent.visible:
		#console_input.grab_focus()
		#console_input.grab_click_focus()


func _on_visibility_changed() -> void:
	if visibility_parent:
		if visibility_parent.visible:
			console_input.grab_focus()
			console_input.grab_click_focus()

			get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			get_viewport().scaling_3d_scale = 0.333
			#get_viewport().vrs_mode = Viewport.VRS_TEXTURE
			#var vrs_img = Image.new()
			#vrs_img.resize(1,1)

			#- 1×1 = rgb(0, 0, 0)     - #000000
			#- 1×2 = rgb(0, 85, 0)    - #005500
			#- 2×1 = rgb(85, 0, 0)    - #550000
			#- 2×2 = rgb(85, 85, 0)   - #555500
			#- 2×4 = rgb(85, 170, 0)  - #55aa00
			#- 4×2 = rgb(170, 85, 0)  - #aa5500
			#- 4×4 = rgb(170, 170, 0) - #aaaa00
			#- 4×8 = rgb(170, 255, 0) - #aaff00 - Not supported on most hardware
			#- 8×4 = rgb(255, 170, 0) - #ffaa00 - Not supported on most hardware
			#- 8×8 = rgb(255, 255, 0) - #ffff00 - Not supported on most hardware
#
			#vrs_img.fill(Color("#000000"))
			#var vrs_tex = ImageTexture.create_from_image(vrs_img)
			#get_viewport().vrs_texture = vrs_tex
			#get_viewport().vrs_update_mode = Viewport.VRS_UPDATE_ALWAYS
			Engine.max_fps = 30
			#get_viewport().get_texture()

		else:
			#get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_
			get_viewport().scaling_3d_scale = 1.0
			Engine.max_fps = 0
			#get_viewport().vrs_mode = Viewport.VRS_DISABLED


func _on_console_output_draw() -> void:
	# update the animated background to seem like it's scrolling together with the text
	%Background.material.set("shader_parameter/scroll",\
			%ConsoleOutput.get_v_scroll_bar().value / (-35000.0 + 1.0))
