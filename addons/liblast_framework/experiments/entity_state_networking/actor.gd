## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

class_name Actor
extends Entity


var input_definition : Dictionary = {
	'mlt' : 'move_left',
	'mrt' : 'move_right',
	'mfd' : 'move_forward',
	'mbk' : 'move_back',
	'mup' : 'move_up',
	'mdn' : 'move_down',
}


# INLINE CLASSES

class ActorInput extends Entity.Attribute:
	pass


class ActorInputSnapshot extends Entity.AttributeSnapshot:
	pass
