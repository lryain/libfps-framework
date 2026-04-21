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

func _init() -> void:
	pass
	#id = await (host as Entity).enlist_component(self)


func find_host() -> void:
	# find first parent Enitty
	var candidate = self 
	while Game.get_entity(candidate):
		candidate = candidate.get_parent_node_3d()
	
	host = candidate
	
	#var parent = get_parent()
	#if Game.is_entity(parent):
		#host = parent
#
	#if is_instance_valid(host):
		#set_physics_process(false) ## Game will trigger us
		#return

	#Log.log("EntityComponent %s is not child of an entity! Direct parent is %s (%s)." % [name, get_parent(), get_parent().name], Log.Type.PANIC)
	#set_physics_process(true)

	#host = get_parent() as Node3D
	#if not is_instance_valid(host):
		#if is_instance_valid(get_parent()):
			#for i in get_parent().get_children(true):
				#if i is Node3D:
					#host = i


func _ready() -> void:
	while not Game.get_entity(host):
		await get_tree().process_frame
		find_host()
		
	id = await Game.get_entity(host).enlist_component(self)
	state = EntityComponent.State.new(self)
	_init_state(state)
	var success = _verify_state(state)
	assert(success)


## in case we're not child of an entity and we're not gonna be called to _process_tick we need to self-drive this thing.
## This is a fallback that should not be used in release, it's only a stub to make development easier before we make all the entities we need
#func _physics_process(delta: float) -> void:
	#if not get_tree().paused:
		#_process_tick(delta, Game.server_tick, Game.server_time_msec)


class State extends Entity.State:
	func _init(instance: EntityComponent):
		self.instance = instance ## index of component that this EntityComponent State describes
		#self.attributes = attributes


	func create_snapshot() -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.instance_id = instance.id

		for attribute_id in range(attributes.size()):
			snapshot.attributes[attribute_id] = attributes[attribute_id].encode_value()
		return snapshot


	func apply_snapshot(snapshot: Snapshot) -> void:
		assert(snapshot is EntityComponent.State.Snapshot, "Applying EntityComponent state snapshot, but it's of a wrong type!")
		if not snapshot.instance_id == instance.id:
			#push_warning("EntityComponent: state snapshot instance_id mismatch. Expected: %d, got: %d" % [instance.id, snapshot.instance_id])
			return
		for attribute_id in snapshot.attributes.keys():
			attributes[attribute_id].decode_value(snapshot.attributes[attribute_id])
