## Holds state of a timestamped occurrance in a game world. Everything that happens during a game is a GameEvent
class_name GameEvent
extends Resource

enum Type {
	GENERIC, ## generic event, things that don't fit other types
	DEBUG, ## contains comments and information helpful in checking how the game operates
	INTERNAL, ## entity sensors, bot logic changing controller state, 
	CONTACT, ## one entity affecting another: touching, damaging, healing, interacting with inventory
	ACTUATOR, ## control events from actor controllers to actors - jump, changing wish_dir, changing aim etc
	SENSOR, ## inputs to actror controllers - taking damage, picking up items, detecting interactable, change in inventory (weapons, ammo)
	ENTITY_SPAWN, ## adding new entity intance to the game world. Projectiles, mobs, explosions, debris, rigidbodies spawning
	ENTITY_DESTROY, ## removing an entity instance from the game world: projectile exploding, debris fading out,
	GAME_UPDATE, ## change to game state - player and team scores, game objectives, cue triggers etc, match warmup, start and cooldown
	CVAR_UPDATE, ## change to a CVar - usually runtime values, but could also be server altering game balance
	CHAT_MESSAGE, ## new chat message
	PEER_JOIN, ## adding a player to the game
	PEER_LEAVE, ## removing a player from the game
	VOTE_START, ## rising a vote for changing maps, restarting match, kicking/banning/muting players etc.
	VOTE_CAST, ## casting a vote (yes/no/neutral)
	VOTE_END, ## vote finished (results of a vote: passed or failed)
	MAP_CHANGE, ## changing map - this triggers despwaning all entities, the current map, spawning loading screen and loading a new map
	}


@export var type: Type = Type.GENERIC
@export var server_time_msec: int = -1 ## negative means the event was not processed yet, time in future means event is scheduled to execute on timer
@export var server_tick:  int = -1 ## negative means event have not happened yet, positive denotes when the event happened
@export var seq: int = -1 ## all events need to be processed in strict order to ensure consistent game state on all peers, negative menas the event has not executed yet
@export var payload: Dictionary = {} ## actual event data. contents will depend based on event type


func _init(event_type: Type, event_payload: Dictionary):
	self.type = event_type
	self.payload = event_payload
	
	# provide empty payload structure based on event type
	

func process() -> void:
	Log.log("GameEvent [b]%s[/b] (%s) processed!" % [var_to_str(payload), str(Type.keys()[type])], Log.Type.SUCCESS)
