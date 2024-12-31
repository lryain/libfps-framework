## TODO add opacity to stroke/fill + in the SVG class 
@tool
class_name ReticuleElement
extends Resource


# Shared properties for all SVG elements
## Title for the corresponding Sprite2D node. for animation purposes.
@export var title: String
## Anchor point for the element
@export var position: Vector2 = Vector2.ZERO  
## Fill color
@export var fill: Color = Color.TRANSPARENT  
## Stroke color
@export var stroke: Color = Color.WHITE      
 ## Stroke width
@export var stroke_width: float = 1.0           

@export var stroke_dasharray : String = ""
@export var stroke_dashoffset : float = 0.0
@export var rotation : float = 0.0
var rotation_origin_x : float = 0.0
var rotation_origin_y : float = 0.0
	
#############################
func to_svg():
	return null  # Placeholder to be overridden by derived classes

func get_bounds():
	return null  # Placeholder to be overridden by derived classes
##############################
