## Entity is an object that exists in the game world and posesses a variable state comprised of properties

class_name Entity
extends Node

#enum Realm {LOCAL, REMOTE, SERVER}
@export var base_node: Node

signal state_changed(state_change: Dictionary)

var entity_id : int # unique ID of every instance of the Entity class,consistent across network peers

var components : Array [EntityComponent]

#@export var is_static: bool = false
@export_category("Networking")
@export var is_networked: bool = true
@export_range(0, 64) var networking_priority : int

var state_history_length: int = 128
var state_history: Dictionary[int, Array] # entity state history by server tick number


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
@export var state : Array = [
	Entity.Attribute.new("pos", &"position", Vector3.ZERO, Variant.Type.TYPE_VECTOR3),
	Entity.Attribute.new("rot", &"rotation", Quaternion.IDENTITY, Variant.Type.TYPE_QUATERNION),
	Entity.Attribute.new("hp", &"hit_points", 25, Variant.Type.TYPE_INT),
	Entity.Attribute.new("act", &"active", false, Variant.Type.TYPE_BOOL, true)
]


func get_state_snapshot() -> Array:
	var buf = []
	for attribute in state:
		buf.append(attribute.get_snapshot().to_dict())
	return buf


func _ready() -> void:
	entity_id = await GamePeer.enlist_entity(self)

	if not multiplayer.has_multiplayer_peer():
		return
	set_multiplayer_authority(1) # server always has authority over all entities


func _physics_process(delta : float) -> void:
	#_entity_apply_state()
	_process_tick(GamePeer.server_tick)
	#_entity_pull_properties()


## Overload in child classes
func _process_tick(tick : int):
	pass


## Update the entity state to what the source properties are
func _entity_pull_properties():
	for attribute in state:
		attribute.value = get(attribute.linked_attribute)

## Apply entity state to the target properties
func _entity_push_properties():
	for attribute in state:
		set(attribute.linked_attribute, attribute.value)



### INLINE CLASSES

class Attribute:
	var attribute_id : StringName # exactly 3 characters long
	var linked_property : StringName # for example &"position"
	var value : Variant # what value should the attribute be initialized with?
	var type : Variant.Type # bool, int, vector3
	var transient : bool # for weapon triggers, reload, interaction, jump etc.

	func _init(attribute_id : String, linked_attribute : StringName, default_value : Variant, type : Variant.Type, transient : bool = false):
		if attribute_id.length() > 3:
			push_error("Entity.Attribute.new: attribute_id can be no longer than 3 characters. The id will be truncated, this might cause name collisions")
		if not attribute_id.is_valid_ascii_identifier():
			push_error("Entity.Attribute.new: attribute_id contains disallowed characters or starts with a digit. The id should be a valid ASCII identifier")
		self.attribute_id = attribute_id.left(3)

		self.linked_attribute = linked_attribute
		self.value = default_value
		self.type = type
		self.transient = transient

	func get_snapshot() -> AttributeSnapshot:
		return AttributeSnapshot.new(self, 0, 0, GamePeer.server_tick, value)


class AttributeSnapshot:
	var attribute : Entity.Attribute
	var entity_id : int
	var component_id : int
	var tick : int
	var value : Variant


	func _init(attribute: Entity.Attribute, entity_id : int, component_id : int, tick : int, value : Variant):
		self.attribute = attribute
		self.entity_id = entity_id
		self.component_id = component_id
		self.tick = tick
		self.value = value


	func to_dict() -> Dictionary:
		var buf = {
			"eid" = entity_id,
			"cid" = component_id,
			"pid" = attribute.attribute_id,
			"tck" = tick,
			"val" = value,
			}
		return buf


	func to_bytes() -> PackedByteArray:
		var buf : PackedByteArray
		var pos : int = 0
		buf.encode_u16(entity_id, pos)
		pos += 16 / 8
		buf.encode_u8(component_id, pos)
		pos += 8 / 8
		buf.encode_var(pos, attribute.attribute_id.left(3).to_ascii_buffer())
		pos += 3 # ASCII string, 3 characters long, not terminated
		buf.encode_u16(pos, tick) # server tick timestamp
		pos += 16 / 2
		var val_buf = var_to_bytes(value)
		buf.encode_u8(pos, val_buf.size()) # encode length of the following value buffer
		pos += 8 / 8
		buf.append(val_buf)
		pos += val_buf.size()
		var hash = hash(buf)
		buf.encode_u32(pos, hash)
		pos += 32 / 8
		return buf
