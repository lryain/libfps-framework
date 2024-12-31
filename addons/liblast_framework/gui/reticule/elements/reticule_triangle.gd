@tool
class_name ReticuleTriangle
extends ReticuleElement

@export var triangle_height: float = 10.0  # Height of the triangle (distance from center to top vertex)
@export var triangle_width: float = 20.0  # Width of the triangle (distance between bottom vertices)
@export var triangle_rotation: float = 0.0  # Rotation of the triangle in degrees

func to_svg():
	var group = SVG.Group.new()

	# Convert rotation to radians for calculations
	var rotation_rad = deg_to_rad(triangle_rotation)

	# Calculate triangle points
	var top_vertex = position + Vector2(0, -triangle_height).rotated(rotation_rad)
	var left_vertex = position + Vector2(-triangle_width / 2, triangle_height / 2).rotated(rotation_rad)
	var right_vertex = position + Vector2(triangle_width / 2, triangle_height / 2).rotated(rotation_rad)

	# Create lines for the triangle
	var line1 = SVG.Line.new()
	line1.x1 = top_vertex.x
	line1.y1 = top_vertex.y
	line1.x2 = left_vertex.x
	line1.y2 = left_vertex.y
	line1.stroke = stroke
	line1.stroke_width = stroke_width
	group.children.append(line1)

	var line2 = SVG.Line.new()
	line2.x1 = left_vertex.x
	line2.y1 = left_vertex.y
	line2.x2 = right_vertex.x
	line2.y2 = right_vertex.y
	line2.stroke = stroke
	line2.stroke_width = stroke_width
	group.children.append(line2)

	var line3 = SVG.Line.new()
	line3.x1 = right_vertex.x
	line3.y1 = right_vertex.y
	line3.x2 = top_vertex.x
	line3.y2 = top_vertex.y
	line3.stroke = stroke
	line3.stroke_width = stroke_width
	group.children.append(line3)

	return group

func get_bounds() -> Rect2:
	# Define the bounding box based on triangle dimensions
	return Rect2(
		position - Vector2(triangle_width / 2, triangle_height),
		Vector2(triangle_width, triangle_height)
	)
