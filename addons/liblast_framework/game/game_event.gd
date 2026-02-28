## Holds state of a timestamped occurrance in a game world. Everything that happens during a game is a GameEvent
class_name GameEvent
extends Resource

enum Type {
	NONE, # empty event
	DEBUG, # contains comments and information helpful in checking how the game operates
	ENTITY_UPDATE, # entity and component state changes, actor controller input and feedback
	ENTITY_SPAWN, # adding new entity intance to the game world
	ENTITY_DESTROY, # removing an entity instance form the game world 
	GAME_UPDATE, # change to game state - player and team scores, game objectives, cue triggers etc
	CVAR_UPDATE, # change to a CVar - usually runtime values, but could also be server altering game balance
	}


@export var type: Type = Type.NONE
@export var scheduled_time_msec: int = -1 # negative means the event is not scheduled
@export var seq: int = 0 # all events need to be processed in strict order to ensure consistent game state on all peers
@export var payload: Dictionary # actual event data


func _init(event_type: Type, event_payload: Dictionary):
	self.type = event_type
	self.payload = event_payload


func process() -> void:
	Log.log("GameEvent [b]%s[/b] (%s) processed!" % [payload, str(Type.keys()[type])], Log.Type.SUCCESS)
