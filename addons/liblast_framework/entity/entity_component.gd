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
	pass


func _ready() -> void:
	host_entity = get_parent() as Entity
	if not host_entity:
		Log.log("EntityComponent %s is not child of an entity! Direct parent is %s (%s). Falling back to self-driven process" % [name, get_parent(), get_parent().name], Log.Type.PANIC)
		set_physics_process(true)
		return
	else:
		host_entity = get_parent()
		if host_entity:
			set_physics_process(false)

		else:
			push_error("EntityComponent %s is has no parent! Component will not process!" % [name, get_parent(), get_parent().name])
			return


	id = await host_entity.enlist_component(self)
	state = EntityComponent.State.new(self)
	_init_state(state)
	var success = _verify_state(state)
	assert(success)


## in case we're not child of an entity and we're not gonna be called to _process_tick we need to self-drive this thing.
## This is a fallback that should not be used in release, it's only a stub to make development easier before we make all the entities we need
func _physics_process(delta: float) -> void:
	_process_tick(delta, Game.server_tick, Game.server_tick_msec)


class State extends Entity.State:
	var component: EntityComponent

	func _init(component : EntityComponent):
		self.component = component
		self.attributes = attributes

	func create_snapshot() -> Dictionary:
		var buf = {
			'what' = 'component_state_snapshot',
			'debug' = entity.debug,
			'component_id' = component.id,
			#'tick' = entity.game.server_tick,
			'attributes' = {},
			#'components' = {},
		}

		for attribute in attributes:
			buf.attributes[attribute.id] = attribute.encode_value()

		#if entity._components_by_id.is_empty():
			#return buf

		#for component_id in entity._components_by_id.keys():
			#var component = entity._components_by_id[component_id]
			#buf.components[component.id] = component.state.create_snapshot()

		return buf

	func apply_snapshot(buf: Dictionary) -> void:
		assert(buf.keys().has('what'), "Component state snapshot is missing \"what\" header")
		assert(buf.what == 'component_state_snapshot', "Component state snapshot unexpected header: %s" % buf.what)
		assert(buf.component_id == component.id, "Component state snapshot component_id mismatch. Expected: %d, got: %d" % [component.id, buf.component_id])

		for i in range(0,buf.attributes.size()):
			attributes[i].decode_value(buf.attributes[attributes[i].
			id])

		#if entity.components.is_empty():
			#return
#
		#for component in entity.components:
			#buf.components[component.component_id] = component.get_snapshot()
