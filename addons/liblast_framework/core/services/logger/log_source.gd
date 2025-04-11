class_name LogSource
extends Node

const UPDATE_INTERVAL = 0.05 #seconds

signal log_message_recieved(msg: Variant, type: Logger.MessageType)

var processed_log_message_count: int = 0


func _ready() -> void:
	while not CVars.is_ready:
		await get_tree().process_frame

	create_tween().set_loops(
	).tween_callback(_read_data
	).set_delay(UPDATE_INTERVAL)


func _read_data(): ## overload me
	log_message_recieved.emit("test log message", Logger.MessageType.NONE)
