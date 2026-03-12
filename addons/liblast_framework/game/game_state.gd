# Holds the variable information about the current game,
class_name GameState
extends Resource

signal is_ready_to_spawn_characters

var game: Game # reference up to game that is described with this state object

@export var map_ready: bool = false
@export var ready_to_spawn_characters: bool = false
@export var player_states_by_pid: Dictionary[int, PlayerState]
var time_started_msec: int
@export var elapsed_time_msec: int:
	get = _get_elapsed_time_msec
## scheduled_time_msec : GameEvent

@export var events: Dictionary[int, GameEvent]


func _init(game: Game):
	self.game = game


func start_game():
	time_started_msec = game.shared_time.server_time_msec
	events[game.shared_time.server_time_msec] = GameEvent.new(GameEvent.Type.GAME_UPDATE, {"what" : "game_start"})
	events[game.shared_time.server_time_msec + game.game_config.time_limit_seconds * 1000] = GameEvent.new(GameEvent.Type.GAME_UPDATE, {"what" : "game_end"})


func _get_elapsed_time_msec() -> int:
	return game.shared_time.server_time_msec - time_started_msec


@rpc("authority", "call_remote", "reliable")
func _update(data: Dictionary):
	if game.multiplayer.is_server():
		_update.rpc(inst_to_dict(self))
	elif game.multiplayer.get_remote_sender_id() == 1:
		var update = dict_to_inst(data)
