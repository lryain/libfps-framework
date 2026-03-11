class_name HUD
extends CanvasLayer

@export var crosshair: Crosshair

@export var crosshair_spread_angle_degrees: float

func update_crosshair():
	crosshair.circle_diameter_degrees = crosshair_spread_angle_degrees
	crosshair.queue_redraw()
