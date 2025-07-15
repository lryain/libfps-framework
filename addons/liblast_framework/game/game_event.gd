## Holds state of a timestamped occurrance in a game world
class_name GameEvent
extends Resource

enum Type {NONE, GAME_START, GAME_END}

@export var event_type: Type = Type.NONE
@export var scheduled_time_msec: int
@export var message: String


func _init(event_type: Type):
	self.event_type = event_type


func execute() -> void:
	Logger.log("GameEvent [b]%s[/b] executed!" % message, Logger.MessageType.SUCCESS)
