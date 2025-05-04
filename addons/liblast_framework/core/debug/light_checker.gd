extends Node3D

var light_checker_enabled: CVarRef

var active: bool:
	set(value):
		active = value
		switch(active)

## add config CVars
func _init() -> void:
	var cvar: CVar = CVar.new(&"light_checker", false, "enables a light checker placed in front of the main camera")
	var tree: CVarTree = CVars.tree_stack.front()
	tree.add_cvar(cvar, "client.debug")


func aim_at_camera(node: Node) -> void:
	var vp = get_viewport()
	if not vp:
		return
	var cam = get_viewport().get_camera_3d()
	if not cam:
		return
	node.look_at(cam.global_position)
	node.rotate_object_local(Vector3.LEFT, PI/2.0)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	light_checker_enabled = CVarRef.new("client.debug.light_checker", null, false)
	light_checker_enabled.link_property(self, &"active")


func switch(active: bool) -> void:
	print("Light Checker active: ", active)
	visible = active


func _on_visibility_changed() -> void:
	aim_at_camera($Anisotropic)
	aim_at_camera($Anisotropic2)
