## This script fetches messages from the Liblast Framework's internal Logger
extends LogSource

func _read_data():
	# skip reading if log history is still being written
	if Log._log_history_access_semaphore.try_wait() == false:
		push_warning("Internal LogSource failed waiting on a Logger semaphore")
		return

	while processed_log_message_count < (Log._log_history.size()):
		log_message_recieved.emit(\
				Log._log_history[processed_log_message_count].message,
				Log._log_history[processed_log_message_count].message_type,
				)
		processed_log_message_count += 1

	Log._log_history_access_semaphore.post()
