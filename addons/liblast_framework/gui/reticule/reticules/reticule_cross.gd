## FIXME lines drawing from the center instead of this shape: #  
@tool
class_name ReticuleCross
extends ReticuleElement

@export var horizontal_length: float = 10.0  # Total length of the horizontal lines (including the gap)
@export var vertical_length: float = 10.0    # Total length of the vertical lines (including the gap)
@export var gap: float = 2.0                  # Gap in the center (space between lines)

func to_svg():
	var group = SVG.Group.new()

	# Horizontal top tick (start from the left edge of the gap)
	var top_line = SVG.Line.new()
	top_line.x1 = position.x - horizontal_length / 2
	top_line.y1 = position.y - gap / 2  # Start just above the center, considering the gap
	top_line.x2 = position.x + horizontal_length / 2
	top_line.y2 = position.y - gap / 2  # End just above the center
	top_line.stroke = stroke
	top_line.stroke_width = stroke_width
	group.children.append(top_line)

	# Horizontal bottom tick (start from the right edge of the gap)
	var bottom_line = SVG.Line.new()
	bottom_line.x1 = position.x - horizontal_length / 2  # Start just below the center
	bottom_line.y1 = position.y + gap / 2
	bottom_line.x2 = position.x + horizontal_length / 2
	bottom_line.y2 = position.y + gap / 2  # End just below the center
	bottom_line.stroke = stroke
	bottom_line.stroke_width = stroke_width
	group.children.append(bottom_line)

	# Vertical left tick (start from the left edge of the gap)
	var left_line = SVG.Line.new()
	left_line.x1 = position.x - gap / 2  # Start just left of the center
	left_line.y1 = position.y - vertical_length / 2
	left_line.x2 = position.x - gap / 2  # End just left of the center
	left_line.y2 = position.y + vertical_length / 2
	left_line.stroke = stroke
	left_line.stroke_width = stroke_width
	group.children.append(left_line)

	# Vertical right tick (start from the right edge of the gap)
	var right_line = SVG.Line.new()
	right_line.x1 = position.x + gap / 2  # Start just right of the center
	right_line.y1 = position.y - vertical_length / 2
	right_line.x2 = position.x + gap / 2  # End just right of the center
	right_line.y2 = position.y + vertical_length / 2
	right_line.stroke = stroke
	right_line.stroke_width = stroke_width
	group.children.append(right_line)

	return group

func get_bounds() -> Rect2:
	# Calculate the bounding box of the cross considering the gap
	var half_horizontal = horizontal_length / 2
	var half_vertical = vertical_length / 2
	var half_gap = gap / 2

	# Adjust the bounds to account for the four lines and the gap
	return Rect2(position - Vector2(half_horizontal, half_vertical), Vector2(horizontal_length, vertical_length))
