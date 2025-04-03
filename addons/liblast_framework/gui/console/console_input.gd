class_name ConsoleInput
extends LineEdit

@export var console_output : RichTextLabel

var services: Dictionary

var item_icons = {
	"cvar" : preload("res://addons/liblast_framework/gui/cvar_editor/cvar_icon.tres"),
	"command" : preload("res://addons/liblast_framework/gui/cvar_editor/command_icon.tres"),
	"cvartree" : preload("res://addons/liblast_framework/gui/cvar_editor/cvartree_icon.tres"),
	"cvardir" : preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_closed_icon.tres"),
	"cvardir_empty" : preload("res://addons/liblast_framework/gui/cvar_editor/cvardir_closed_empty_icon.tres"),
}

var active_suggestion: Dictionary


func _input(event: InputEvent) -> void:
	# is the user requesting a suggestion?
	if event.is_action_pressed("console_suggest"):
		get_tree().root.set_input_as_handled()
		var suggestions = suggest(text)
		if suggestions.is_empty():
			%ConsoleSuggestions.hide()
		else:
			%ConsoleSuggestions.clear()
			for suggestion in suggestions:
				var icon : Texture2D = item_icons[suggestion.type]
				%ConsoleSuggestions.add_item(suggestion.name, icon)
				var item_index = %ConsoleSuggestions.get_item_count() - 1
				%ConsoleSuggestions.set_item_metadata(item_index, suggestion)
			%ConsoleSuggestions.show()
			%ConsoleSuggestions.select(0)
	# if there are no available suggestions, the rest is not relevant
	if not %ConsoleSuggestions.visible:
		return

	if event.is_action_pressed("ui_cancel"):
		%ConsoleSuggestions.hide()
		self.grab_focus()
		return

	if event.is_action_pressed("ui_text_caret_up") or\
			event.is_action_pressed("ui_text_caret_down"):
		%ConsoleSuggestions.grab_focus()
		#Input.parse_input_event(event)
		return

	# is the user accepting a selected suggestion?
	if event.is_action_pressed("ui_text_caret_right") or\
			event.is_action_pressed("ui_accept"):
		get_tree().root.set_input_as_handled()
		text = str(\
				%ConsoleSuggestions.get_item_text(%ConsoleSuggestions.get_selected_items()[0]))
		caret_column = text.length()
		active_suggestion = %ConsoleSuggestions.get_item_metadata(%ConsoleSuggestions.get_selected_items()[0])
		#%ConsoleSuggestion.text = ""
		%ConsoleSuggestions.hide()
		self.grab_focus()
		return


func _ready() -> void:
	%ConsoleSuggestions.hide()


func suggest(prompt: String) -> Array:

	var matches = []
	matches.append_array(services.Commands.find_commands_from_string(prompt))
	matches.append_array(services.CVars.find_cvar_paths_from_string(prompt))

	matches.sort_custom(func(a,b): return true if a.score > b.score else false)

	return matches

func _on_text_submitted(new_text: String):
	if new_text.strip_edges().is_empty():
		clear()
		return

	Logger.log("\n[color=b0ffb0]> %s[/color]\n" % new_text)
	var command_output = Commands.run_command_from_string(new_text)

	if command_output != null:
		#print("Command output is: ")
		#console_output.newline()
		Logger.log("[i][color=#b0b0b0]\t%s[/color][/i]" % str(command_output), Logger.MessageType.PASSTHROUGH)
		clear()
		return

	# the prompt doesn't match any commands, so must be a CVar

	# extract a parameter after cvar path if there is one, otherwise set it to null
	var new_value_str = new_text.get_slice(" ", 1) if new_text.findn(" ") > 0 else null
	var cvar = services.CVars.get_cvar_from_path(new_text.get_slice(" ", 0))


	if not is_instance_valid(cvar):
		# Such a CVar doesn't exist
		return

	#console_output.newline()
	if cvar is CVar:
		if new_value_str is String and typeof(str_to_var(new_value_str)) == cvar.value_type:
			cvar.value = new_value_str # CVar class will convert the string to var itself
			Logger.log("changed to: [i][color=#b0f080]%s[/color][/i]" %\
					[var_to_str(cvar.value)], Logger.MessageType.SUCCESS)
		elif new_value_str is String:
			Logger.log("Failed changing cvar value. Invalid data type: %s. Expected: %s" %\
					[
						type_string(typeof(new_value_str)),
						type_string(cvar.value_type),
					], Logger.MessageType.ERROR)
		elif new_value_str == null: # the user isn't trying to set a new value
			Logger.log("[i][color=#b080f0]\t%s[/color][/i]" %\
					[var_to_str(cvar.value)], Logger.MessageType.INFO)
	elif cvar is CVarDirectory:
		Logger.log("CvarDir content is: [i][color=#b0f080]\t%s[/color][/i]"%\
				[str(cvar.contents)], Logger.MessageType.INFO)

	clear()


func _on_console_suggestions_item_selected(index: int) -> void:
	text = %ConsoleSuggestions.get_item_text(index)
	active_suggestion = %ConsoleSuggestions.get_item_metadata(index)
	caret_column = text.length()


func _on_console_suggestions_item_activated(index: int) -> void:
	text = %ConsoleSuggestions.get_item_text(index)
	active_suggestion = %ConsoleSuggestions.get_item_metadata(index)
	caret_column = text.length()
	%ConsoleSuggestions.hide()
	grab_focus()
	self.text_submitted.emit(text)
