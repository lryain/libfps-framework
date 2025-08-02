## Entity is an object that exists in the game world and posesses a variable state comprised of properties

class_name Entity
extends Node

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

signal state_changed(new_state: Dictionary)

var entity_id : int # unique ID of every instance of the Entity class,consistent across network peers

var components : Array [EntityComponent]

#@export var is_static: bool = false
@export_category("Networking")
@export var is_networked: bool = true
@export_range(0, 64) var networking_priority : int

var state_history_length: int = 128
var state_history: Dictionary[int, Array] # entity state history by server tick number


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
@onready var state := Entity.State.new(self, [
	Entity.Attribute.new(self, "pos", &"position", Vector3.ZERO, Entity.Attribute.Type.POSITION),
	Entity.Attribute.new(self, "rot", &"rotation", Quaternion.IDENTITY, Entity.Attribute.Type.QUATERNION),
	Entity.Attribute.new(self, "hp", &"hit_points", 25, Entity.Attribute.Type.INTEGER, Entity.Attribute.Precision.LOW),
	Entity.Attribute.new(self, "act", &"active", false, Entity.Attribute.Type.BOOL),
	Entity.Attribute.new(self, "col", &"color", Color.WHITE, Entity.Attribute.Type.COLOR),
	])


func get_state_snapshot() -> Dictionary:
	return state.get_snapshot()


func _ready() -> void:
	if not multiplayer.has_multiplayer_peer():
		return
	#set_multiplayer_authority(1) # server always has authority over all entities


func _physics_process(delta : float) -> void:
	#_entity_apply_state()
	_process_tick(GamePeer.server_tick)
	#_entity_pull_properties()

#
### Overload in child classes
func _process_tick(tick : int):
	pass


### INLINE CLASSES

## Attributes are teh building blocks of Entity States
class Attribute:
	signal attribute_updated(value : Variant)

	enum Type {
		BOOL,
		INTEGER,
		FLOAT,
		STRING,
		QUATERNION,
		POSITION,
		COLOR,
	}

	enum Precision {
		LOW,
		MEDIUM,
		HIGH,
		FULL,
	}

	## Determines what kind of emphasis and de-emphasis are applied when decimating numbers
	enum PrecisionBias {
		NONE,
		LOW_RANGE,
		MID_RANGE,
		HIGH_RANGE,
	}

	var owner : Entity
	var attribute_id : String # exactly 3 characters long
	var linked_property : StringName # for example &"position"
	var value : Variant:
		set = _set_value, get = _get_value
	var type : Type # bool, int, vector3
	var value_min : float
	var value_max : float
	var precision : Precision
	var precision_bias : PrecisionBias
	var string_max_length : int
	#var transient : bool # for weapon triggers, reload, interaction, jump etc.
	var is_dirty : bool = false # has the attribute changed since the last update?


	func _init(owner : Entity,
		attribute_id : String,
		linked_attribute : StringName,
		default_value : Variant,
		type : Entity.Attribute.Type,
		precision := Entity.Attribute.Precision.FULL,
		precision_bias := Entity.Attribute.PrecisionBias.NONE,
		value_min : float = 0,
		value_max : float = 0,
		transient : bool = false):

		if attribute_id.length() > 3:
			push_error("Entity.Attribute.new: attribute_id can be no longer than 3 characters. The id will be truncated, this might cause name collisions")
		if not attribute_id.is_valid_ascii_identifier():
			push_error("Entity.Attribute.new: attribute_id contains disallowed characters or starts with a digit. The id should be a valid ASCII identifier")

		self.owner = owner
		self.attribute_id = attribute_id.left(3)

		self.linked_attribute = linked_attribute
		self.value = default_value
		self.type = type
		self.transient = transient
		self.precision = precision
		self.precision_bias = precision_bias
		self.value_min = value_min
		self.value_max = value_max


	func _set_value(_value : Variant) -> void:
		value = _value
		owner.set(linked_property, value)


	func _get_value() -> Variant:
		return value


	func _update_value_from_linked_property() -> void:\
		self.value = owner.get(linked_property)


	func encode_value() -> PackedByteArray:
		var buf : PackedByteArray
		return buf


	func decode_value(buf: PackedByteArray):
		self.value = 0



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
		##buf.encode_u8(component_id, pos)
		##pos += 8 / 8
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


## Entity State - holds entity attributes and helps manage them
class State:
	var owner : Entity
	var attributes : Array [Entity.Attribute]
	func _init(owner : Entity, attributes: Array[Entity.Attribute]):
		self.owner = owner
		self.attributes = attributes

	func get_snapshot() -> Dictionary:
		var buf = {
			'what' = 'entity_state_snapshot',
			'entity_id' = owner.entity_id,
			'tick' = GamePeer.server_tick,
		}
		for attribute in attributes:
			buf[attribute.attribute_id] = attribute.value
		return buf


	func apply_snapshot(buf: Dictionary) -> void:
		pass
