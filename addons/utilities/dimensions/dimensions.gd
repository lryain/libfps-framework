@tool
extends EditorPlugin

var dimension_label3D: Label3D = null
var selected_node: Node3D = null

func _enter_tree():
	dimension_label3D = Label3D.new()
	dimension_label3D.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	dimension_label3D.no_depth_test = true
	dimension_label3D.pixel_size = 0.003  # Adjust this value to change text size
	
	# Connect to the selection changed signal
	get_editor_interface().get_selection().selection_changed.connect(_on_selection_changed)

func _exit_tree():
	if dimension_label3D:
		if dimension_label3D.is_inside_tree():
			dimension_label3D.get_parent().remove_child(dimension_label3D)
		dimension_label3D.queue_free()
	
	# Disconnect from the signal
	if get_editor_interface().get_selection().selection_changed.is_connected(_on_selection_changed):
		get_editor_interface().get_selection().selection_changed.disconnect(_on_selection_changed)

func _on_selection_changed():
	var selected = get_editor_interface().get_selection().get_selected_nodes()
	
	if selected.size() == 1 and selected[0] is Node3D:
		selected_node = selected[0]
		if dimension_label3D.get_parent() != selected_node:
			if dimension_label3D.is_inside_tree():
				dimension_label3D.get_parent().remove_child(dimension_label3D)
			selected_node.add_child(dimension_label3D)
			dimension_label3D.position = Vector3(0, 1, 0)  # Position 1 unit above the object
		_update_dimensions()
	else:
		selected_node = null
		if dimension_label3D.is_inside_tree():
			dimension_label3D.get_parent().remove_child(dimension_label3D)

func _update_dimensions():
	if not selected_node:
		return
		
	var size: Vector3
	
	if selected_node is MeshInstance3D:
		if selected_node.mesh:
			size = selected_node.mesh.get_aabb().size * selected_node.scale
			dimension_label3D.text = "%.2fm x %.2fm x %.2fm" % [size.x, size.y, size.z]
		else:
			dimension_label3D.text = "No mesh assigned"
			return
	elif selected_node is CollisionShape3D and selected_node.shape:
		if selected_node.shape is BoxShape3D:
			size = selected_node.shape.size
		elif selected_node.shape is SphereShape3D:
			size = Vector3.ONE * selected_node.shape.radius * 2
		elif selected_node.shape is CapsuleShape3D:
			size = Vector3(selected_node.shape.radius * 2, 
						  selected_node.shape.height + selected_node.shape.radius * 2,
						  selected_node.shape.radius * 2)
		elif selected_node.shape is CylinderShape3D:
			size = Vector3(selected_node.shape.radius * 2,
						  selected_node.shape.height,
						  selected_node.shape.radius * 2)
		else:
			dimension_label3D.text = "Unsupported collision shape: " + selected_node.shape.get_class()
			return
	else:
		dimension_label3D.text = "No size information available for: " + selected_node.get_class()
		return
		
	dimension_label3D.text = "%.2fm x %.2fm x %.2fm" % [size.x, size.y, size.z]
