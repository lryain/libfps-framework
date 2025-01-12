#@tool
extends Panel
class_name Marquee

@export var texts: Array[String] = []
@export var separator: String = " | "
@export var scroll_speed: float = 100.0 # Pixels per second
@export var uppercase: bool = false

## TODO: use a proper font, this is temporary.
@export var font : FontVariation
@export var font_size : int = 18
var scroll_area: Control
var label_start: Label
var label_end: Label
var tween_start = create_tween()
var tween_end = create_tween()

func _ready():
	# Setup the scroll area and add it to the panel
	scroll_area = Control.new()
	scroll_area.anchors_preset = Control.PRESET_FULL_RECT
	add_child(scroll_area)
	
	# Create and configure the first label
	label_start = Label.new()
	label_start.text = create_full_text()
	label_start.uppercase = uppercase
	label_start.set("theme_override_fonts/font", font)
	label_start.set("theme_override_font_sizes/font_size", font_size)
	scroll_area.add_child(label_start)
	
	# Create and configure the second label
	label_end = Label.new()
	label_end.text = label_start.text
	label_end.uppercase = uppercase
	label_end.set("theme_override_fonts/font", font)
	label_end.set("theme_override_font_sizes/font_size", font_size)
	label_end.position = Vector2(label_start.size.x, 0)
	scroll_area.add_child(label_end)
	
	# Start the animation
	animate()

func create_full_text() -> String:
	# Concatenate all texts with the separator
	var full_text = ""
	for text in texts:
		full_text += text + " " + separator + " "
	return full_text

func animate():
	
	tween_start = create_tween()
	tween_end = create_tween()
	
	# Calculate the total scrolling distance and duration
	var total_width = label_start.size.x
	var duration = total_width / scroll_speed
	
	# Create a tween to animate the labels

	

	# Animate the first label
	tween_start.tween_property(
		label_start, 
		"position", 
		Vector2(-total_width, 0), 
		duration
	)
	
	# Animate the second label
	tween_end.tween_property(
		label_end, 
		"position", 
		Vector2(0, 0), 
		duration
	)
	
	# Connect the tween finished signal to reset positions
	tween_start.finished.connect(_on_scroll_complete.bind(total_width))
	tween_end.finished.connect(_on_scroll_complete.bind(total_width))
	
	
func _on_scroll_complete(total_width: float):
	# Reset positions of both labels
	label_start.position = Vector2(0, 0)
	label_end.position = Vector2(total_width, 0)
	# Restart the animation
	tween_start.kill()
	tween_end.kill()
	animate()
