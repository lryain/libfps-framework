@tool
class_name ReticuleChevron
extends ReticuleElement

@export var chevron_size: float = 20.0  # Size of the chevron arms
@export var chevron_angle: float = 45.0  # Angle of the chevron arms in degrees

func to_svg():
	var group = SVG.Group.new()

	# Convert angle to radians for calculations
	var angle_rad = deg_to_rad(chevron_angle / 2)

	# Calculate chevron points
	var top_left = position + Vector2(-chevron_size * cos(angle_rad), -chevron_size * sin(angle_rad))
	var bottom_left = position + Vector2(-chevron_size * cos(angle_rad), chevron_size * sin(angle_rad))
	var top_right = position + Vector2(chevron_size * cos(angle_rad), -chevron_size * sin(angle_rad))
	var bottom_right = position + Vector2(chevron_size * cos(angle_rad), chevron_size * sin(angle_rad))

	# Create left line
	var left_line = SVG.Line.new()
	left_line.x1 = position.x
	left_line.y1 = position.y
	left_line.x2 = top_left.x
	left_line.y2 = top_left.y
	left_line.stroke = stroke
	left_line.stroke_width = stroke_width
	group.children.append(left_line)

	# Create right line
	var right_line = SVG.Line.new()
	right_line.x1 = position.x
	right_line.y1 = position.y
	right_line.x2 = top_right.x
	right_line.y2 = top_right.y
	right_line.stroke = stroke
	right_line.stroke_width = stroke_width
	group.children.append(right_line)

	return group

func get_bounds() -> Rect2:
	# Define the bounding box based on chevron dimensions
	var chevron_width = 2 * chevron_size * cos(deg_to_rad(chevron_angle / 2))
	var chevron_height = chevron_size * sin(deg_to_rad(chevron_angle / 2))
	return Rect2(
		position - Vector2(chevron_width / 2, chevron_height),
		Vector2(chevron_width, 2 * chevron_height)
	)
