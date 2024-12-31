#@tool
extends Reticule
class_name AnimatedReticule


## this code demonstrates how to use the element title to animate individual components
#@onready var pos = get_node("Center").get_node("dot").position
#func _process(delta):
	#if Input.is_action_just_pressed("fire"):
		#var tween = get_tree().create_tween()
		#tween.tween_property(get_node("Center").get_node("circle"), "scale", Vector2(2.0, 2.0), 0.1)
		#tween.tween_property(get_node("Center").get_node("circle"), "scale", Vector2(1.0, 1.0), 0.14)
		#
		#var tween2 = get_tree().create_tween()
		#
		#tween2.tween_property(get_node("Center").get_node("dot"), "position", pos+Vector2(randf_range(-5.0,5.0), randf_range(0.0,-60.0)), randf_range(0.0,0.1))
		#tween2.tween_property(get_node("Center").get_node("dot"), "position", pos, 0.1)
	##if Input.is_action_just_released("fire"):
		##var tween = get_tree().create_tween()
		##tween.tween_property(get_node("Center").get_node("circle"), "scale", Vector2(1.0, 1.0), 0.14)
		##
