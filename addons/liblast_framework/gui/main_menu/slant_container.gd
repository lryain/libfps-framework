#@tool
class_name SlantContainer
extends Container

@export_enum("top", "bottom") var start_from = 0
@export var slant: int = 0 : set = slant_changed

@export var container_node : Container
var ready_to_draw := false

func _ready():
	# Initialize readiness state for container_node
	call_deferred("_initialize_draw")
	resized.connect(_draw)
	
	
func _initialize_draw():
	if container_node and container_node.is_inside_tree():
		ready_to_draw = true
		queue_redraw()
	else:
		ready_to_draw = false
		print("Warning: container_node is not ready. Ensure it is properly assigned.")

func _draw():
	if ready_to_draw and container_node:
		draw_container()

func slant_changed(new_slant):
	slant = new_slant
	if ready_to_draw:
		queue_redraw()

func draw_container():
	if not container_node or not container_node.is_inside_tree():
		return  # Ensure the container node exists and is ready

	var stylebox = get("theme_override_styles/panel") as StyleBoxFlat
	if stylebox:
		stylebox.skew.x = slant / 50.0

	if start_from == 0:
		var count = 0

		# Iterate over all children in forward order
		for node in container_node.get_children():
			if node is Control:  # Ensure the node supports position changes
				node.position.x = slant * count
				count += 1
	else:
		var count = container_node.get_child_count() - 1

		# Iterate over all children in reverse order
		for node in container_node.get_children():
			if node is Control:  # Ensure the node supports position changes
				node.position.x = slant * count
				count -= 1
