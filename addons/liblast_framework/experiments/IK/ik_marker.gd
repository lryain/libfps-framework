class_name MarkerIK
extends Marker3D
#
#signal position_changed(new_position)
#
#var pos : Vector3 : set = set_IK_position
#@export var custom_modifier: CustomModifier
#
#func set_IK_position(new_position):
	#pos = new_position
	#position_changed.emit(pos)
	#if custom_modifier:
		#custom_modifier._process_modification()
#
#func set_custom_modifier(modifier: CustomModifier):
	#custom_modifier = modifier
