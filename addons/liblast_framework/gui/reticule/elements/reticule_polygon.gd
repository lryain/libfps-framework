@tool
class_name ReticulePolygon
extends ReticuleElement

@export var sides: int = 6  # Number of sides of the polygon
@export var radius: float = 20.0  # Radius of the polygon (distance from center to vertices)
@export var polygon_rotation: float = 0.0  # Rotation of the polygon in degrees

func to_svg():
	var polygon = SVG.Polygon.new()

	# Convert rotation to radians for calculations
	var rotation_rad = deg_to_rad(polygon_rotation)

	# Calculate polygon points
	var points = []
	for i in range(sides):
		var angle = rotation_rad + (i * 2 * PI / sides)
		var vertex = position + Vector2(cos(angle) * radius, sin(angle) * radius)
		points.append(vertex)

	for point in points:
		polygon.points.append(point)

	# Set polygon style attributes
	polygon.fill = fill
	polygon.stroke = stroke
	polygon.stroke_width = stroke_width
	
	# set transform
	#polygon.rotation = rotation
	return polygon

func get_bounds() -> Rect2:
	# Define the bounding box based on polygon dimensions
	return Rect2(
		position - Vector2(radius, radius),
		Vector2(2 * radius, 2 * radius)
	)
