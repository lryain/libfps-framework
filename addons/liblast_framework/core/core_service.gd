## Abstract class for a Liblast Framework Core Component
@abstract class_name CoreService
extends Node

## References to all core services
var services : Dictionary

func _ready() -> void:
	process_mode == ProcessMode.PROCESS_MODE_ALWAYS
	Log.log("[color=44ff88]%s core service ready[/color]" % [self.get_script().get_global_name()],\
			Log.Type.SUCCESS)
