## Abstract class for a Liblast Framework Core Component
class_name CoreService
extends Node

## References to all core services
var services : Dictionary


func _ready() -> void:
	# TODO Untie this from Core
	#print("%s got lf_services dict with %d entries" % [name, services.size()])
	Logger.log("[color=44ff88]READY\t%s[/color]" % [self.get_script().get_global_name()],\
			Logger.MessageType.SUCCESS)
