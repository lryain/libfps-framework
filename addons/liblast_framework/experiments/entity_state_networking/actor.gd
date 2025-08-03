## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

class_name Actor
extends Entity


#var input_definition : Dictionary = {
	#'mlt' : 'move_left',
	#'mrt' : 'move_right',
	#'mfd' : 'move_forward',
	#'mbk' : 'move_back',
	#'mup' : 'move_up',
	#'mdn' : 'move_down',
#}


# INLINE CLASSES

class ActorInput: #extends Entity.Attribute:
	var input_id : StringName # exactly 3 characters long
	#var linked_action : StringName # for example &"input_vector"
	#var action_is_transient : bool # for things like triggers, jump,
	#var is_move_dir : bool
	var value : Variant # what value should the attribute be initialized with?
	#var type : Variant.Type # bool, int, vector3
#
	#func _init(input_id : String, linked_input_action: StringName, default_value : Variant, type : Variant.Type, transient : bool = false):
		#if input_id.length() > 3:
			#push_error("Entity.Attribute.new: attribute_id can be no longer than 3 characters. The id will be truncated, this might cause name collisions")
		#if not input_id.is_valid_ascii_identifier():
			#push_error("Entity.Attribute.new: attribute_id contains disallowed characters or starts with a digit. The id should be a valid ASCII identifier")
		#self.input_id = input_id.left(3)
#
		#self.linked_action = linked_action
		#self.value = default_value
		#self.type = type
		#self.transient = transient

	func get_snapshot() -> Dictionary:
		return {
			'iid' = input_id,
			'val' = value,
		}
