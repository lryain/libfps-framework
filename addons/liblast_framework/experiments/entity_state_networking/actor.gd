## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

class_name Actor
extends Entity


var input_definition : Dictionary = {
	'ml' : 'move_left',
	'mr' : 'move_right',
	'mf' : 'move_forward',
	'mb' : 'move_back',
	'mu' : 'move_up',
	'md' : 'move_down',
}


# INLINE CLASSES

class ActorInput extends Entity.Property:
	pass


class ActorInputSnapshot extends Entity.PropertySnapshot:
	pass
