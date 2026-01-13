## An Entity Component is a reusable piece of functionality that can be attached to any Entity
## to extend it's capabilities and behaviors
@abstract
class_name EntityComponent
extends Node

var entity
#
#func _init() -> void:
	#entity = get_parent()
	#if not entity:
		#Log.log("EntityComponent %s is not child of an entity!" % name, Log.Type.ERROR)
