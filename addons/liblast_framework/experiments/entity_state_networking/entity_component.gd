## An Entity Component is a reusable piece of functionality that can be attached to any Entity
## to extend it's capabilities and behaviors
class_name EntityComponent
extends RefCounted

#var entity : Entity
#
#func _init() -> void:
	#entity = get_parent()
	#if not entity:
		#Logger.log("EntityComponent %s is not child of an entity!" % name, Logger.MessageType.ERROR)
