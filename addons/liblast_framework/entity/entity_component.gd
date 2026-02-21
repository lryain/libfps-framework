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
## the Framework should make it clear and easy to avoid, or rethink what the instance is meant to represent...

@export var host_entity: Node3D

func _init() -> void:
	pass


func find_host_entity() -> void:
	host_entity = get_parent() as Entity
	if is_instance_valid(host_entity):
		set_physics_process(false) ## Game will trigger us
		return

	Log.log("EntityComponent %s is not child of an entity! Direct parent is %s (%s). Falling back to self-driven process" % [name, get_parent(), get_parent().name], Log.Type.PANIC)
	set_physics_process(true)

	host_entity = get_parent() as Node3D
	if not is_instance_valid(host_entity):
		if is_instance_valid(get_parent()):
			for i in get_parent().get_children(true):
				if i is Node3D:
					host_entity = i


func _ready() -> void:
	find_host_entity()
	if host_entity is Entity:
		id = await host_entity.enlist_component(self)
		state = EntityComponent.State.new(self)
		_init_state(state)
		var success = _verify_state(state)
		assert(success)


## in case we're not child of an entity and we're not gonna be called to _process_tick we need to self-drive this thing.
## This is a fallback that should not be used in release, it's only a stub to make development easier before we make all the entities we need
func _physics_process(delta: float) -> void:
	if not get_tree().paused:
		_process_tick(delta, Game.server_tick, Game.server_tick_msec)


class State extends Entity.State:
	func _init(instance : EntityComponent):
		self.instance = instance
		self.attributes = attributes

	func create_snapshot() -> Dictionary:
		var buf = {
			'what' = 'component_state_snapshot',
			'debug' = instance.debug,
			'instance_id' = instance.id,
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

	#func _set_value(_value : Variant) -> void:
		#value = _value
		#component.set(linked_property, value)


	#func _get_value() -> Variant:
		#return value


	#func _update_value_from_linked_property() -> void:\
		#self.value = component.get(linked_property)

	func apply_snapshot(buf: Dictionary) -> void:
		assert(buf.keys().has('what'), "Component state snapshot is missing \"what\" header")
		assert(buf.what == 'component_state_snapshot', "Component state snapshot unexpected header: %s" % buf.what)
		assert(buf.instance_id == instance.id, "Component state snapshot component_id mismatch. Expected: %d, got: %d" % [instance.id, buf.instance_id])

		for i in range(0,buf.attributes.size()):
			attributes[i].decode_value(buf.attributes[attributes[i].
			id])

		#if instance.instances.is_empty():
			#return
#
		#for instance in entity.instances:
			#buf.instances[instance.instance_id] = instance.get_snapshot()
