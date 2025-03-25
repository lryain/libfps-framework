## This script fetches messages from the Liblast Framework's internal Logger
extends LogSource


func _read_data():
	while processed_log_message_count < (Logger._log_history.size() - 1):
		processed_log_message_count += 1

		#Logger.log(Logger._log_history[processed_log_message_count - 1].message,\
				#Logger._log_history[processed_log_message_count - 1].message_type,
				#)

		log_message_recieved.emit(\
				Logger._log_history[processed_log_message_count - 1].message,
				Logger._log_history[processed_log_message_count - 1].message_type,
				)
