class_name LightChecker
extends Node3D

var enabled_cvr: CVarRef
var enabled: bool:
	set = _set_enabled


# Called when the node enters the scene tree for the first time.
func _init() -> void:
	enabled_cvr = CVarRef.new("debug.light_checker", null, false)
	enabled_cvr.link_property(self, &"enabled")

	if not enabled_cvr.is_ready:
		await enabled_cvr.ready


func _process(delta: float) -> void:
	if not enabled:
		return

	var vp = get_viewport()

	if not vp:
		return

	var cam = vp.get_camera_3d()

	if not cam:
		return

	if cam == get_parent_node_3d():
		return

	_attach_to_camera()



func _set_enabled(value: bool):
	enabled = value
	self.visible = enabled
	if enabled:
		_attach_to_camera()


func _attach_to_camera():
	var vp = get_viewport()

	if not vp:
		return

	var cam = vp.get_camera_3d()
	if not cam:
		return

	self.reparent(cam)

	set_identity()

	_aim_at_camera($Anisotropic, cam)
	_aim_at_camera($Anisotropic2, cam)

	show()


func _aim_at_camera(node: Node, cam: Camera3D) -> void:
	node.look_at(cam.global_position)
	node.rotate_object_local(Vector3.LEFT, PI/2.0)
