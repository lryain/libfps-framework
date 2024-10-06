class_name Console
extends CanvasLayer

@export var console_input: LineEdit
@export var console_output: RichTextLabel

var services : Dictionary

var _lfa_token : PackedByteArray

var list = []


func _init():
	await ready
	console_input.services = services
	console_input._lfa_token = _lfa_token


func _ready():
	var lf_perms_user_only : int =\
			Core.LFPermissionFlags.LFP_USER_READ +\
			Core.LFPermissionFlags.LFP_USER_WRITE

	if services.is_empty():
		return
	services.Commands.add_command(_lfa_token, "clear", lf_perms_user_only, clear)


func clear():
	console_output.clear()
