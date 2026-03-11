@tool
class_name Crosshair
extends CenterContainer

@onready var current_focus := CVarRef.new("runtime.focus.current", null, Focus.Target.NONE)

@onready var draw_node = get_child(0)


@export_range(0, 80) var crosshair_size: int = 8:
	set(value):
		crosshair_size = value
		redraw()
## circle diameter in view degrees
@export_range(0.1, 45, 0.1) var circle_diameter_degrees: float = 5.0:
	set(value):
		circle_diameter_degrees = value
		redraw()
@export_range(0.0, 1.0) var alpha: float = 1.0:
	set(value):
			alpha = value
			redraw()
@export var show_cross: bool = true:
	set(value):
		show_cross = value
		redraw()
@export var show_circle: bool = false:
	set(value):
		show_circle = value
		redraw()
@export var cross_color: Color = Color.WHITE:
	set(value):
		cross_color = value
		redraw()
@export var circle_color: Color = Color.WHITE:
	set(value):
			circle_color = value
			redraw()


func _ready():
	if Engine.is_editor_hint():
		return
	current_focus.setter = redraw.unbind(1)
	#resized.connect(redraw.bind(null))
	get_viewport().size_changed.connect(redraw)
	self.visibility_changed.connect(redraw)
	self.item_rect_changed.connect(redraw)
	self.draw.connect(redraw)
	redraw()


func mod(new_alpha):
	alpha = new_alpha
	modulate.a = new_alpha


func redraw():
	queue_redraw()


func _notification(what):
	if what == NOTIFICATION_WM_SIZE_CHANGED:
		queue_redraw()


func _draw():
	#print(Engine.get_frames_drawn())
	if show_cross:
		# vertical
		draw_line(draw_node.position + Vector2(0, -crosshair_size), draw_node.position + Vector2(0, crosshair_size), cross_color, 0.8, true)
		# horizontal
		draw_line(draw_node.position + Vector2(-crosshair_size, 0), draw_node.position + Vector2(crosshair_size, 0), cross_color, 0.8, true)
	if show_circle:
		var circle_size: float
		var viewport_height = get_viewport_rect().size.y # vertical pixel amount
		var fov
		if get_viewport().get_camera_3d():
			fov = get_viewport().get_camera_3d().fov # vertical FOV in degrees
		else:
			fov = 1
		var pixels_per_degree: float = float(viewport_height) / fov
		circle_size = pixels_per_degree * circle_diameter_degrees

		draw_circle(draw_node.position, circle_size, circle_color, false, 0.66, true)
