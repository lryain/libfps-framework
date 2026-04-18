## Synchronizes game server's time to all clients for a comon time reference
class_name SharedTime
extends Control

var time_sync_rate: int = 3
var time_sync_lerp_factor: float = 0.15 ## how much influence new values have over the existing offsets

@export var tick_rate: int = 60: ## same as Godot physics process rate
	set = _set_server_tick_rate

@onready var tick_rate_cvr := CVarRef.new("server.tick_rate", null, 60).with_linked_property(self, &"tick_rate").with_setter(_set_server_tick_rate)

@export var server_time_msec: int:
	get = _get_server_time_msec

@export var server_tick: int:
	get = _get_server_tick


var _server_time_msec_offset: int
var _server_tick_offset: float
var _ping: int = -1 # special value lets us check if the ping has not yet been updated
var _ping_ticks: float = -1 # special value lets us check if the ping has not yet been updated

var debug: bool:
	set(value):
		debug = value
		for child in get_children():
			child.visible = value

var debug_cvr := CVarRef.new("debug.shared_time", null, false).with_linked_property(self, &"debug")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_multiplayer_authority(1)
	if multiplayer.is_server():
		_server_time_msec_offset = 0
		$OffsetDisplay.text = "n/a"
	
	visible = debug


func _set_server_tick_rate(value: int):
	tick_rate = value
	Engine.physics_ticks_per_second = tick_rate


@rpc("authority","call_local","unreliable")
func set_server_time_msec(time_msec: int):
	if multiplayer.get_remote_sender_id() == 1 and\
		not multiplayer.is_server():
			if _ping == -1: # FIRST update does not use lerp
				_server_time_msec_offset = time_msec - Time.get_ticks_msec()
			_ping = (multiplayer.multiplayer_peer.get_peer(1).\
				get_statistic(ENetPacketPeer.PeerStatistic.PEER_ROUND_TRIP_TIME))
			_ping_ticks = float(_ping) / (1000.0 / tick_rate)
			# hone on the difference between remote game instance clocks
			_server_time_msec_offset = lerp(_server_time_msec_offset, time_msec - Time.get_ticks_msec() - _ping / 2 , time_sync_lerp_factor)
			server_time_msec = time_msec


@rpc("authority","call_local","unreliable")
func set_server_tick(tick: int):
	if multiplayer.get_remote_sender_id() == 1 and\
		not multiplayer.is_server():
			_ping = (multiplayer.multiplayer_peer.get_peer(1).\
				get_statistic(ENetPacketPeer.PeerStatistic.PEER_ROUND_TRIP_TIME))
			# hone on the difference between remote game instance clocks
			_server_tick_offset = lerpf(_server_tick_offset, float(tick - Engine.get_physics_frames()) - (float(_ping) / (1000.0 / float(tick_rate))) / 2.0, time_sync_lerp_factor)
			server_time_msec = tick


func _physics_process(delta: float) -> void:
	if not multiplayer:
		return
	if multiplayer.is_server():
		if Engine.get_frames_drawn() % roundi(60 / time_sync_rate) == 0:
			set_server_time_msec.rpc(server_time_msec)
			set_server_tick.rpc(server_tick)

	var time = server_time_msec

	if not debug:
		hide()
		return
	else:
		show()

	if Engine.get_frames_drawn() % 60 == 0:
		if not multiplayer.is_server():
			Log.log("Sv \t%d msec,\t %d tick,\t offset %d msec\t ping %d msec" % [server_time_msec, server_tick, _server_time_msec_offset, _ping], Log.Type.INFO)
		else:
			Log.log("Sv \t%d msec,\t %d tick" % [server_time_msec, server_tick], Log.Type.INFO)
	$SyncFlash.color = Color.from_hsv(float(time) / 10000.0, 1, 1)
	$SyncFlash.color.a = smoothstep(0.99, 1.0, sin(float(time) / 200.0))

	$TimeDisplay.text = "Sv: %3d tick,\t msec: %3d" % [server_tick, server_time_msec]
	if not multiplayer.is_server():
		$OffsetDisplay.text = "Offset: %2.2f ticks,\t msec: %3d" % [_server_tick_offset, _server_time_msec_offset]
		$PingDisplay.text = "Ping: %2.2f tics,\t msec: %3d" % [_ping_ticks, _ping]


func _get_server_time_msec() -> int:
	if not multiplayer:
		return 0
	if not multiplayer.has_multiplayer_peer():
		return 0
	if multiplayer.is_server():
		return Time.get_ticks_msec()
	else:
		return Time.get_ticks_msec() + _server_time_msec_offset + (_ping / 2)


func _get_server_tick() -> int:
	if not multiplayer:
		return 0
	if not multiplayer.has_multiplayer_peer():
		return 0
	if multiplayer.is_server():
		return Engine.get_physics_frames()
	else:
		return round(Engine.get_physics_frames() + _server_tick_offset + (_ping_ticks / 2.0))
		#return Engine.get_physics_frames() + _server_tick_offset + (_ping_ticks / 2)
