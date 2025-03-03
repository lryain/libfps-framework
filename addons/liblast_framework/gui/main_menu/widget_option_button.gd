class_name WidgetOptionButton
extends OptionButton

var audio = AudioStreamPlayer.new()
var audio_pressed = AudioStreamPlayer.new()

@export var hover_sound : AudioStream
@export var leave_sound : AudioStream
@export var press_sound : AudioStream
@export var focus_sound : AudioStream
@export var selected_sound : AudioStream

@onready var original_position = null
@export var offset = Vector2(0,0)

## How long it takes to start the animation
@export var start_duration = 1.0
@export var end_duration = 1.0

var main_tween : Tween



func _init():
	item_focused.connect(on_focus)
	item_selected.connect(on_select)
	mouse_entered.connect(on_hover)
	mouse_exited.connect(on_leave)
	pressed.connect(on_pressed)
	add_child(audio)
	add_child(audio_pressed)


func on_focus(index):
	print("focused on item: ", index)
	if focus_sound:
		audio.stream = focus_sound
		audio.play()
	
	# Optional: Add any additional behavior for focusing an item
	# Example: Highlight the focused option
	modulate = Color(1, 1, 1, 1)  # Set a color to highlight, customize as needed
	# You can extend this to specific item handling if you use a custom UI setup

func on_select(index):
	print("selected item: ", index)
	if selected_sound:
		audio_pressed.stream = selected_sound
		audio_pressed.play()
	
	# Optional: Add any additional behavior for selecting an item
	# Example: Perform a visual effect or trigger a callback
	scale = Vector2(1.2, 1.2)  # Example scale effect, customize as needed
	main_tween = get_tree().create_tween()
	main_tween.tween_property(self, "scale", scale, 0.2)
	main_tween.tween_property(self, "scale", Vector2(1, 1), 0.2).set_delay(0.2)


func on_hover():
	print("hovering")
	if original_position == null:
		original_position = position
	main_tween = get_tree().create_tween()
	main_tween.tween_property(self, "position", original_position+offset, start_duration)
	
	audio.stream = hover_sound
	audio.play()
	
func on_leave():
	print("leaving")
	if main_tween.is_running():
		main_tween.kill()
	main_tween = get_tree().create_tween()
	main_tween.tween_property(self, "position", original_position, end_duration)
	
	#main_tween.tween_property(get("theme_override_fonts/font"), "variation_embolden", 0, end_duration)
	if audio.playing:
		pass
	else:
		audio.stream = leave_sound
		audio.play()
	
	
func on_pressed():
	print("clicking")
	audio_pressed.pitch_scale = randf_range(1.0,1.0)
	
	audio_pressed.stream = press_sound
	audio_pressed.play()
