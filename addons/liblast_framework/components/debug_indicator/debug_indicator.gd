@tool
class_name DebugIndicator ## An entity Component that can visualize properties of entity that owns it
extends Node3D

@export var property_name: StringName:
	set = _set_property_name
@export var property_format_string: String = "%s"
@export var update_frequency: int = 15


var dot_textures = [\
		preload("res://addons/liblast_framework/components/debug_indicator/circle_01.tres"),
		preload("res://addons/liblast_framework/components/debug_indicator/circle_02.tres"),
		]


var watcher_tween : Tween
var dot_tween : Tween
var property_type: Variant.Type
var entity_name: String

var label_text : String = "? : ?":
	set(value):
		if label_text == value:
			return
		label_text = value
		$Label3D.text = label_text

		# Animate dot to indicate momentary change

		if is_instance_valid(dot_tween):
			if dot_tween.is_running():
				dot_tween.kill()

		$Sprite3D.texture = dot_textures[1] # set texture that indicates change

		dot_tween = create_tween()
		dot_tween.tween_interval(1.0 / float(update_frequency))
		dot_tween.chain()
		dot_tween.tween_property($Sprite3D, "texture", dot_textures[0], 0) # reset to base texture
		dot_tween.play()

var dot_color : Color = Color.WHITE:
	set(value):
		if value == dot_color:
			return
		dot_color = value
		$Sprite3D.modulate = dot_color



func _ready() -> void:
	property_name = property_name # trigger the setter
	$Sprite3D.texture = dot_textures[0] # set base texture


func _set_property_name(value):
	property_name = value

	var entity = get_parent_node_3d()
	if not is_instance_valid(entity):
		return

	entity_name = entity.get(&"name")

	property_type = typeof(get_parent_node_3d().get(property_name))

	if not property_type:
		return

	if is_instance_valid(watcher_tween):
		if watcher_tween.is_running():
			watcher_tween.kill()

	watcher_tween = create_tween()
	watcher_tween.set_loops(0)
	watcher_tween.tween_interval(1.0 / update_frequency as float)
	watcher_tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	watcher_tween.step_finished.connect(_poll_property)
	watcher_tween.play()


func _poll_property(_idx: int) -> void:
	var value = get_parent_node_3d().get(property_name)
	label_text = ("%s.%s : " + property_format_string) % [entity_name, property_name, value]

	if typeof(value) == TYPE_BOOL:
		if value == true:
			dot_color = Color.GREEN
		elif value == false:
			dot_color = Color.RED
	elif value == null:
		dot_color = Color.BLACK
	elif typeof(value) == TYPE_INT:
		dot_color = Color.BLUE if value != 0 else Color.GRAY
	elif typeof(value) == TYPE_FLOAT:
		dot_color = Color.DARK_VIOLET if not value.is_zero_approx() else Color.GRAY
	elif typeof(value) == TYPE_STRING:
		dot_color = Color.LIGHT_SALMON if not value.is_empty() else Color.GRAY
	else:
		dot_color = Color.LIGHT_STEEL_BLUE
