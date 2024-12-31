@tool
class_name ReticuleRect
extends ReticuleElement

@export var width: float = 10.0
@export var height: float = 10.0
@export var rx: float = 0.0  # Rounded corner x-radius
@export var ry: float = 0.0  # Rounded corner y-radius

func to_svg():
	var rect = SVG.Rect.new()
	rect.x = position.x - width / 2  # Centered at position
	rect.y = position.y - height / 2  # Centered at position
	rect.width = width
	rect.height = height
	rect.rx = rx
	rect.ry = ry
	rect.fill = fill
	rect.stroke = stroke
	rect.stroke_width = stroke_width
	rect.stroke_dasharray = stroke_dasharray
	rect.stroke_dashoffset = stroke_dashoffset
	return rect

func get_bounds() -> Rect2:
	return Rect2(position - Vector2(width / 2, height / 2), Vector2(width, height))
