class_name ConsoleInput
extends LineEdit

@export var console_output : RichTextLabel

var services: Dictionary
var command_output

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
	matches.append_array(services.CVars.find_cvars_from_string(prompt))

	matches.sort_custom(func(a,b): return true if a.score > b.score else false)

	return matches

func _on_text_submitted(new_text):
	var suggestions: Array
	if active_suggestion.is_empty():
		suggestions = suggest(new_text)

	if suggestions.is_empty():
		return
	else:
		active_suggestion = suggestions[0]

	match active_suggestion.type:
			"command":
				command_output = Commands.run_command_from_string(new_text)
				if is_instance_valid(command_output):
					console_output.newline()
					console_output.append_text("\n[i][color=#b0ffb0]\t%s[/color][/i]" % str(command_output))
					clear()
					return
			"cvar":
				var cvar = services.CVars.find_cvars_from_string(new_text)[0]
				command_output = cvar.value
				if is_instance_valid(command_output):
					console_output.newline()
					console_output.append_text("\n[i][color=#ffffb0]\t%s[/color][/i]" % str(command_output))
					clear()
					return
			"cvardir":
				var cvardir = services.CVars.find_cvars_from_string(new_text)[0]
				command_output = cvardir.contents
				if is_instance_valid(command_output):
					console_output.newline()
					console_output.append_text("\n[i][color=#ffb0b0]\t%s[/color][/i]" % str(command_output))
					clear()
					return
			"cvardir_empty":
				var cvardir = services.CVars.find_cvars_from_string(new_text)[0]
				command_output = "empty"
				if is_instance_valid(command_output):
					console_output.newline()
					console_output.append_text("\n[i][color=#ffb0b0]\t%s[/color][/i]" % str(command_output))
					clear()
					return
			_:
				command_output = "unhandled type: " + active_suggestion.type
				if is_instance_valid(command_output):
					console_output.newline()
					console_output.append_text("\n[i][color=#b0b0ff]\t%s[/color][/i]" % str(command_output))
					clear()
					return
	#console_output.append_text("\n[color=b0ffb0]> %s[/color]\n" % new_text)
	#command_output = Commands.run_command_from_string(new_text)
#
	#if command_output != ERR_QUERY_FAILED:
		#console_output.newline()
		#console_output.append_text("\n[i][color=#b0b0b0]\t%s[/color][/i]" % str(command_output))
		#clear()
		#return
#
	#var cvar = services.CVars.find_cvars_from_string(new_text)[0]
	#if is_instance_valid(cvar):
		##push_warning("cvar not found")
		#console_output.newline()
		#if cvar is CVar:
			#console_output.append_text("\n[i][color=#b080f0]\t%s[/color][/i]"%\
					#[cvar.get_path() + '.' + cvar.cvar_name])
		#elif cvar is CVarDirectory:
			#console_output.append_text("\n[i][color=#b0f080]\t%s[/color][/i]"%\
					#[cvar.get_path() + '.' + cvar.directory_name])
		#clear()
		#return

			#console_output.append_text(cvar.cvar_name + " : " + str(cvar.value) + ' ('+str(cvar.value_type) + ')')
	#console_output.newline()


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
