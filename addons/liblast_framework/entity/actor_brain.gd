## Actor is an active or antonomous entity capable of recieving control events
## and exerting influence on the world. Actor is meant as a parent class
## to characters, monsters, vehicles etc.

@abstract class_name ActorBrain
extends Entity

var body: Actor

## Initiate brain's state
@abstract func _init_state(state: Entity.State);


func _ready() -> void:
	if not is_instance_valid(body):
		push_warning("ActorBrain spawned without a valid Body (Actor) attached!")
	super()
