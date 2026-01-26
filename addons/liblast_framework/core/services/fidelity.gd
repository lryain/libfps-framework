## Fidelity and Performance management. Binding CVars to setters that affect environments and viewports
class_name Fidelity
extends CoreService

@onready var debug_render_mode: CVarRef =\
		CVarRef.new("debug.render_mode", null, RenderingServer.ViewportDebugDraw.VIEWPORT_DEBUG_DRAW_DISABLED).\
		with_setter(_set_debug_render_mode)
 

func _set_debug_render_mode(value):
	Log.log("Fidelity: setting Viewport Debug Draw mode to %s " %\
			var_to_str(value as RenderingServer.ViewportDebugDraw), Log.Type.INFO)
	get_viewport().debug_draw = value
