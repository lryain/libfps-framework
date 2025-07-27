## Actor is an active or antonomous entity capable of recieving control events and exerting influence on the world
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

var input_history : Dictionary[int, Dictionary]
