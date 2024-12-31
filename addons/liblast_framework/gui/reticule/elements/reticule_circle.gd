@tool
class_name ReticuleCircle
extends ReticuleElement

@export var radius: float = 8.0

func to_svg():
	var circle = SVG.Circle.new()
	circle.cx = position.x
	circle.cy = position.y
	circle.r = radius
	circle.fill = fill
	circle.stroke = stroke
	circle.stroke_width = stroke_width
	circle.stroke_dasharray = stroke_dasharray
	circle.stroke_dashoffset = stroke_dashoffset
	return circle

func get_bounds() -> Rect2:
	return Rect2(position - Vector2(radius, radius), Vector2(radius * 2, radius * 2))
