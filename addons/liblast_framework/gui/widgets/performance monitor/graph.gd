class_name Graph
extends ColorRect

#@export var width := 512.0
#@export var height := 32.0
#@export var use_full_width := true
#@export var use_full_height := false
@export var gradient: Gradient
@export var line_width := 1.0
@export var format_string: String = "%3.1f"
@export var target_value: float = 60

var _canvas_item: RID


func _init() -> void:
	_canvas_item = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(_canvas_item, self.get_canvas_item())
	process_mode = Node.PROCESS_MODE_ALWAYS


func val_to_color(value: float) -> Color:
	return gradient.sample(remap(value, 120.0, 1.0, 0, 1))


func draw_graph(data: Array) -> void:
	var number_of_points := data.size()
	if number_of_points < 1:
		return

	#var screen_width := get_window().size.x as float
	#var graph_width width #:= screen_width if self.use_full_width else self.width

	#var screen_height := get_window().size.y as float
	#var graph_height = height := screen_height if self.use_full_height else self.height

	#if screen_width < graph_width or screen_height < graph_height:
		#return

	#var max_val = 1.0 / 120.0
	var max_val = data.reduce(
		func(max: float, record: float): return max if max > record else record
	)

	var min_val = data.reduce(
		func(min: float, record: float): return min if min < record else record
	)

	var avg_val = data.reduce(
		func(accum: float, record: float): return record + accum if accum else 0
	) / data.size()


	var y_scalar = size.y / max_val
	var x_spacing := size.x / number_of_points

	var points := PackedVector2Array()
	var colors := PackedColorArray()
	points.resize(number_of_points)
	colors.resize(number_of_points)

	for i in number_of_points:
		var val := data[i] as float
		var x = i * x_spacing
		var y = abs((val * y_scalar) - size.y)
		var point = Vector2(x, y)
		var color = val_to_color(val)

		points[i] = point
		colors[i] = color

	RenderingServer.canvas_item_clear(_canvas_item)

	if points.size() >= 2:
		RenderingServer.canvas_item_add_polyline(_canvas_item, points, colors, line_width, true)

	# draw target value line
	if min_val < target_value and max_val > target_value:
		var y = abs((target_value * y_scalar) - size.y)
		RenderingServer.canvas_item_add_line(_canvas_item,
			Vector2(0, y),
			Vector2(size.x, y),
			Color(val_to_color(target_value), 0.25),
			1.0,
			false
		)

	# draw avg value line
	var y = abs((avg_val * y_scalar) - size.y)
	RenderingServer.canvas_item_add_line(_canvas_item,
		Vector2(0, y),
		Vector2(size.x, y),
		Color(val_to_color(avg_val), 0.25),
		1.0,
		false
	)

	$Max.text = format_string % max_val + " max"
	$Max.modulate = val_to_color(max_val)
	$Min.text = format_string % min_val + " min"
	$Min.modulate = val_to_color(min_val)
	$Avg.text = format_string % avg_val + " avg"
	$Avg.modulate = val_to_color(avg_val)
	$Value.text = format_string % data.back() + " FPS"
	$Value.modulate = val_to_color(data.back())
	
	$Cap.text = "no cap" if Engine.max_fps <= 0 else "capped at %d" % Engine.max_fps
	# 
	$Vsync.text = ["no vsync", "vsync", "vsync adaptive", "vsync mailbox (fast)"]\
			[DisplayServer.window_get_vsync_mode()]
