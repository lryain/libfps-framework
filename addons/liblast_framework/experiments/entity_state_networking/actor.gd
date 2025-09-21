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

## used to control the actor
class ActorInput extends Entity.Attribute:
	pass
	#var is_actor_input : bool = true

## feedback from the game world - damagerecieved
class ActorOutput extends Entity.Attribute:
	pass
	#var is_actor_output : bool = true
