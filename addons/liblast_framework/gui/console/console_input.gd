extends LineEdit

var services: Dictionary
var _lfa_token : PackedByteArray

func _on_text_submitted(new_text):
	for command in services.Commands.commands:
		if new_text.begins_with(command):
			Commands.run_command(_lfa_token, new_text)
		else:
			## send a radio message!!
			## TODO!
			pass
			
	text = ""
