## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

@abstract class_name Actor
extends Entity

# INLINE CLASSES

## used to control the actor
class ActorInput extends Entity.Attribute:
	pass
	#var is_actor_input : bool = true

## feedback from the actor to it's controller
class ActorOutput extends Entity.Attribute:
	pass
	#var is_actor_output : bool = true
