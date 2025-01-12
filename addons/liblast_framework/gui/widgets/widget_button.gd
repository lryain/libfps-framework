
## fancy button
class_name WidgetButton
extends Button


var audio = AudioStreamPlayer.new()
var audio_pressed = AudioStreamPlayer.new()

@export var hover_sound : AudioStream
@export var leave_sound : AudioStream
@export var press_sound : AudioStream

@onready var original_position = null
@export var offset = Vector2(0,0)

@export var start_duration = 1.0
@export var end_duration = 1.0

var main_tween : Tween



func _init():
	mouse_entered.connect(on_hover)
	mouse_exited.connect(on_leave)
	pressed.connect(on_pressed)
	add_child(audio)
	add_child(audio_pressed)
	
	
	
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
