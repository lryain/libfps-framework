@abstract class_name ActorBrain
extends Entity

## Initiate brain's state
@abstract func _init_state(state: Entity.State);


func _ready() -> void:
	if not is_instance_valid(host):
		push_warning("ActorBrain spawned without a valid host (Actor) attached!")
	if host is not Actor:
		push_warning("ActorBrain spawned, but designated host is %s!" % str(host))
	super()
