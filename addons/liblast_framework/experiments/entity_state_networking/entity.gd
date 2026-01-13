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

#var local_multiplayer_role := Role.NONE
#var remote_multiplayer_role := Role.NONE

signal state_changed(new_state: Entity.State)

var id : int # unique ID of every instance of the Entity class, consistent across network peers
#var game : Game # game that this entity belongs to

#var components : Array [EntityComponent]

#@export var is_static: bool = false
#@export_category("Networking")
#@export var is_networked: bool = true
#@export_range(0, 64) var networking_priority : int

#var state_timeline_length: int = 128
#var state_timeline: Dictionary[int, Array] # entity state history by server tick number


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
## Concrete Entity classes must initialize their state in _init()
var state: Entity.State

## at runtime the Entity's children are filtered and components are listed here.
## This way EntityComponents can interact with one another and the parent entity
var components: Array[EntityComponent]

## Include this entity's state in game state debug display
@export var debug: bool = false

## Define what attributes this entity class posesses
func _init_state(state: Entity.State):
	state.add_attribute("pos", &"position", Entity.Attribute.Type.VECTOR3)


func _init():
	id = await Game.enlist_entity(self)
	state = Entity.State.new(self)
	_init_state(state)


func _ready() -> void:
	for child in get_children(true):
		if child is EntityComponent:
			components.append(child)
			Log.log("Entity %s (%s), found component %s of type %s" % [self.name, self.script.get_global_name(), child.name, child.script.get_global_name()], Log.Type.INFO)
	if not components.is_empty():
		Log.log("Entity %s (%s), found %d components total" % [self.name, self.script.get_global_name(), components.size()], Log.Type.SUCCESS)



func create_snapshot() -> Dictionary:
	return state.create_snapshot()


func apply_snapshot(entity_state_snapshot : Dictionary):
	state.apply_snapshot(entity_state_snapshot)


#func _ready() -> void:
	#if not multiplayer.has_multiplayer_peer():
		#return
	##set_multiplayer_authority(1) # server always has authority over all entities


func _physics_process(delta : float) -> void:
	state.update_attributes()
	#if is_multiplayer_authority():
	#_entity_apply_state()
	#_entity_pull_properties()
	_process_tick(delta, Game.server_tick)

#
### Overload in child classes
func _process_tick(delta : float, tick : int):
	pass


### INLINE CLASSES

## Entity State - holds entity attributes and helps manage them
class State:
	var entity : Entity
	var attributes : Array [Entity.Attribute]
	func _init(entity : Entity):
		self.entity = entity
		self.attributes = attributes


	func add_attribute(attribute_id : String, linked_property : StringName, type : Entity.Attribute.Type):
		attributes.append(
			Entity.Attribute.new(entity, attribute_id, linked_property, type)
			)

	func update_attributes() -> void:
		for attribute in attributes:
			attribute._update_value_from_linked_property()


	func create_snapshot() -> Dictionary:
		var buf = {
			'what' = 'entity_state_snapshot',
			'debug' = entity.debug,
			'entity_id' = entity.id,
			#'tick' = entity.game.server_tick,
			'attributes' = {},
			#'components' = {},
		}

		for attribute in attributes:
			buf.attributes[attribute.id] = attribute.encode_value()

		#for component in owner.components:
			#buf.components[component.component_id] = component.get_snapshot()

		return buf


	func apply_snapshot(buf: Dictionary) -> void:
		assert(buf.keys().has('what'), "Entity state snapshot is missing \"what\" header")
		assert(buf.what == 'entity_state_snapshot', "Entity state snapshot unexpected header: %s" % buf.what)
		assert(buf.entity_id == entity.id, "Entity state snapshot entity_id mismatch. Expected: %d, got: %d" % [entity.id, buf.entity_id])

		for i in range(0,buf.attributes.size()):
			attributes[i].decode_value(buf.attributes[attributes[i].
			id])

		#for component in owner.components:
			#buf.components[component.component_id] = component.get_snapshot()




## Attributes are the building blocks of Entity States
class Attribute:
	signal attribute_updated(value : Variant)

	enum Type {
		BOOL,
		INTEGER,
		FLOAT,
		#STRING,
		#VECTOR2,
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

	var entity : Entity
	var id : String # exactly 3 characters long
	var linked_property : StringName # for example &"position"
	var value : Variant:
		set = _set_value, get = _get_value
	var type : Type # bool, int, vector3
	#var value_min : float
	#var value_max : float
	#var precision : Precision
	#var precision_bias : PrecisionBias
	#var string_max_length : int
	#var transient : bool # for weapon triggers, reload, interaction, jump etc.
	#var is_dirty : bool = false # has the attribute changed since the last update?


	func _init(entity : Entity,
		id : String,
		linked_property : StringName,
		#default_value : Variant,
		type : Entity.Attribute.Type,
		#precision := Entity.Attribute.Precision.FULL,
		#precision_bias := Entity.Attribute.PrecisionBias.NONE,
		#value_min : float = 0,
		#value_max : float = 0,
		#transient : bool = false
		):

		self.entity = entity
		self.id = id

		self.linked_property = linked_property
		self.type = type

		_update_value_from_linked_property()

		#self.transient = transient
		#self.precision = precision
		#self.precision_bias = precision_bias
		#self.value_min = value_min
		#self.value_max = value_max


	func _set_value(_value : Variant) -> void:
		value = _value
		entity.set(linked_property, value)


	func _get_value() -> Variant:
		return value


	func _update_value_from_linked_property() -> void:\
		self.value = entity.get(linked_property)


	func encode_value() -> PackedByteArray:
		return var_to_bytes(value)


	func decode_value(buf: PackedByteArray):
		self.value = bytes_to_var(buf)


#class AttributeSnapshot:
	#var attribute : Entity.Attribute
	#var entity_id : int
	##var component_id : int
	#var tick : int
	#var value : Variant
#
#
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
