## Fidelity and Performance management. Binding CVars to setters that affect environments and viewports
class_name Fidelity
extends CoreService

const cpfix = "client.fidelity."

@onready var debug_render_mode: CVarRef =\
		CVarRef.new("debug.render_mode", null, RenderingServer.ViewportDebugDraw.VIEWPORT_DEBUG_DRAW_DISABLED).\
		with_setter(_set_debug_render_mode)


@onready var render_scale_enabled: CVarRef =\
		CVarRef.new(cpfix + "render.scale.enabled", null, false).\
		with_setter(_set_render_scale_enabled)
 
@onready var render_scale_mode: CVarRef =\
		CVarRef.new(cpfix + "render.scale.mode", null, false).\
		with_setter(_set_render_scale_mode)
 
@onready var render_scale_factor: CVarRef =\
		CVarRef.new(cpfix + "render.scale.factor", null, false).\
		with_setter(_set_render_scale_factor)

func _set_debug_render_mode(value):
	Log.log("Fidelity: setting Viewport Debug Draw mode to %s " %\
			var_to_str(value as RenderingServer.ViewportDebugDraw), Log.Type.INFO)
	get_viewport().debug_draw = value
	ProjectSettings.set_setting("rendering/scaling_3d/mode", value)


func _set_render_scale_enabled(value):
	Log.log("Fidelity: setting Viewport Render Scale Enabled to %s " %\
			var_to_str(value), Log.Type.INFO)
	get_viewport().scaling_3d_scale = CVars.get_cvar_from_path(cpfix + "render.scale.factor").value if value == true else 1.0
	ProjectSettings.set_setting("rendering/scaling_3d/scale", get_viewport().scaling_3d_scale)


func _set_render_scale_mode(value):
	var scale_mode
	
	match value:
		0:
			scale_mode = Viewport.Scaling3DMode.SCALING_3D_MODE_BILINEAR
		1:
			scale_mode = Viewport.Scaling3DMode.SCALING_3D_MODE_FSR
		2:
			scale_mode = Viewport.Scaling3DMode.SCALING_3D_MODE_FSR2
		_:
			scale_mode = Viewport.Scaling3DMode.SCALING_3D_MODE_BILINEAR
		
	get_viewport().scaling_3d_mode = scale_mode
	ProjectSettings.set_setting("rendering/scaling_3d/scale", scale_mode)
	Log.log("Fidelity: setting Viewport Render Scale Mode to %s " %\
			str(scale_mode), Log.Type.INFO)


func _set_render_scale_factor(value):
	Log.log("Fidelity: setting Viewport Render Scale Factor to %s " %\
			var_to_str(value), Log.Type.INFO)
	get_viewport().scaling_3d_scale = value
	ProjectSettings.set_setting("rendering/scaling_3d/scale", get_viewport().scaling_3d_scale)
