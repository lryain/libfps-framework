## TODO - this class is no longer needed, Godot 4.5 added Logger class which can do this for us
## based on panku native logger used under MIT
## thank you panku console !
## Copyright (c) 2022-present, Feo (k2kra) Wu
## https://github.com/Ark2000/PankuConsole/blob/master/addons/panku_console/modules/native_logger/godot_log_monitor.gd

extends LogSource
class_name NativeLog
#Monitor built-in logs

const ERROR_MSG_PREFIX := "ERROR: "
const WARNING_MSG_PREFIX := "WARNING: "
#Any logs with three spaces at the beginning will be ignored.
const IGNORE_PREFIX := "   "

var godot_log:FileAccess


func _ready():
	var file_logging_enabled = ProjectSettings.get("debug/file_logging/enable_file_logging") or ProjectSettings.get("debug/file_logging/enable_file_logging.pc")
	if !file_logging_enabled:
		push_warning("You have to enable file logging in order to use engine log monitor!")
		return

	var log_path = ProjectSettings.get("debug/file_logging/log_path")
	godot_log = FileAccess.open(log_path, FileAccess.READ)

	super()


func _read_data():
	if OS.has_feature("mobile"):
		return
	while godot_log.get_position() < godot_log.get_length():
		var new_line = godot_log.get_line()
		if new_line.begins_with(Log.INVISIBLE_PREFIX):
			#print("NATIVE LOG FEEDBACK SKIPPED")
			continue
		if new_line.begins_with(IGNORE_PREFIX):
			#print("SKIPPING LOG: ", new_line)
			continue
		if new_line.begins_with(ERROR_MSG_PREFIX):
			#print("ERROR LOG: ", new_line)
			log_message_recieved.emit(new_line.trim_prefix(ERROR_MSG_PREFIX), Log.Type.ERROR)
		elif new_line.begins_with(WARNING_MSG_PREFIX):
			#print("WARNING LOG: ", new_line)
			log_message_recieved.emit(new_line.trim_prefix(WARNING_MSG_PREFIX), Log.Type.WARNING)
		else:
			#Log.log("UNRECOGNIZED LOG PASSTHROUGH:" + new_line)
			log_message_recieved.emit(new_line, Log.Type.PASSTHROUGH)
