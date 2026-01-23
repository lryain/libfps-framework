## An Entity Component is a reusable piece of functionality that can be attached to any Entity
## to extend it's capabilities and behaviors. Components are similar to Entities, but cannot operate without a host Entity
@abstract
class_name EntityComponent
extends Entity

## unlike Entities, Components REQUIRE a host entity to operate.
## Parenting an Entity to another Entity is not the same as parenting a Component to an Entity.
## Parenting Entities can be used, but the Entities will not "automatically" talk to each other. Components on the otehr hand are designed to
## live under a host Entity, and to communicate with it and with each other. In Unreal Engine 3 this concept was called "orthagonality" of systems.
## Components should work reasonably with any kind of entity you can think of, unless it makes really no sense and in such case
## the Framework should make it clear and easy to avoid, or rethink what the component is meant to represent...

var host_entity

func _init() -> void:
	host_entity = get_parent() as Entity
	if not host_entity:
		Log.log("EntityComponent %s is not child of an entity!" % name, Log.Type.ERROR)

	id = await host_entity.enlist_component(self)
	state = EntityComponent.State.new(self)
	_init_state(state)
	var success = _verify_state(state)
	assert(success)
