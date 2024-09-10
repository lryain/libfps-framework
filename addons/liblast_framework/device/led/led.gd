@tool
extends Device
class_name LED


@export var color : Color : set = set_color
var material = StandardMaterial3D.new()



func set_color(new_color):
	color = new_color
	material.albedo_color = new_color
