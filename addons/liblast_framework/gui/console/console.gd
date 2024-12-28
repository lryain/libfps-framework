class_name Console
extends CanvasLayer

const MAX_INIT_WAIT_FRAMES : int = 4

@export var console_input: LineEdit
@export var console_output: RichTextLabel

var services : Dictionary:
	set(value):
		services = value
		console_input.services

var _lfa_token : PackedByteArray:
	set(value):
		_lfa_token = value
		console_input._lfa_token = _lfa_token


func _ready():
	# wait for services to arrive
	var frames = 0
	while services.is_empty() or frames >= MAX_INIT_WAIT_FRAMES:
		frames += 1
		await get_tree().process_frame

	#Core.lf_log("%s waited %d frames to get services" % [self.get_script().get_global_name(), frames])
	assert(not services.is_empty(), "Console has no access to services")

	console_input.services = services
	console_input._lfa_token = _lfa_token

	var lf_perms_user_only : int =\
			Core.LFPermissionFlags.LFP_USER_READ +\
			Core.LFPermissionFlags.LFP_USER_WRITE

	# register a console-specific command with Commands core service
	services.Commands.add_command(_lfa_token, "clear", lf_perms_user_only, clear)



func clear():
	console_output.clear()
