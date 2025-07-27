## Entity is an object that exists in the game world and posesses a variable state
class_name Entity
extends Node

## Entities exist in a shared multiplayer space but their state can vary across realms
## Local realm is for example player's local game instance and ho0w they see their own character in the game
## A local Player's Character has it's state in LOCAL Realm. Local client sends player inputs to the server
## so that SERVER state can replicate LOCAL state
## then if anything on the SERVER disagrees with LOCAL state, we reconcile the LOCAL state to match SERVER state
## and then re-apply locally performed actions on top of that to arrive in the present
## For a player seeing someone else's character, what they see is a REMOTE state of a remotelly controlled character.
## That character's LOCAL state exists on the game instance where the playter controlling that character is.
## Our client then reconstructs a REMOTE state of that character based on whatever the SERVER's state is + local prediction
## All three states
#enum Realm {LOCAL, REMOTE, SERVER}
@export var base_node: Node

signal state_changed(state_change: Dictionary)

var entity_id : int # unique ID of every instance of the Entity class,consistent across network peers

var components : Array [EntityComponent]

#@export var is_static: bool = false
@export_category("Networking")
@export var is_networked: bool = true
@export_range(0, 64) var networking_priority : int

var state: Array # state of the entity at the present tick
var state_history_length: int = 128
var state_history: Dictionary[int, Array] # entity state history by server tick number


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
@export var state_definition : Array = [
	Entity.Property.new("pos", &"position", Vector3.ZERO, Variant.Type.TYPE_VECTOR3),
	Entity.Property.new("rot", &"rotation", Quaternion.IDENTITY, Variant.Type.TYPE_QUATERNION),
	Entity.Property.new("hp", &"hit_points", 25, Variant.Type.TYPE_INT),
	Entity.Property.new("act", &"active", false, Variant.Type.TYPE_BOOL, true)
]

#func _init():
	#add_to_group("state_component", true)
#
#func get_state() -> Dictionary:
	#for i in state_definition.keys():
		#state[i] = base_node.get(state_definition[i] as StringName)
	#return state


#func set_state(_state: Dictionary):
	##await get_tree().physics_frame
	#print("Entity under %s recieved state update %s" % [base_node.name, _state])
	#for i in state_definition.keys():
		#state[i] = _state[i]
		#base_node[state_definition[i]] = _state[i]
#
#
#func get_state_packed() -> PackedByteArray:
	#var _state = get_state()
	#var buf: PackedByteArray = var_to_bytes(_state)
	#return buf


#func set_state_packed(buf: PackedByteArray):
	#var _state : Dictionary = bytes_to_var(buf)
	#set_state(_state)


func _ready() -> void:
	entity_id = GamePeer.enlist_entity(self)

	if not multiplayer.has_multiplayer_peer():
		return
	set_multiplayer_authority(1) # server always has authority over all entities


func _physics_process(delta : float) -> void:
	pass


func _process_tick(tick : int):
	pass



### INLINE CLASSES

class Property:
	var property_id : StringName # exactly 3 characters long
	var linked_property : StringName # for example &"position"
	var value : Variant # what value should the property be initialized with?
	var type : Variant.Type # bool, int, vector3
	var transient : bool # for weapon triggers, reload, interaction, jump etc.

	func _init(property_id : String, linked_property : StringName, default_value : Variant, type : Variant.Type, transient : bool = false):
		if property_id.length() > 3:
			push_error("Entity.Property.new: property_id can be no longer than 3 characters. The id will be truncated, this might cause name collisions")
		if not property_id.is_valid_ascii_identifier():
			push_error("Entity.Property.new: property_id contains disallowed characters or starts with a digit. The id should be a valid ASCII identifier")
		self.property_id = property_id.left(3)

		self.linked_property = linked_property
		self.value = default_value
		self.type = type
		self.transient = transient


	func get_snapshot(entity_id : int, component_id : int = 0) -> PropertySnapshot:
		return PropertySnapshot.new(self, entity_id, component_id, GamePeer.server_tick, value)


class PropertySnapshot:
	var property : Entity.Property
	var entity_id : int
	var component_id : int
	var tick : int
	var value : Variant


	func _init(property: Entity.Property, entity_id : int, component_id : int, tick : int, value : Variant):
		self.property = property
		self.entity_id = entity_id
		self.component_id = component_id
		self.tick = tick
		self.value = value


	func to_dict() -> Dictionary:
		var buf = {
			"eid" = entity_id,
			"cid" = component_id,
			"pid" = property.property_id,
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
		buf.encode_var(pos, property.property_id.left(3).to_ascii_buffer())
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
