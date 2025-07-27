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

var state: Dictionary # current state of the entity
var state_history_length: int = 128
var state_history: Dictionary[int, Dictionary] # entity state history by server tick number


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
@export var state_definition : Dictionary = {
	"pos" : &"position",
	"rot" : &"rotation",
	"vel" : &"velocity",

#@export var is_static: bool = false
#@export_category("Networking")
#@export var is_networked: bool = true
#@export_range(0, 64) var networking_priority : int

## current state of the Entity

#var realm: Realm

var state: Dictionary

var state_history: Array[Dictionary]


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
## State definition is provided by evey specific entity, but by adding Components, the entity state can effectively be extended.
@export var state_definition : Dictionary = {
	"pos" : &"position",
	"rot" : &"rotation",
	#"vel" : &"velocity",
	#"avel" : &"angular_velocity",
	#"hp" : &"hit_points",
	#"active" : &"active",
	#"scl" : &"scale",
}

#func _init():
	#add_to_group("state_component", true)

func get_state() -> Dictionary:
	for i in state_definition.keys():
		state[i] = base_node.get(state_definition[i] as StringName)
	return state


func set_state(_state: Dictionary):
	#await get_tree().physics_frame
	print("Entity under %s recieved state update %s" % [base_node.name, _state])
	for i in state_definition.keys():
		state[i] = _state[i]
		base_node[state_definition[i]] = _state[i]


func get_state_packed() -> PackedByteArray:
	var _state = get_state()
	var buf: PackedByteArray = var_to_bytes(_state)
	return buf


func set_state_packed(buf: PackedByteArray):
	var _state : Dictionary = bytes_to_var(buf)
	set_state(_state)


func _process_tick():
	pass



### INLINE CLASSES

class Property:
	var property_id : StringName # very short name - usually 2 of 3 characters
	var linked_name : StringName
	var type : Variant.Type
	#var interpolatable : bool # automatically enabled for continuous data types

func serialize()


class PropertySnapshot:
	var entity_id : StringName
	var property_id : StringName
	var tick : int
