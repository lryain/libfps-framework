#@tool
class_name DebugIndicator ## An entity Component that can visualize properties of entity that owns it
extends Node3D

@export var property_name: StringName:
	set = _set_property_name
#@export var property_color_map: Dictionary
#@export var property_text_map: Dictionary

@export var property_format_string: String = "%s"
@export var update_frequency: int = 15

var watcher_tween : Tween

var property_type: Variant.Type

var entity_name: String

var label_text : String = "? : ?":
	set(value):
		label_text = value
		$Label3D.text = label_text

var dot_color : Color = Color.WHITE:
	set(value):
		#if value == label_text:
			#return
		dot_color = value
		$Sprite3D.modulate = dot_color

#var gradient: Gradient

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	property_name = property_name # trigger the setter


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

	#if property_type in [TYPE_INT, TYPE_FLOAT]:
		#var matches : Array[Dictionary]
		#for i in property_color_map.keys():
			#matches.append({
				#"color" : property_color_map[i],
				#"distance" : value - i
			#})
#
		#matches.sort_custom(func(a,b): return true if abs(a.distance) < abs(b.distance) else false)
		#var grad = Gradient.new()
		#grad.interpolation_color_space = Gradient.GRADIENT_COLOR_SPACE_OKLAB
		#grad.add_point(0, matches[0].color)
		#grad.add_point(1, matches[1].color)
		#var color = grad.sample((matches[0].distance - matches[1].distance) / (matches[0].distance + matches[1].distance))
		#dot_color = color
	#else: # elif property_type in [TYPE_BOOL, TYPE_STRING]:
		#if property_color_map.find_key(value):
			#dot_color = property_color_map[value]
		#else:
			#push_error("Debug Indicator of %s: cannot map property value to color" % get_parent_node_3d().name)
	#else:
