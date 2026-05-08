## Entity is an object that exists in the game world and posesses a variable state comprised of properties called attributes

@abstract class_name Entity
extends Node3D

## Entity Multiplayer Role
#enum Role {
	#NONE,
	#AUTHORITY,
	#DUMB_PROXY,
	#SIMULATED_PROXY,
	#AUTHORITATIVE_PROXY,
#}

signal state_changed(new_state: Entity.State)

@export var host: Node3D

var id: int = -1 # unique ID of every instance of the Entity class, consistent across network peers, for components the ID is unique in the scope of it's host entity

## State Definition describes what fields does the state dictionary contain, and maps node properties to them
## Concrete Entity classes must initialize their state in _init()
var state: Entity.State
var state_previous: Entity.State.Snapshot
var state_next: Entity.State.Snapshot

## at runtime the Entity's children are filtered and components are listed here.
## This way EntityComponents can interact with one another and the parent entity
static var _components_by_id: Dictionary[int, EntityComponent] # TODO this can be replaced with an array
static var _next_component_id: int = 0 # TODO this would be unnecessary when using an array, rather than a dict


## Include this entity's state in game state debug display
@export var debug: bool = false

## Define what attributes this entity class posesses
@abstract func _init_state(state) -> State#:
	#state.add_attribute("pos", &"position", Entity.Attribute.Type.VECTOR3)


func _init():
	id = await Game.enlist_entity(self)


func _ready() -> void:
	#host = get_parent()
	# wait until the entity is enlisted in Game
	while id == -1:
		await get_tree().process_frame
	state = Entity.State.new(self)
	state = _init_state(state)
	var success = _verify_state(state)
	assert(success, "Entity ID %d \"%s\" state verification failed" % [id, name])
	ready.emit()


#func _exit_tree() -> void:
	#if host:
		#host.queue_free()


func enlist_component(component: EntityComponent) -> int:
	#enlist_lock.wait()
	var id = _next_component_id
	_next_component_id += 1
	_components_by_id[id] = component
	component.id = id
	component.host = self as Node3D
	Log.log("Entity %d: Enlisted Component #%d\t name\t \"%s\" type \t%s" % [self.id, id, component.name, component.get_class()], Log.Type.INFO)
	#enlist_lock.post(1)
	return id


func delist_component(entity: Entity):
	pass


## Put all attributes into a dict and ship
func create_snapshot() -> Entity.State.Snapshot:
	if state:
		return state.create_snapshot()
	else:
		#push_warning("Entity ID %d \"%s\": cannot create snapshot, state is %s" % [self.id, self.name, var_to_str(state)])
		return null


## Get all attributes from a dict and apply
func apply_snapshot(entity_state_snapshot: Entity.State.Snapshot):
	state.apply_snapshot(entity_state_snapshot)


#func _physics_process(delta : float) -> void:

@abstract func _process_tick(delta : float, tick : int, tick_msec: int)#:
## processes entity state for a given tick. Process sensors, actuators, logic and physics


@abstract func _process_frame(delta : float, tick : int, tick_msec: int)#:
## processes entity state for a given tick. Process visuals, sound, interpolation


func _interpolate_state(state_interpolation_fraction) -> void:
	if state_previous:
		if state_next:
			apply_snapshot(state_previous.interpolate(state_next, state_interpolation_fraction))
		else:
			pass
			#push_warning("Entity: skipping interpolation, state_next is %s" % var_to_str(state_next))
	else:
		pass
		#push_warning("Entity: skipping interpolation, state_previous is %s" % var_to_str(state_previous))


func _verify_state(state: Entity.State) -> bool:
## some consistency checks to make sure entity classes are initialize with sane states
	if state == null:
		push_error("Entity has null state definition!")
		return false

	if state.attributes.is_empty():
		push_warning("Entity ID %d (\"%s\")has empty state definition" % [state.instance.id, state.instance.name])
		return true

	# check if there are no collisions in attribute short names
	var attribute_short_names: Array
	for a in state.attributes:
		if attribute_short_names.has(a.name):
			push_error("Entity class %s has a short name collisions (%s) in it's initial state"\
					% [self.script.get_global_name(), a.name])
			return false
		if not a is Entity.Attribute:
			push_error("Entity class %s has an invalid attribute: %s"\
					% [self.script.get_global_name(), a.name])
			return false
	return true


### INLINE CLASSES

## Entity State - holds entity attributes and helps manage them
class State extends Resource:
	var instance: Entity ## unique entity instance that this state describes
	var attributes: Array [Entity.Attribute] ## list of attributes that describe this entity type
	func _init(instance: Entity):
		self.instance = instance
		#self.attributes = attributes


	func add_attribute(attribute_name: String, linked_property: NodePath, type: Entity.Attribute.Type):
		attributes.append(
			Entity.Attribute.new(instance, attribute_name, linked_property, type)
			)


	func update_attributes() -> void:
		for attribute in attributes:
			attribute._update_value_from_linked_property()


	class Snapshot extends Resource:
		var instance_id: int ## entity instance_id
		var server_tick: int ## when in server time this snaposhot was taken
		var attributes: Dictionary [int, PackedByteArray] ## encoded values for all attributes
		var components: Dictionary [int, EntityComponent.State.Snapshot] ## state snapshots for all components (if any)
		#var debug: bool # should the snapshot be included in debug views?
		
		## create a snapshot by interpolating between current and a target one by specified weight
		func interpolate(target: Snapshot, weight: float) -> Snapshot:
			var snapshot = Snapshot.new()
			
			if attributes.is_empty():
				pass
			else:
				for attribute_id in range(attributes.size()):
					var from = bytes_to_var(attributes[attribute_id])
					var to = bytes_to_var(target.attributes[attribute_id])
					# ask the state definition to interpolate the attribute - without knowing it's type we can't do it properly. BOOLs for example can't be interpolated
					if from:
						#Log.log("Entity: interpolating attribute %d from value %s to %s" % [attribute_id, str(bytes_to_var(from.value)), str(bytes_to_var(to.value))], Log.Type.INFO)
						var result = from.interpolate(to, weight)
						snapshot.attributes[attribute_id] = var_to_bytes(result)
					#else:
						#Log.log("Entity: not interpolating attribute %d because it is %s" % [attribute_id, str(bytes_to_var(attributes[attribute_id]))], Log.Type.ERROR)

			if components.is_empty():
				return snapshot

			for component_id in components.keys():
				var component = components[component_id]
				snapshot.components[component_id] = component.interpolate(target.components[component_id], weight)

			return snapshot



	func create_snapshot() -> Snapshot:
		var snapshot = Snapshot.new()
		snapshot.instance_id = instance.id

		for attribute_id in range(attributes.size()):
			snapshot.attributes[attribute_id] = attributes[attribute_id].encode_value()

		if instance._components_by_id.is_empty():
			return snapshot

		for component_id in instance._components_by_id.keys():
			var component = instance._components_by_id[component_id]
			if is_instance_valid(component):
				snapshot.components[component.id] = component.state.create_snapshot()
			else:
				Log.log("Entity (ID %d): attempting to snapshot state of an invalid component (ID %d): %s. ERASING!" % [instance.id, component_id, str(component)], Log.Type.PANIC)
				instance._components_by_id.erase(component_id)

		return snapshot


	func apply_snapshot(snapshot: State.Snapshot) -> void:
		assert(snapshot is Entity.State.Snapshot, "Applying Entity state snapshot, but it's of a wrong type!")
		if snapshot.instance_id != instance.id:
			#push_warning("Entity: state snapshot instance_id mismatch. Expected: %d, got: %d" % [instance.id, snapshot.instance_id])
			return

		for attribute_id in snapshot.attributes.keys():
			attributes[attribute_id].decode_value(snapshot.attributes[attribute_id])


		if snapshot.components.is_empty():
			return

		for component_id in snapshot.components.keys():
			instance._components_by_id[component_id].apply_snapshot(snapshot.components[component_id])


## Attributes are the building blocks of Entity States
class Attribute:
	signal attribute_updated(value: Variant)

	enum Type {
		BOOL,
		INTEGER,
		FLOAT,
		#STRING,
		VECTOR2,
		VECTOR3,
		#VECTOR2I,
		#VECTOR3I,
		QUATERNION,
		#COLOR,
	}

	#enum Precision {
		#LOW,
		#MEDIUM,
		#HIGH,
		#FULL,
	#}
#
	### Determines what kind of emphasis and de-emphasis are applied when decimating numbers
	#enum PrecisionBias {
		#NONE,
		#LOW_RANGE,
		#MID_RANGE,
		#HIGH_RANGE,
	#}

	var instance: Entity
	var name: String:
		set(value):
			name = value.left(3).to_lower() # exactly 3 ASCII bytes long
	var linked_property: NodePath # for example &"position"
	var value: Variant:
		set = _set_value, get = _get_value
	var type: Type # bool, int, vector3


	func _init(instance: Entity,
		name: String,
		linked_property: NodePath,
		type: Entity.Attribute.Type,
		):

		self.instance = instance
		self.name = name

		self.linked_property = linked_property
		self.type = type

		_update_value_from_linked_property()


	func _set_value(_value : Variant) -> void:
		value = _value
		instance.get_node_and_resource(linked_property)[1] = value


	func _get_value() -> Variant:
		return value


	func _update_value_from_linked_property() -> void:\
		self.value = instance.get_node_and_resource(linked_property)[1]


	func encode_value() -> PackedByteArray:
		return var_to_bytes(value)


	func decode_value(buf: PackedByteArray):
		self.value = bytes_to_var(buf)


	func interpolate(target: Variant, weight: float) -> Variant:
		return value
		# TODO - interpolation is disabled for now		
		
		if target == null:
			#push_warning("Entity::Attribute: interpolate failed, target is %s, going with existing value instead" % var_to_str(target))
			return value
		match type:
			Attribute.Type.BOOL: # hold bools
				return value
			Attribute.Type.INTEGER: # lerp ints
				return round(lerp(value, target, weight))
			Attribute.Type.FLOAT: # lerp floats
				return lerpf(value, target, weight)
			Attribute.Type.VECTOR2:
				return lerp(value, target, weight)
			Attribute.Type.VECTOR3:
				return lerp(value, target, weight)
			_:
				return value



#class AttributeSnapshot:
	#var attribute : Entity.Attribute
	#var instance_id : int
	##var component_id : int
	#var tick : int
	#var value : Variant

	#func _init(attribute: Entity.Attribute, entity_id : int, component_id : int, tick : int, value : Variant):
		#self.attribute = attribute
		#self.entity_id = entity_id
		#self.component_id = component_id
		#self.tick = tick
		#self.value = value
#
#
	#func to_dict() -> Dictionary:
		#var buf = {
			#"eid" = entity_id,
			##"cid" = component_id,
			#"pid" = attribute.attribute_id,
			#"tck" = tick,
			#"val" = value,
			#}
		#return buf
#
#
	#func to_bytes() -> PackedByteArray:
		#var buf : PackedByteArray
		#var pos : int = 0
		#buf.encode_u16(entity_id, pos)
		#pos += 16 / 8
		#buf.encode_u8(component_id, pos)
		#pos += 8 / 8
		#buf.encode_var(pos, attribute.attribute_id.left(3).rpad(3).to_ascii_buffer())
		#pos += 3 # ASCII string, 3 characters long, not terminated
		#buf.encode_u16(pos, tick) # server tick timestamp
		#pos += 16 / 2
		#var val_buf = var_to_bytes(value)
		#buf.encode_u8(pos, val_buf.size()) # encode length of the following value buffer
		#pos += 8 / 8
		#buf.append(val_buf)
		#pos += val_buf.size()
		#var hash = hash(buf)
		#buf.encode_u32(pos, hash)
		#pos += 32 / 8
		#return buf
