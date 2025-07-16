## Synchronizes game server's time to all clients for a comon time reference
class_name SharedTime
extends Control

@export var server_tick_msec: int:
	get = _get_server_tick_msec

var _server_tick_msec_offset: int
var _ping: int

var debug: bool:
	set(value):
		debug = value
		for child in get_children():
			child.visible = value

var debug_cvr: CVarRef

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	debug_cvr = CVarRef.new("debug.shared_time", null, false)
	debug_cvr.link_property(self, &"debug")

	set_multiplayer_authority(1)
	if multiplayer.is_server():
		_server_tick_msec_offset = 0
		$OffsetDisplay.text = "n/a"


@rpc("authority","call_local","unreliable")
func set_server_tick_msec(tick: int):
	if multiplayer.get_remote_sender_id() == 1 and\
		not multiplayer.is_server():
			_ping = (multiplayer.multiplayer_peer.get_peer(1).\
				get_statistic(ENetPacketPeer.PeerStatistic.PEER_ROUND_TRIP_TIME))
			# hone on the difference between remote game instance clocks
			_server_tick_msec_offset = lerp(_server_tick_msec_offset, tick - Time.get_ticks_msec(), 0.15)
			server_tick_msec = tick


func _process(delta: float) -> void:
	if not multiplayer:
		return
	if multiplayer.is_server():
		if Engine.get_frames_drawn() % 20 == 0:
			set_server_tick_msec.rpc(server_tick_msec)

	var time = server_tick_msec

	if not debug:
		return

	if Engine.get_frames_drawn() % 60 == 0:
		Logger.log("Server time\t%d msec\toffset %d\tping %d" % [server_tick_msec, _server_tick_msec_offset, _ping], Logger.MessageType.INFO)

	$SyncFlash.color = Color.from_hsv(float(time) / 10000.0, 1, 1)
	$SyncFlash.color.a = smoothstep(0.99, 1.0, sin(float(time) / 200.0))

	$TimeDisplay.text = "Server Tick (msec): %d" % server_tick_msec
	$OffsetDisplay.text = "Offset (msec): %d" % _server_tick_msec_offset
	$PingDisplay.text = "Ping (msec): %d" % _ping


func _get_server_tick_msec() -> int:
	if not multiplayer:
		return 0
	if not multiplayer.has_multiplayer_peer():
		return 0
	if multiplayer.is_server():
		return Time.get_ticks_msec()
	else:
		return Time.get_ticks_msec() + _server_tick_msec_offset + (_ping / 2)
