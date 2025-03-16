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

	text = "" # clear the console input
var active_suggestion: Dictionary

var suggestions_tween : Tween
var suggestion_count = 0
func update_suggestions():
	# is the user requesting a suggestion?
	
	
	
	#if event.is_action_pressed("console_suggest"):
	get_tree().root.set_input_as_handled()
	var suggestions = suggest(text)
	if suggestions.is_empty():
		%ConsoleSuggestions.hide()
	else:
		%ConsoleSuggestions.clear()
		for suggestion in suggestions:
			
			suggestion_count += 1
			
			var icon : Texture2D = item_icons[suggestion.type]
			%ConsoleSuggestions.add_item(suggestion.name, icon)
			var item_index = %ConsoleSuggestions.get_item_count() - 1
			%ConsoleSuggestions.set_item_metadata(item_index, suggestion)
		%ConsoleSuggestions.show()
		
		if is_instance_valid(suggestions_tween):
			if suggestions_tween.is_running():
				suggestions_tween.kill()

		

		
		suggestions_tween = create_tween()
		suggestions_tween.tween_property(%ConsoleSuggestions as ItemList, "custom_minimum_size", Vector2(0, 30 * min(suggestion_count, 8)), 0.25)
		
		%ConsoleSuggestions.select(0)
		suggestion_count = 0
	# if there are no available suggestions, the rest is not relevant
	#if not %ConsoleSuggestions.visible:
		#return

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		grab_focus()
		
		if is_instance_valid(suggestions_tween):
			if suggestions_tween.is_running():
				suggestions_tween.kill()
		suggestions_tween = create_tween()
		suggestions_tween.tween_property(%ConsoleSuggestions as ItemList, "custom_minimum_size", Vector2(0, 0), 0.25)
		
		#suggestions_tween.finished.connect(%ConsoleSuggestions.hide())
		suggestion_count = 0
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

	print_rich("\n[color=b0ffb0]> %s[/color]\n" % new_text)
	var command_output = Commands.run_command_from_string(new_text)

	if is_instance_valid(command_output):
		print("Command output is: ")
		console_output.newline()
		print_rich("\n[i][color=#b0b0b0]\t%s[/color][/i]" % str(command_output))
		clear()
		return

	var cvar = services.CVars.get_cvar_from_path(new_text)
	if not is_instance_valid(cvar):
		#print("Cvar doesn't exist.")
		return

	console_output.newline()
	if cvar is CVar:
		print("Cvar value is: ")
		print_rich("\n[i][color=#b080f0]\t%s[/color][/i]"%\
				[str(cvar.value)])
	elif cvar is CVarDirectory:
		print("CvarDir content is: ")
		print_rich("\n[i][color=#b0f080]\t%s[/color][/i]"%\
				[str(cvar.contents)])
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


func _on_text_changed(new_text):
	update_suggestions()
