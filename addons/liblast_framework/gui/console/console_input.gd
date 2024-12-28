class_name ConsoleInput
extends LineEdit

@export var console_output : RichTextLabel

var services: Dictionary
var _lfa_token : PackedByteArray
var command_output : String

func _on_text_submitted(new_text):
	for command in services.Commands.commands:
		if new_text.begins_with(command):
			console_output.append_text("[color=b0ffb0]> %s[/color]" % new_text)
			command_output = str(Commands.run_command(_lfa_token, new_text))
			if not command_output.is_empty():
				console_output.append_text("[i][color=#b0b0b0]\t%s[/color][/i]" % command_output)
		else:
			## send a radio message!!
			## TODO!
			pass

	text = ""
