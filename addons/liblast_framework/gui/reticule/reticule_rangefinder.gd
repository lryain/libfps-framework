@tool
class_name ReticuleRangefinder
extends ReticuleElement

@export var show_top: bool = true  # Whether to show top ticks
@export var show_bottom: bool = true  # Whether to show bottom ticks
@export var num_ticks: int = 5  # Number of ticks on each side
@export var tick_spacing: float = 5.0  # Distance between each tick
@export var tick_length: float = 10.0  # Base length of the ticks
@export var tick_length_stagger: float = 2.0  # Amount by which tick length decreases per step

func to_svg():
	var group = SVG.Group.new()

	for i in range(-num_ticks, num_ticks + 1):
		if i == 0:  # Skip the center tick if needed
			continue

		var tick_position = position + Vector2(0, i * tick_spacing)
		var staggered_length = max(tick_length - abs(i) * tick_length_stagger, 0.0)  # Avoid negative length

		if i < 0 and show_top:
			var top_tick = SVG.Line.new()
			top_tick.x1 = tick_position.x - staggered_length / 2
			top_tick.y1 = tick_position.y
			top_tick.x2 = tick_position.x + staggered_length / 2
			top_tick.y2 = tick_position.y
			top_tick.stroke = stroke
			top_tick.stroke_width = stroke_width
			group.children.append(top_tick)

		if i > 0 and show_bottom:
			var bottom_tick = SVG.Line.new()
			bottom_tick.x1 = tick_position.x - staggered_length / 2
			bottom_tick.y1 = tick_position.y
			bottom_tick.x2 = tick_position.x + staggered_length / 2
			bottom_tick.y2 = tick_position.y
			bottom_tick.stroke = stroke
			bottom_tick.stroke_width = stroke_width
			group.children.append(bottom_tick)

	return group

func get_bounds() -> Rect2:
	var total_height = num_ticks * tick_spacing * 2
	var max_tick_length = tick_length
	if tick_length_stagger > 0:
		max_tick_length = max(tick_length - num_ticks * tick_length_stagger, 0.0)
	return Rect2(
		position - Vector2(max_tick_length / 2, total_height / 2),
		Vector2(tick_length, total_height)
	)
