class_name ConsoleInput
extends LineEdit

@export var console_output : RichTextLabel

var services: Dictionary
var _lfa_token : PackedByteArray
var command_output


func _on_text_submitted(new_text):
	for command in services.Commands.commands:
		if new_text.begins_with(command):
			console_output.append_text("\n[color=b0ffb0]> %s[/color]\n" % new_text)
			command_output = Commands.run_command(_lfa_token, new_text)
			if command_output:
				console_output.append_text("\n[i][color=#b0b0b0]\t%s[/color][/i]" % str(command_output))

		else:
			## send a radio message!!
			## TODO!
			pass

	var cvar = services.CVars.find_cvar(new_text)
	if cvar is CVar:
		console_output.newline()
		console_output.append_text(cvar.cvar_name + " = " + str(cvar.value))


	text = "" # clear the console input
